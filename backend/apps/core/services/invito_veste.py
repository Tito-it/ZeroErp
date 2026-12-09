# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Building block UNICO del ciclo di vita d'invito di una veste —
#        operatore, cliente e fornitore portale (L-3 del
#        piano-be-fe-accessi-credenziale-e-vesti, regola del 2, ok Tid
#        2026-09-25). La regola e' quella dell'analisi §4.2, uguale per ogni
#        veste:
#          - INVITO: la veste esiste SPENTA; il flusso si sceglie sulla
#            credenziale («ha una password vera?»): senza → la persona la
#            sceglie all'attivazione (token INVITO); con → attiva con un clic
#            (token CROSS). ⛔ Nessuna password esistente viene mai toccata;
#          - EMISSIONE (primo invito o reinvio, e' la stessa cosa): invalida
#            i token pendenti della veste NELLA STESSA transazione del token
#            nuovo — un link vivo per veste;
#          - ATTIVAZIONE: consuma il token e ACCENDE la veste nella stessa
#            transazione; la password si sceglie solo nel flusso INVITO.
#        ⭐ Quello che cambia fra le vesti e' solo la PORTA (`PortaInvito`):
#        tipi di token, template email, link del frontend, codici d'errore.
#        Chi decide COSA invitare (la veste da creare o da cercare, il check
#        d'invitabilita') resta al servizio della veste; da qui in giu' la
#        strada e' una.
#        ⭐ Anche lo SPEGNIMENTO ha la sua strada qui (`chiudi_veste_spenta`,
#        2026-10-03): cio' che resta aperto di una veste spenta si chiude
#        allo stesso modo per ogni porta.
# ------------------------------------------------------------

from __future__ import annotations

import logging
from collections.abc import Callable
from dataclasses import dataclass
from typing import Any, overload

from django.conf import settings
from django.contrib.auth.models import User
from django.db import DatabaseError, transaction

from apps.core.db.auth_repository import AuthRepository
from apps.core.db.porte_repository import PorteRepository
from apps.core.services.auth_constants import (
    NOME_SISTEMA_EMAIL,
    RUOLO_APPLICATIVO_CLIENTE,
    RUOLO_APPLICATIVO_FORNITORE_PORTALE,
    RUOLO_APPLICATIVO_OPERATORE,
)
from apps.core.services.auth_helpers import (
    apply_new_password,
    valida_nuova_password,
)
from apps.core.services.db_error_fields import db_error_code
from apps.core.services.email_service import EmailDispatchService
from apps.core.services.error_manager import ErrorManager
from apps.core.services.permissions_cache import invalidate_user
from apps.core.services.revoca_token import blocca_token_sessioni
from apps.core.services.token_service import TokenService

logger = logging.getLogger("security")

# Scadenza dell'invito, uguale per ogni porta (oggi): se una porta ne vorra'
# un'altra, si scrive nella sua `PortaInvito`, non qui.
_SCADENZA_INVITO_ORE = 72


# Scopo: La porta d'ingresso di una o piu' vesti: tutto cio' che distingue un
# invito dall'altro. Due vesti con la stessa porta (cliente e fornitore
# portale) condividono token, template e pagina di attivazione.
@dataclass(frozen=True)
class PortaInvito:
    nome: str
    ruoli: tuple[str, ...]
    token_invito: str
    token_cross: str
    # ⚠️ `None` = la porta non INVITA piu': attiva solo i token gia' emessi
    #    (`PORTA_SHOP`, Q-RT-1, 2026-12-09). Emettere o spedire da lei e' un
    #    errore del chiamante (`invita`).
    template: str | None
    # Il template del flusso con un clic (credenziale che ha gia' una
    # password): un testo diverso, non un ramo dentro lo stesso testo — il
    # motore dei template sostituisce `{{chiave}}` e basta (brief
    # blocco-login §15, B-16). Il testo resta dato, nel DB.
    template_cross: str | None
    link_path: str
    codice_invito: str
    codice_attivazione: str
    scadenza_ore: int = _SCADENZA_INVITO_ORE

    # Scopo: I due tipi di token della porta, nell'ordine in cui si cercano.
    @property
    def token_tipi(self) -> tuple[str, str]:
        return (self.token_invito, self.token_cross)

    # Scopo: La porta emette e spedisce inviti, o attiva solo quelli gia'
    #        emessi (senza template).
    @property
    def invita(self) -> bool:
        return self.template is not None and self.template_cross is not None

    # Scopo: Il template del flusso: nuovo o con un clic. Su una porta che non
    #        invita esplode, come una veste fuori dalla porta.
    def template_del_flusso(self, *, is_cross: bool) -> str:
        codice = self.template_cross if is_cross else self.template
        if codice is None:
            raise ValueError(f"La porta {self.nome} non spedisce inviti")
        return codice


PORTA_OPERATORE = PortaInvito(
    nome="OPERATORE",
    ruoli=(RUOLO_APPLICATIVO_OPERATORE,),
    token_invito="INVITO_OPERATORE",  # noqa: S106 — codice del tipo token, non un segreto
    token_cross="ATTIVAZIONE_OPERATORE_CROSS",  # noqa: S106 — codice del tipo token, non un segreto
    template="INVITO_OPERATORE",
    template_cross="INVITO_OPERATORE_CROSS",
    link_path="/attivazione",
    codice_invito="E_INVITO_OPERATORE",
    codice_attivazione="E_ATTIVAZIONE",
)
PORTA_PORTALE = PortaInvito(
    nome="PORTALE",
    ruoli=(RUOLO_APPLICATIVO_CLIENTE, RUOLO_APPLICATIVO_FORNITORE_PORTALE),
    token_invito="INVITO_PORTALE",  # noqa: S106 — codice del tipo token, non un segreto
    token_cross="ATTIVAZIONE_PORTALE_CROSS",  # noqa: S106 — codice del tipo token, non un segreto
    template="INVITO_PORTALE",
    template_cross="INVITO_PORTALE_CROSS",
    link_path="/attivazione-portale",
    codice_invito="E_INVITO_PORTALE",
    codice_attivazione="E_ATTIVAZIONE_PORTALE",
)
# ⏸️ Dal 2026-12-04 lo shop non emette inviti: SHOP_CUSTOMER e' ritirata, e la
# veste del cliente e' CLIENTE, invitata dalla porta del portale
# (`porta_della_veste`, che trova PORTA_PORTALE per prima). La porta resta per
# ATTIVARE i token shop gia' emessi: il DB ne ha portato il meta a CLIENTE
# (brief-db-accessi-area-clienti §5.10.5, punto 1). Che cosa diventa lo shop e'
# la decisione D2 di Tid.
# ⛔ Senza template dal 2026-12-09 (Q-RT-1): `INVITO_SHOP` e `INVITO_SHOP_CROSS`
#    non li componeva nessuno, ed escono dal seed. I TIPI di token `INVITO_SHOP`
#    e `ATTIVAZIONE_SHOP_CROSS` restano: sono quelli dei link gia' spediti.
PORTA_SHOP = PortaInvito(
    nome="SHOP",
    ruoli=(RUOLO_APPLICATIVO_CLIENTE,),
    token_invito="INVITO_SHOP",  # noqa: S106 — codice del tipo token, non un segreto
    token_cross="ATTIVAZIONE_SHOP_CROSS",  # noqa: S106 — codice del tipo token, non un segreto
    template=None,
    template_cross=None,
    link_path="/attivazione-shop",
    codice_invito="E_INVITO_PORTALE",
    codice_attivazione="E_ATTIVAZIONE_SHOP",
)

_PORTE: tuple[PortaInvito, ...] = (PORTA_OPERATORE, PORTA_PORTALE, PORTA_SHOP)


# Scopo: La porta di una veste. Una veste senza porta e' un errore di chi
# chiama (non un dato dell'operatore): esplode, non ripiega.
# ⛔ L'ordine di `_PORTE` conta: CLIENTE sta nel portale e nello shop (token gia'
#    emessi), e la porta che INVITA e' il portale.
def porta_della_veste(ruolo_applicativo: str) -> PortaInvito:
    for porta in _PORTE:
        if ruolo_applicativo in porta.ruoli:
            return porta
    raise ValueError(f"Veste {ruolo_applicativo!r} senza porta d'invito")


# Scopo: I tipi di token di ogni porta che condivide una veste con `porta`.
def _token_tipi_delle_vesti(porta: PortaInvito) -> tuple[str, ...]:
    tipi: list[str] = []
    for altra in _PORTE:
        if set(altra.ruoli) & set(porta.ruoli):
            tipi.extend(t for t in altra.token_tipi if t not in tipi)
    return tuple(tipi)


# Scopo: L'esito dell'emissione: il token in chiaro (unica volta in cui
# esiste) e il flusso scelto sulla credenziale.
@dataclass(frozen=True)
class EmissioneInvito:
    token: str
    is_cross: bool


# Scopo: La veste da invitare, come la rende il passo della veste di
# `InvitoVeste.invita`: di chi e' e quale.
@dataclass(frozen=True)
class VesteDaInvitare:
    auth_user_id: int
    identita_id: int


# Scopo: L'esito di `InvitoVeste.invita`. `inviato` e' l'esito della MAIL,
# non della chiamata: il token c'e' comunque, e con `False` il client dice di
# reinviare.
@dataclass(frozen=True)
class InvitoSpedito:
    auth_user_id: int
    identita_id: int
    is_cross: bool
    inviato: bool


# Scopo: Maschera un'email per le risposte API (es. "m***@azienda.it").
def maschera_email(email: str) -> str:
    if not email or "@" not in email:
        return "***"
    local, domain = email.split("@", 1)
    if len(local) <= 1:
        return f"*@{domain}"
    return f"{local[0]}***@{domain}"


# Scopo: Il nome da mostrare di una credenziale nelle email: la ragione
# sociale completa del suo soggetto (decisione di Tid, 2026-10-02: «Ciao
# Soggetto1773959838» veniva dal first_name copiato alla creazione), poi nome
# e cognome, poi lo username. Il saluto del reset e della conferma del cambio
# password, e la firma «invitato da» degli inviti.
def nome_visualizzato(auth_user_id: int, auth_repo: AuthRepository | None = None) -> str:
    nomi = (auth_repo or AuthRepository()).get_nomi_credenziale(auth_user_id)
    if nomi is None:
        return "Amministratore"
    nome = nomi.get("ragione_sociale_completa") or f"{nomi['first_name']} {nomi['last_name']}".strip()
    return nome or nomi["username"] or "Amministratore"


class InvitoVeste:
    """Emissione, reinvio e spedizione dell'invito di una veste (una porta)."""

    def __init__(
        self,
        *,
        auth_repo: AuthRepository | None = None,
        token_service: TokenService | None = None,
        email_service: EmailDispatchService | None = None,
        porte_repo: PorteRepository | None = None,
    ) -> None:
        self._auth_repo = auth_repo or AuthRepository()
        self._token_service = token_service or TokenService()
        self._email_service = email_service or EmailDispatchService()
        self._porte_repo = porte_repo or PorteRepository()

    # Scopo: Invalida i token pendenti di UNA veste (reinvio, disattivazione):
    # quelli di ogni porta che apre la veste, non solo della porta che invita.
    # Una veste CLIENTE puo' avere un link shop emesso prima del 2026-12-04:
    # restando vivo, la riaccenderebbe. Il filtro per `identita_id` tiene fuori
    # le altre vesti della credenziale.
    def invalida(self, porta: PortaInvito, *, auth_user_id: int, identita_id: int) -> int:
        return self._token_service.invalidate_for_identita(
            _token_tipi_delle_vesti(porta), auth_user_id, identita_id
        )

    # Scopo: Chiude cio' che resta aperto di una veste SPENTA: gli inviti
    #        pendenti (un link in volo la riaccenderebbe), le sue sessioni
    #        (`blocca_token_sessioni` per `identita_id`: quelle delle altre
    #        vesti della credenziale restano) e, a commit avvenuto, la cache
    #        dei permessi della credenziale.
    # ⭐ Regola del 2 (ok Tid, 2026-10-03): la scrivevano due servizi,
    #    `AmmSoftwareService._spegni_veste_operatore` e
    #    `InvitoPortaleService._disattiva_veste_common` (A-5, D-5). Una
    #    conseguenza nuova dello spegnimento si aggiunge qui, per ogni porta.
    # ⛔ Va chiamata DENTRO la transazione che spegne la veste: una chiusura
    #    fallita deve annullare anche lo spegnimento, e `on_commit` senza
    #    transazione aperta scatterebbe subito, prima che la veste sia spenta
    #    per gli altri. Non spegne la veste: lo fa il chiamante.
    def chiudi_veste_spenta(
        self, porta: PortaInvito, *, auth_user_id: int, identita_id: int,
    ) -> None:
        self.invalida(porta, auth_user_id=auth_user_id, identita_id=identita_id)
        blocca_token_sessioni(auth_user_id, identita_id=identita_id)
        transaction.on_commit(lambda: invalidate_user(auth_user_id))

    # Scopo: Emette il token d'invito di una veste SPENTA. Il flusso si decide
    # sulla credenziale; i token pendenti della veste si invalidano SEMPRE,
    # nella STESSA transazione del token nuovo (o tutti e due, o nessuno: la
    # persona non resta mai senza un link valido, e non ne ha mai due). ⭐ Non
    # c'e' un «primo invito» da distinguere dal reinvio: una veste spenta con
    # un token pendente E' un reinvio, comunque lo si chiami. Si spengono solo
    # i token di QUESTA veste: quelli di un'altra veste della stessa porta
    # (cliente e fornitore portale) restano validi.
    # ⛔ Non tocca password ne' accende la veste: la accende solo
    #    l'attivazione. Della veste toglie soltanto il segno della revoca
    #    (`AuthRepository.togli_revoca_veste`): il nuovo invito
    #    dell'amministratore e' il gesto che la riapre.
    # `meta` aggiunge chiavi al meta del token (es. l'entita' del portale).
    def emetti(
        self,
        porta: PortaInvito,
        *,
        auth_user_id: int,
        identita_id: int,
        ruolo_applicativo: str,
        invitato_da_user_id: int,
        meta: dict[str, Any] | None = None,
    ) -> EmissioneInvito:
        if not porta.invita:
            raise ValueError(f"La porta {porta.nome} non emette inviti")
        if ruolo_applicativo not in porta.ruoli:
            raise ValueError(f"Veste {ruolo_applicativo!r} fuori dalla porta {porta.nome}")
        with transaction.atomic():
            # ⭐ Il nuovo invito toglie il segno della revoca (R2-b, brief-db-
            #    accessi-area-clienti §4.1, 2026-11-26): nella transazione del
            #    token, per ogni porta. Senza, il link si fermerebbe
            #    all'attivazione con `E_VESTE_REVOCATA`.
            self._auth_repo.togli_revoca_veste(identita_id)
            self.invalida(porta, auth_user_id=auth_user_id, identita_id=identita_id)
            is_cross = self._auth_repo.auth_user_ha_password(auth_user_id)
            token = self._token_service.create(
                tipo=porta.token_cross if is_cross else porta.token_invito,
                auth_user_id=auth_user_id,
                scadenza_ore=porta.scadenza_ore,
                # ⭐ La veste in colonna, non nel meta (dal 2026-12-07,
                #    brief-db-accessi-area-clienti §5.15.16 punto 13).
                identita_id=identita_id,
                meta={
                    **(meta or {}),
                    "invitato_da_user_id": invitato_da_user_id,
                    "ruolo_applicativo": ruolo_applicativo,
                },
            )
        return EmissioneInvito(token=token, is_cross=is_cross)

    # Scopo: Spedisce l'email d'invito e segna l'invito sulla veste. FUORI
    # dalla transazione dell'emissione: l'email e' un effetto esterno, e se
    # fallisce il token resta valido (l'admin rimanda). Le variabili comuni
    # (link, scadenza, firma, sistema, flusso) le aggiunge il BB; quelle
    # della veste (nome, entita', ...) le passa il chiamante.
    # ⭐ Ritorna se l'email E' PARTITA, e il chiamante lo riporta al client
    #    (`inviato`). Un fallimento non solleva — il token c'e' e vale — ma
    #    non si tace: si logga, e `invito_inviato_at` («l'ultimo invito
    #    inviato») resta dov'era.
    # ⛔ Fino al 2026-09-28 l'esito di `send_email` si scartava: un SMTP
    #    fallito o un canale non configurato tornano `False` SENZA eccezione,
    #    quindi l'invito risultava inviato e il log taceva (analisi difetti doc
    #    API core, F-3). L'eccezione copre l'altra meta': template o account
    #    che mancano.
    # ⚠️ In console mode (`DEBUG`) `send_email` torna `True`: la mail e' stata
    #    stampata, e il giornale la segna `SIMULATA`. Per lo sviluppo e' il
    #    comportamento voluto, e qui vale come partita.
    # Scopo: Da dove parte il link dell'invito (brief-db-accessi-area-clienti
    # §5.14.6 punto 3, R-PORTE-2). La veste con un'azienda (la `CLIENTE`, e
    # solo lei: `chk_identita_digitali_azienda_del_cliente`) si apre solo dalle
    # porte della sua azienda: il link parte dalla PORTA PRINCIPALE
    # (`script.fn_url_porta_principale`; senza, `E_AZIENDA_SENZA_PORTA`). Le
    # vesti senza azienda — l'operatore, il fornitore portale — restano su
    # `FRONTEND_URL`. Il link non nasce da una richiesta: la porta della
    # richiesta qui non c'entra (e' l'operatore che invita).
    # ⚠️ Fino al 2026-12-04 il link era sempre `FRONTEND_URL`: il cliente
    #    dell'azienda Rossi, attivata la veste, entrava da una pagina che non
    #    la apriva.
    def _base_del_link(self, emittente_soggetto_ruolo_id: int | None) -> str:
        if emittente_soggetto_ruolo_id is None:
            return str(settings.FRONTEND_URL)
        return self._porte_repo.url_porta_principale(emittente_soggetto_ruolo_id)

    def spedisci(
        self,
        porta: PortaInvito,
        emissione: EmissioneInvito,
        *,
        auth_user_id: int,
        identita_id: int,
        destinatario: str,
        invitato_da_user_id: int,
        variabili: dict[str, str],
        unita_organizzativa_id: int | None = None,
        emittente_soggetto_ruolo_id: int | None = None,
    ) -> bool:
        # ⛔ La base PRIMA della mail e fuori dal `try`: un invito senza link
        #    giusto non parte, e il rifiuto risale col suo codice
        #    (`E_AZIENDA_SENZA_PORTA`), non come «mail non partita».
        codice_template = porta.template_del_flusso(is_cross=emissione.is_cross)
        link = f"{self._base_del_link(emittente_soggetto_ruolo_id)}{porta.link_path}/{emissione.token}"
        try:
            log_id, spedita = self._email_service.send_email(
                # Il flusso sceglie il TESTO: «scegli la password» (nuovo) o
                # «entra con le credenziali che usi gia'» (un clic).
                codice_template=codice_template,
                destinatario=destinatario,
                variabili={
                    **variabili,
                    "azienda": NOME_SISTEMA_EMAIL,
                    "link": link,
                    "scadenza_ore": str(porta.scadenza_ore),
                    "invitato_da": nome_visualizzato(invitato_da_user_id, self._auth_repo),
                },
                unita_organizzativa_id=unita_organizzativa_id,
                ambito="SISTEMA",
                auth_user_id=auth_user_id,
            )
        except Exception:
            logger.exception(
                "Errore invio email invito porta=%s user_id=%s is_cross=%s "
                "— token valido, invito recuperabile",
                porta.nome, auth_user_id, emissione.is_cross,
            )
            return False

        if not spedita:
            # Il motivo sta gia' nel giornale email (`FAILED` con `errore`).
            logger.error(
                "Email invito NON partita porta=%s user_id=%s is_cross=%s log_id=%s "
                "— token valido, invito recuperabile",
                porta.nome, auth_user_id, emissione.is_cross, log_id,
            )
            return False

        # ⭐ Il verbo scrive o solleva (2026-11-27, passo 3c). Fino ad allora un
        #    `UPDATE` che non trovava la riga finiva in un warning; un rifiuto
        #    qui ora e' un difetto vero (il permesso l'ha gia' chiesto
        #    `emetti`, nella stessa richiesta), e non si ingoia: la mail e'
        #    partita, ma la lista direbbe «invito non spedito».
        self._auth_repo.segna_invito_inviato(identita_id)
        return True

    # Scopo: «Invita la veste che c'e'», in un gesto: il passo della veste
    #        (`veste`, che la crea, la trova o la riapre e rende di chi e' e
    #        quale) e l'emissione del token nella STESSA transazione, poi
    #        l'email FUORI. Rende `None` se `veste` rende `None` (non c'e'
    #        niente da invitare: nessun token, nessuna email).
    # ⭐ Regola del 2 (Q-BE-B6-1, ok Tid 2026-12-08, brief-db-accessi-area-
    #    clienti §5.15.16 punto 6): la sequenza era scritta due volte,
    #    nell'invito del portale e in quello dell'operatore, e l'approvazione
    #    di una domanda d'iscrizione era la terza. Le copie sono ritirate nello
    #    stesso giro. Il log e la risposta restano a chi chiama: dicono cose
    #    diverse per ogni veste.
    # ⛔ `veste` gira DENTRO la transazione del token: se l'emissione fallisce,
    #    anche la veste nuova si annulla (e viceversa).
    # ⭐ Due firme: chi passa una `veste` che rende SEMPRE la veste (l'invito
    #    del portale e quello dell'operatore) riceve sempre l'esito, e non
    #    deve escludere il `None` con un `assert` (che `python -O` toglie).
    @overload
    def invita(
        self,
        porta: PortaInvito,
        *,
        veste: Callable[[], VesteDaInvitare],
        ruolo_applicativo: str,
        invitato_da_user_id: int,
        destinatario: str,
        variabili: dict[str, str],
        meta: dict[str, Any] | None = None,
        unita_organizzativa_id: int | None = None,
        emittente_soggetto_ruolo_id: int | None = None,
    ) -> InvitoSpedito: ...

    @overload
    def invita(
        self,
        porta: PortaInvito,
        *,
        veste: Callable[[], VesteDaInvitare | None],
        ruolo_applicativo: str,
        invitato_da_user_id: int,
        destinatario: str,
        variabili: dict[str, str],
        meta: dict[str, Any] | None = None,
        unita_organizzativa_id: int | None = None,
        emittente_soggetto_ruolo_id: int | None = None,
    ) -> InvitoSpedito | None: ...

    def invita(
        self,
        porta: PortaInvito,
        *,
        veste: Callable[[], VesteDaInvitare | None],
        ruolo_applicativo: str,
        invitato_da_user_id: int,
        destinatario: str,
        variabili: dict[str, str],
        meta: dict[str, Any] | None = None,
        unita_organizzativa_id: int | None = None,
        emittente_soggetto_ruolo_id: int | None = None,
    ) -> InvitoSpedito | None:
        with transaction.atomic():
            invitata = veste()
            if invitata is None:
                return None
            emissione = self.emetti(
                porta,
                auth_user_id=invitata.auth_user_id,
                identita_id=invitata.identita_id,
                ruolo_applicativo=ruolo_applicativo,
                invitato_da_user_id=invitato_da_user_id,
                meta=meta,
            )
        inviato = self.spedisci(
            porta,
            emissione,
            auth_user_id=invitata.auth_user_id,
            identita_id=invitata.identita_id,
            destinatario=destinatario,
            invitato_da_user_id=invitato_da_user_id,
            variabili=variabili,
            unita_organizzativa_id=unita_organizzativa_id,
            emittente_soggetto_ruolo_id=emittente_soggetto_ruolo_id,
        )
        return InvitoSpedito(
            auth_user_id=invitata.auth_user_id,
            identita_id=invitata.identita_id,
            is_cross=emissione.is_cross,
            inviato=inviato,
        )


# Scopo: Un token della porta risolto senza consumarlo: credenziale, veste
# (la colonna `identita_id`, None se il token non ne porta) e tipo (cioe' il
# flusso). None se non vale per nessuno dei due tipi. I due tipi sono
# esclusivi: lo stesso hash esiste una volta sola.
# ⚠️ Fino al 2026-12-07 rendeva il meta, e la veste se ne estraeva
#    (`extract_identita_id_from_token_meta`, ritirata).
def risolvi_token(
    porta: PortaInvito,
    token: str,
    token_service: TokenService | None = None,
) -> tuple[int, int | None, str] | None:
    svc = token_service or TokenService()
    for tipo in porta.token_tipi:
        risolto = svc.validate_veste(token, tipo)
        if risolto is not None:
            auth_user_id, identita_id = risolto
            return auth_user_id, identita_id, tipo
    return None


# Scopo: Dice se l'attivazione chiede la password. La decide la CREDENZIALE
# ADESSO, non il tipo del token soltanto: fra l'invito e l'attivazione la
# persona puo' aver attivato un'altra veste e avere ora una password vera, e un
# token INVITO la sovrascriverebbe per tutte le sue vesti. ⭐ La stessa
# domanda la fanno la validazione (che guida la pagina) e l'attivazione.
def richiede_password(
    porta: PortaInvito,
    token_type: str,
    auth_user_id: int,
    auth_repo: AuthRepository | None = None,
) -> bool:
    if token_type != porta.token_invito:
        return False
    return not (auth_repo or AuthRepository()).auth_user_ha_password(auth_user_id)


# Scopo: L'esito di un'attivazione, per la risposta e il log.
@dataclass(frozen=True)
class EsitoAttivazione:
    auth_user_id: int
    identita_id: int
    token_type: str
    is_cross: bool


# Scopo: La riga di sicurezza di un'attivazione rifiutata DOPO la lettura del
# token: chi ha letto il link (`user_id`), la veste e il tipo letti, e il
# motivo (il codice del verbo, o la credenziale diversa). Il rollback annulla
# consumo e password; la riga resta.
# ⭐ C'era fino al 2026-12-07 sul rowcount 0 di `attiva_identita`; tornata il
#    2026-12-08 sul rifiuto del verbo `fn_accetta_invito_veste`.
def _log_attivazione_fallita(
    porta: PortaInvito, user_id: int, identita_id: int | None, token_type: str, motivo: str,
) -> None:
    logger.warning(
        "security.attivazione_veste_fallita porta=%s user_id=%s identita_id=%s "
        "token_type=%s motivo=%s — rollback",
        porta.nome, user_id, identita_id, token_type, motivo,
    )


# Scopo: Attiva la veste di un invito: consuma il token e ACCENDE la veste
# nella stessa transazione, col verbo del DB `anagrafiche.fn_accetta_invito_veste`
# (`TokenService.accetta_invito_veste`); nel flusso INVITO la persona sceglie
# anche la password, nella stessa transazione e validata PRIMA (una password
# rifiutata non brucia il link). Senza password da scegliere
# (`richiede_password`) una password nel payload si IGNORA: non si sovrascrive
# quella che la persona usa gia'.
# ⭐ Dal 2026-12-07 (brief-db-accessi-area-clienti §5.15.16 punto 12): fino ad
#    allora `consume` + `AuthRepository.attiva_identita` (ritirata). La lettura
#    senza consumo resta: decide se chiedere la password e la fa validare
#    prima. Il rifiuto della corsa (token consumato fra lettura e verbo, veste
#    sparita o di un'altra porta) e' del verbo: `E_TOKEN`; una veste revocata
#    `E_VESTE_REVOCATA`. Tutti annullano consumo e password insieme.
# ⛔ La veste del token e' obbligatoria: un token senza non appartiene a
# nessuna veste, e accendere «qualcosa» della credenziale non e' un'opzione.
def attiva_veste(
    porta: PortaInvito,
    *,
    token: str,
    new_password: str,
    new_password_confirm: str,
    ip: str | None,
    auth_repo: AuthRepository | None = None,
    token_service: TokenService | None = None,
) -> EsitoAttivazione:
    repo = auth_repo or AuthRepository()
    svc = token_service or TokenService()
    codice = porta.codice_attivazione

    ErrorManager.require(bool(token), code=codice, message="Token obbligatorio.")
    # Un messaggio solo per token scaduto, usato o inesistente: niente
    # enumerazione del perche'.
    risolto = risolvi_token(porta, token, svc)
    ErrorManager.require(
        risolto is not None,
        code=codice,
        message="Token non valido, scaduto o gia' utilizzato.",
    )
    assert risolto is not None
    auth_user_id, identita_id, token_type = risolto

    user = User.objects.filter(id=auth_user_id).first()
    ErrorManager.require(user is not None, code=codice, message="Utente non trovato.")
    assert user is not None

    ErrorManager.require(
        identita_id is not None,
        code=codice,
        message=(
            "Token privo di riferimento identita. "
            "Richiedere un nuovo invito dall'amministratore."
        ),
    )

    is_cross = not richiede_password(porta, token_type, auth_user_id, repo)
    if not is_cross:
        valida_nuova_password(new_password, new_password_confirm, user=user, code=codice)

    with transaction.atomic():
        # Credenziale, veste e tipo li rende il verbo, dalle colonne del token:
        # da qui in giu' valgono i suoi.
        letto = auth_user_id
        try:
            auth_user_id, identita_id, token_type = svc.accetta_invito_veste(
                token, porta.token_tipi, porta.ruoli, ip,
            )
        except DatabaseError as exc:
            # ⭐ Il rifiuto e' del verbo, la traccia di sicurezza resta qui:
            #    un link letto valido e rifiutato al consumo e' una corsa o
            #    una veste sparita/revocata. L'errore risale com'e'.
            _log_attivazione_fallita(
                porta, letto, identita_id, token_type, db_error_code(exc) or "?",
            )
            raise
        # ⛔ La password va alla credenziale del token consumato, e a nessun
        #    altro: lo stesso hash e' una riga sola, quindi e' quella letta
        #    prima. Se non lo fosse, si annulla tutto.
        if auth_user_id != letto:
            _log_attivazione_fallita(
                porta, letto, identita_id, token_type,
                f"credenziale del verbo {auth_user_id}",
            )
        ErrorManager.require(
            auth_user_id == letto,
            code=codice,
            message="Token non valido, scaduto o gia' utilizzato.",
        )
        if not is_cross:
            # Primo accesso: nessuna sessione da chiudere.
            apply_new_password(user, new_password, blacklist_tokens=False, auth_repo=repo)

    logger.info(
        "security.veste_attivata porta=%s user_id=%s identita_id=%s token_type=%s",
        porta.nome, auth_user_id, identita_id, token_type,
    )
    return EsitoAttivazione(
        auth_user_id=auth_user_id,
        identita_id=identita_id,
        token_type=token_type,
        is_cross=is_cross,
    )
