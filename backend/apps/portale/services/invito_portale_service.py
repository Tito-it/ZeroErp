# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Servizio invito "veste non-operatore" (CLIENTE, FORNITORE_PORTALE).
#        Qui resta solo cio' che e' della veste: risolvere l'entita' sorgente
#        (clienti per CLIENTE, fornitori per FORNITORE_PORTALE) →
#        soggetto_ruolo_id, l'azienda della veste CLIENTE (quella di lavoro
#        dell'operatore), e la veste spenta dell'invito: la credenziale
#        dell'email la trova o la crea il DB (`fn_invita_veste`).
#        Emissione del token, reinvio, email e attivazione sono il building
#        block unico `apps.core.services.invito_veste` (L-3, regola del 2): la
#        stessa strada dell'operatore.
#        ⭐ Dal 2026-12-04 (brief-db-accessi-area-clienti §5.10.5) il cliente
#        ha una veste sola, CLIENTE, per azienda: l'invito dello shop
#        (SHOP_CUSTOMER) e' ritirato. Che cosa diventa lo shop e' D2 di Tid.
# ------------------------------------------------------------

from __future__ import annotations

import logging
from typing import Any

from django.db import transaction

from apps.anagrafiche.db.emittenti_fiscali_repository import EmittentiFiscaliRepository
from apps.core.db.auth_repository import AuthRepository
from apps.core.services.auth_constants import (
    RUOLO_APPLICATIVO_CLIENTE,
    RUOLO_APPLICATIVO_FORNITORE_PORTALE,
)
from apps.core.services.error_manager import ErrorManager
from apps.core.services.invito_veste import (
    PORTA_PORTALE,
    InvitoVeste,
    VesteDaInvitare,
    maschera_email,
    porta_della_veste,
)
from apps.core.services.perimetro_emittente import emittente_per_scrivere
from apps.core.types import CredenzialePerEmailRow
from apps.portale.db.portale_repository import PortaleRepository

logger = logging.getLogger("security")


# Scopo: L'etichetta del cliente nell'email d'invito («come <entita>»): il
#        codice del suo conto, o l'id se il conto non ne ha uno.
# ⭐ Regola del 2 (2026-12-08): la scrive anche l'approvazione di una domanda
#    d'iscrizione (`IscrizioniOperatoreService.approva`), che invita la veste
#    CLIENTE con la stessa email.
def entita_cliente(ba_codice: str | None, cliente_id: int) -> str:
    return f"Cliente {ba_codice or cliente_id}"

E_INVITO_PORTALE = PORTA_PORTALE.codice_invito


class InvitoPortaleService:
    """Gestione invito portale: verifica, crea identita, invia email."""

    def __init__(self) -> None:
        self._repo = PortaleRepository()
        self._auth_repo = AuthRepository()
        self._invito = InvitoVeste(auth_repo=self._auth_repo)
        self._emittenti_repo = EmittentiFiscaliRepository()

    # Scopo: Invia invito portale cliente. Se la veste CLIENTE della persona
    # sul cliente e sull'azienda non esiste ancora, la crea (auth_user nuovo o
    # riusato per email). Una veste esistente spenta si reinvita generando
    # nuovo token e rinviando email.
    # cliente_id = PK di anagrafiche.clienti (coerente con ClientiDetailView).
    # ⭐ L'azienda della veste e' quella di lavoro dell'operatore
    #    (`_azienda_di_lavoro`, §5.10.5 punto 5): senza, 400
    #    `E_EMITTENTE_NON_RISOLTO`. Il cliente senza un conto con quell'azienda
    #    lo rifiuta il DB a fine transazione (`E_VESTE_AZIENDA_SENZA_CONTO`).
    def invia_invito_cliente(
        self,
        *,
        cliente_id: int,
        email: str,
        invitato_da_user_id: int,
        operatore: Any,
        riusa_auth_user_id: int | None = None,
    ) -> dict[str, Any]:
        email_clean = self._clean_email(email)
        info = self._cliente_info(cliente_id)
        return self._invia_invito_common(
            soggetto_ruolo_id=int(info["soggetto_ruolo_id"]),
            ruolo_applicativo=RUOLO_APPLICATIVO_CLIENTE,
            emittente_soggetto_ruolo_id=self._azienda_di_lavoro(operatore),
            email=email_clean,
            nome_destinatario=self._build_display_name(info),
            entita_label=entita_cliente(info.get("ba_codice"), cliente_id),
            invitato_da_user_id=invitato_da_user_id,
            riusa_auth_user_id=riusa_auth_user_id,
        )

    # Scopo: Invia invito portale fornitore. Simmetrico a invia_invito_cliente
    # con ruolo_applicativo FORNITORE_PORTALE ed entita di partenza
    # anagrafiche.fornitori.
    def invia_invito_fornitore(
        self,
        *,
        fornitore_id: int,
        email: str,
        invitato_da_user_id: int,
        riusa_auth_user_id: int | None = None,
    ) -> dict[str, Any]:
        email_clean = self._clean_email(email)
        info = self._fornitore_info(fornitore_id)
        return self._invia_invito_common(
            soggetto_ruolo_id=int(info["soggetto_ruolo_id"]),
            ruolo_applicativo=RUOLO_APPLICATIVO_FORNITORE_PORTALE,
            # La veste del fornitore non ha un'azienda (D-F-4 di
            # brief-db-fornitore-per-azienda): e' una sola per ruolo, comune
            # alle aziende che hanno il soggetto come fornitore, anche se
            # l'invito parte dalla riga di una di loro.
            emittente_soggetto_ruolo_id=None,
            email=email_clean,
            nome_destinatario=self._build_display_name(info),
            entita_label=f"Fornitore {fornitore_id}",
            invitato_da_user_id=invitato_da_user_id,
            riusa_auth_user_id=riusa_auth_user_id,
        )

    # Scopo: Reinvia invito portale invalidando token precedenti per
    # quell'auth_user. Usato dall'admin quando il token scade o l'utente
    # non riceve l'email.
    def reinvia_invito_cliente(
        self,
        *,
        cliente_id: int,
        email: str,
        invitato_da_user_id: int,
        operatore: Any,
        riusa_auth_user_id: int | None = None,
    ) -> dict[str, Any]:
        # Fix analisi-fix-transazioni #17: l'invalidazione dei token della
        # veste sta DENTRO l'atomic dell'emissione (BB `InvitoVeste.emetti`,
        # sempre, non solo sul reinvio): l'utente non resta mai senza un
        # link valido se l'emissione fallisce.
        return self.invia_invito_cliente(
            cliente_id=cliente_id,
            email=email,
            invitato_da_user_id=invitato_da_user_id,
            operatore=operatore,
            riusa_auth_user_id=riusa_auth_user_id,
        )

    # Scopo: L'azienda della veste CLIENTE che l'operatore invita: la sua
    # azienda di lavoro (BB `emittente_per_scrivere`), come soggetto_ruolo
    # dell'emittente — la chiave che la veste porta
    # (`identita_digitali.emittente_soggetto_ruolo_id`).
    def _azienda_di_lavoro(self, operatore: Any) -> int:
        emittente_id = emittente_per_scrivere(
            operatore,
            function_name="InvitoPortaleService.invia_invito_cliente",
            detail="L'accesso di un cliente e' per azienda: scegli l'azienda in alto.",
        )
        azienda = self._emittenti_repo.get_soggetto_ruolo_id(emittente_id)
        # L'emittente l'ha appena risolto il DB: senza riga e' un difetto.
        assert azienda is not None
        return int(azienda)

    # Scopo: Reinvia invito portale fornitore invalidando token precedenti.
    def reinvia_invito_fornitore(
        self,
        *,
        fornitore_id: int,
        email: str,
        invitato_da_user_id: int,
        riusa_auth_user_id: int | None = None,
    ) -> dict[str, Any]:
        # Stessa strada dell'invito: vedi reinvia_invito_cliente.
        return self.invia_invito_fornitore(
            fornitore_id=fornitore_id,
            email=email,
            invitato_da_user_id=invitato_da_user_id,
            riusa_auth_user_id=riusa_auth_user_id,
        )

    # ── Stato + disattivazione veste (§6.2.4 + §6.2.6) ────────────────

    # Scopo: I referenti di un cliente (vesti CLIENTE, in `portale`): una voce
    # per veste col suo stato, `utilizzabile` e l'azienda
    # (`PortaleRepository.list_referenti`). Un elenco vuoto vuol dire che
    # nessuno e' stato invitato (o, per l'operatore, nessuno nella sua
    # azienda: la row level security delle vesti). L'admin lo usa dal
    # drawer per invitare un referente, reinvitarne uno o spegnerne la veste.
    # `email_suggerita`: l'email con cui il pannello precompila l'invito
    # (`_email_suggerita`).
    # ⭐ Elenchi dal 2026-11-28 (giro 4 del brief-db-accessi-area-clienti,
    #    D-M7): un cliente ha piu' referenti. Prima era una veste per tipo, con
    #    lo stato `NESSUNO` scritto qui.
    # ⭐ Un elenco solo dal 2026-12-04 (§5.10.5): l'elenco `shop` (vesti
    #    SHOP_CUSTOMER) non c'e' piu', le vesti di prima sono CLIENTE.
    # `legge_contatti`: chi legge vede i contatti? (`contatto` non BLOCCATO).
    def get_stato_accessi_cliente(
        self, cliente_id: int, *, legge_contatti: bool,
    ) -> dict[str, Any]:
        info = self._cliente_info(cliente_id)
        portale = self._repo.list_referenti(
            int(info["soggetto_ruolo_id"]), RUOLO_APPLICATIVO_CLIENTE,
        )
        return {
            "portale": portale,
            "email_suggerita": self._email_suggerita(info, portale, legge_contatti=legge_contatti),
        }

    # Scopo: I referenti di un fornitore (solo FORNITORE_PORTALE: i fornitori
    # non accedono allo shop B2C). Stessa forma del cliente.
    def get_stato_accessi_fornitore(
        self, fornitore_id: int, *, legge_contatti: bool,
    ) -> dict[str, Any]:
        info = self._fornitore_info(fornitore_id)
        portale = self._repo.list_referenti(
            int(info["soggetto_ruolo_id"]),
            RUOLO_APPLICATIVO_FORNITORE_PORTALE,
        )
        return {
            "portale": portale,
            "email_suggerita": self._email_suggerita(info, portale, legge_contatti=legge_contatti),
        }

    # Scopo: L'email da proporre nell'invito, una regola per cliente e
    #        fornitore: (1) quella del primo referente che ne ha una; (2) quella dei contatti
    #        del ruolo, PRINCIPALE poi il predefinito del contesto piu'
    #        specifico (`PortaleRepository.get_email_contatto_suggerita`); (3)
    #        None, e l'operatore la scrive. Nata il 2026-11-21: fino ad allora
    #        il drawer passava un'email iniziale che sul cliente non esisteva
    #        (`soggetto_email`) e sul fornitore era la PEC ritirata.
    # ⚠️ E' una proposta, non una scelta: per invitare un referente in piu'
    #    l'operatore scrive l'email della persona nuova.
    # ⛔ Con i contatti BLOCCATI per chi legge il passo (2) si salta: l'email
    #    di un contatto non esce dalla scheda del cliente (D-SO-12/13).
    def _email_suggerita(
        self, info: dict[str, Any], *referenti: list[dict[str, Any]], legge_contatti: bool,
    ) -> str | None:
        for elenco in referenti:
            for voce in elenco:
                email = (voce.get("email") or "").strip()
                if email:
                    return email
        if not legge_contatti:
            return None
        return self._repo.get_email_contatto_suggerita(
            str(info["soggetto_id"]), int(info["soggetto_ruolo_id"]),
        )

    # Scopo: Disattiva (revoca) la veste di UN referente di un cliente o di un
    # fornitore, indicata da `identita_id`. Invalida anche i token ancora
    # pendenti per quella veste: se un invito era in volo e l'admin
    # disattiva, il link email smette di funzionare. Idempotente su una veste
    # gia' spenta (`disattivato: False`, stato `REVOCATA`). Una veste che non
    # e' di questo soggetto e di questo tipo e' un 404 `E_VESTE_NON_TROVATA`.
    # ⭐ Per `identita_id` dal 2026-11-28 (giro 4, D-M7): con piu' referenti
    #    «la veste del cliente» non dice quale.
    # ⚠️ Una veste CLIENTE di un'altra azienda: l'operatore non la vede (row
    #    level security), quindi 404; il verbo del DB, se la vedesse, la
    #    rifiuterebbe con `E_SCOPE_EMITTENTE`.
    def disattiva_veste_cliente(
        self,
        *,
        cliente_id: int,
        identita_id: int,
        disattivato_da_user_id: int,
    ) -> dict[str, Any]:
        info = self._cliente_info(cliente_id)
        return self._disattiva_veste_common(
            soggetto_ruolo_id=int(info["soggetto_ruolo_id"]),
            ruolo_applicativo=RUOLO_APPLICATIVO_CLIENTE,
            identita_id=identita_id,
            disattivato_da_user_id=disattivato_da_user_id,
        )

    def disattiva_veste_fornitore(
        self,
        *,
        fornitore_id: int,
        identita_id: int,
        disattivato_da_user_id: int,
    ) -> dict[str, Any]:
        info = self._fornitore_info(fornitore_id)
        return self._disattiva_veste_common(
            soggetto_ruolo_id=int(info["soggetto_ruolo_id"]),
            ruolo_applicativo=RUOLO_APPLICATIVO_FORNITORE_PORTALE,
            identita_id=identita_id,
            disattivato_da_user_id=disattivato_da_user_id,
        )

    # Scopo: core comune della disattivazione — verifica che la veste sia del
    # soggetto e del tipo, la revoca (anche se gia' spenta; il verbo spegne i
    # link pendenti), chiude le sessioni della veste e la cache dei permessi.
    # Tutto in una transazione: una chiusura fallita annulla anche la revoca. Lo
    # stato che ne esce e' sempre `REVOCATA` (`script.fn_stato_veste`).
    # ⛔ Il perimetro: l'id arriva dal client, e si accetta solo se e' una
    #    veste del soggetto della scheda (che la view ha gia' aperto col
    #    permesso sull'oggetto) e del tipo dell'endpoint. Il verbo del DB
    #    controlla il permesso, non il perimetro (§2.3).
    def _disattiva_veste_common(
        self,
        *,
        soggetto_ruolo_id: int,
        ruolo_applicativo: str,
        identita_id: int,
        disattivato_da_user_id: int,
    ) -> dict[str, Any]:
        trovate = self._repo.list_referenti(
            soggetto_ruolo_id, ruolo_applicativo, identita_id=identita_id,
        )
        ErrorManager.require(
            bool(trovate),
            code="E_VESTE_NON_TROVATA",
            message="La veste indicata non e' un accesso di questa scheda.",
            context={"identita_id": identita_id, "ruolo_applicativo": ruolo_applicativo},
        )
        existing = trovate[0]
        auth_user_id = (
            int(existing["auth_user_id"])
            if existing.get("auth_user_id") is not None
            else None
        )

        # Gli inviti pendenti della veste li spegne il verbo della revoca, in
        # ogni caso (anche su una veste gia' spenta: un invito in volo smette di
        # funzionare).
        # ⛔ Qui si chiudono le sessioni di QUESTA veste, con la cache dei permessi
        #    a commit avvenuto (A-5, D-5, 2026-10-02; BB
        #    `InvitoVeste.chiudi_veste_spenta`): gli stessi effetti dello
        #    spegnimento di una veste operatore. Fino a quel giorno portale e
        #    shop non chiudevano ne' sessioni ne' cache. Le sessioni delle altre
        #    vesti della credenziale restano: si filtra per `identita_id`.
        #    Anche su una veste gia' spenta: idempotente, e chiude le sessioni
        #    rimaste vive da prima di questa regola.
        with transaction.atomic():
            # ⭐ La revoca SEMPRE, anche sulla veste gia' spenta con l'invito
            #    pendente (R2-a, brief-db-accessi-area-clienti §4.1,
            #    2026-11-26): il segno ferma il link vecchio. Se era accesa lo dice il verbo, sotto il lock
            #    della riga.
            was_active = self._auth_repo.revoca_veste(identita_id)
            if auth_user_id is not None:
                self._invito.chiudi_veste_spenta(
                    auth_user_id=auth_user_id, identita_id=identita_id,
                )

        logger.info(
            "security.veste_disattivata identita_id=%s ruolo=%s auth_user=%s da=%s was_active=%s",
            identita_id, ruolo_applicativo, auth_user_id,
            disattivato_da_user_id, was_active,
        )
        return {
            "disattivato": was_active,
            "stato": "REVOCATA",
            "identita_id": identita_id,
        }

    # Scopo: La credenziale di un'email (username e vesti) per il dialog del
    #        consenso al riuso, sul 409 `E_CREDENZIALE_DA_CONFERMARE`
    #        dell'invito: confermato, l'invito si rimanda con il suo
    #        `auth_user_id`. None = l'email non ha credenziale (anche vuota).
    #        La stessa lettura del rifiuto del DB
    #        (`AuthRepository.get_credenziale_per_email`).
    # ⛔ IL PERIMETRO E' DEL DB: la funzione gira coi privilegi di chi chiama
    #    e legge le vesti sotto la row level security di
    #    `anagrafiche.identita_digitali` (le vesti CLIENTE le vede l'operatore
    #    della loro azienda, le altre tutti). L'operatore non vede le vesti
    #    CLIENTE di un'altra azienda: qui non si filtra niente in piu'.
    # ⭐ Dal 2026-12-07 (brief-db-accessi-area-clienti §5.15.16 punto 11,
    #    Q-FE-C11-2 decisa da Tid: «le sole vesti del perimetro»).
    def get_credenziale_per_email(self, email: str | None) -> CredenzialePerEmailRow | None:
        return self._auth_repo.get_credenziale_per_email(email)

    # Scopo: Flusso comune invito (cliente e fornitore). Qui la parte
    # della veste: la veste SPENTA della credenziale dell'email, in
    # transazione (`_veste_dell_invito`). Il resto e' il BB `InvitoVeste.invita`
    # (regola unica, analisi §4.2): flusso scelto sulla credenziale (password
    # vera → attivazione con un clic, altrimenti la persona la sceglie), token
    # pendenti della VESTE invalidati nella stessa transazione del nuovo, email
    # fuori transazione (se fallisce il token resta valido). ⛔ La veste la
    # accende solo il consumo del token (M-3).
    def _invia_invito_common(
        self,
        *,
        soggetto_ruolo_id: int,
        ruolo_applicativo: str,
        emittente_soggetto_ruolo_id: int | None,
        email: str,
        nome_destinatario: str,
        entita_label: str,
        invitato_da_user_id: int,
        riusa_auth_user_id: int | None = None,
    ) -> dict[str, Any]:
        ErrorManager.require(
            "@" in email,
            code=E_INVITO_PORTALE,
            message="Email destinatario non valida.",
        )

        porta = porta_della_veste(ruolo_applicativo)
        riusata = False

        # La veste SPENTA della credenziale dell'email, nella transazione del
        # token (BB `InvitoVeste.invita`).
        def _veste() -> VesteDaInvitare:
            nonlocal riusata
            auth_user_id, identita_id, riusata = self._veste_dell_invito(
                email=email,
                soggetto_ruolo_id=soggetto_ruolo_id,
                ruolo_applicativo=ruolo_applicativo,
                emittente_soggetto_ruolo_id=emittente_soggetto_ruolo_id,
                riusa_auth_user_id=riusa_auth_user_id,
                nome_destinatario=nome_destinatario,
            )
            return VesteDaInvitare(auth_user_id=auth_user_id, identita_id=identita_id)

        spedito = self._invito.invita(
            porta,
            veste=_veste,
            ruolo_applicativo=ruolo_applicativo,
            invitato_da_user_id=invitato_da_user_id,
            destinatario=email,
            variabili={
                "nome": nome_destinatario,
                "entita": entita_label,
                "ruolo_applicativo": ruolo_applicativo,
            },
            meta={"entita": entita_label},
            # L'azienda della veste: il link parte dalla sua porta principale
            # (la veste CLIENTE); senza azienda (il fornitore) da FRONTEND_URL.
            emittente_soggetto_ruolo_id=emittente_soggetto_ruolo_id,
        )

        logger.info(
            "security.invito_portale_inviato user_id=%s ruolo=%s da=%s "
            "riusata=%s is_cross=%s identita_id=%s inviato=%s",
            spedito.auth_user_id,
            ruolo_applicativo,
            invitato_da_user_id,
            riusata,
            spedito.is_cross,
            spedito.identita_id,
            spedito.inviato,
        )

        return {
            "inviato": spedito.inviato,
            "email": maschera_email(email),
            "auth_user_id": spedito.auth_user_id,
            "identita_id": spedito.identita_id,
            "nuovo_utente": not riusata,
            "is_cross": spedito.is_cross,
        }

    # Scopo: La veste SPENTA dell'invito, per la credenziale dell'email sul
    # soggetto, il tipo e l'azienda (la quaterna). Ritorna (auth_user_id,
    # identita_id, riusata).
    # - La credenziale dell'email ha gia' la veste: e' il REINVIO (invito
    #   scaduto, mai attivato, veste revocata). La veste resta spenta, la
    #   accendera' il token nuovo. Nessun consenso da chiedere: la persona e'
    #   gia' stata invitata con quella credenziale.
    # - La veste e' gia' ACCESA: errore, la persona ha gia' accesso; per le
    #   credenziali c'e' il reset della password.
    # - Altrimenti l'invito: il verbo del DB `fn_invita_veste` con l'email
    #   (`PortaleRepository.invita_veste`), che trova o crea la credenziale e
    #   crea la veste spenta. Su un soggetto che ha gia' un referente e' un
    #   referente in piu' (D-M7). La credenziale che c'e' la riusa solo col
    #   consenso (`riusa_auth_user_id`, `E_CREDENZIALE_DA_CONFERMARE`), e mai
    #   se e' di un'altra persona fisica (`E_CREDENZIALE_ALTRA_PERSONA`).
    # ⭐ Dal 2026-12-07 (brief-db-accessi-area-clienti §5.15.16 punto 11): fino
    #    ad allora la credenziale la cercava o la creava il BE
    #    (`_ensure_auth_user`, `create_auth_user_portale` con uno username
    #    suo) e una credenziale che c'era si riusava in silenzio. La
    #    credenziale si legge con la stessa funzione del rifiuto del DB
    #    (`AuthRepository.get_credenziale_per_email`).
    def _veste_dell_invito(
        self,
        *,
        email: str,
        soggetto_ruolo_id: int,
        ruolo_applicativo: str,
        emittente_soggetto_ruolo_id: int | None,
        riusa_auth_user_id: int | None,
        nome_destinatario: str,
    ) -> tuple[int, int, bool]:
        credenziale = self._auth_repo.get_credenziale_per_email(email)
        existing = (
            self._repo.find_veste_credenziale(
                credenziale["auth_user_id"], soggetto_ruolo_id, ruolo_applicativo,
                emittente_soggetto_ruolo_id,
            )
            if credenziale is not None
            else None
        )
        if existing is not None:
            # Guard logico: veste gia' accesa = la persona ha gia' accesso.
            ErrorManager.require(
                not existing.get("attivo"),
                code=E_INVITO_PORTALE,
                message=(
                    "L'utente ha gia' accesso a questa veste del portale. "
                    "Per problemi di credenziali usare il reset password."
                ),
            )
            assert credenziale is not None
            return int(credenziale["auth_user_id"]), int(existing["identita_id"]), True

        nome, cognome = self._split_name(nome_destinatario)
        invitata = self._repo.invita_veste(
            email=email,
            soggetto_ruolo_id=soggetto_ruolo_id,
            ruolo_applicativo=ruolo_applicativo,
            emittente_soggetto_ruolo_id=emittente_soggetto_ruolo_id,
            riusa_auth_user_id=riusa_auth_user_id,
            # Solo per una credenziale nuova: il nome vero sta sul soggetto.
            nome=nome or None,
            cognome=cognome or None,
        )
        return (
            int(invitata["auth_user_id"]),
            int(invitata["identita_id"]),
            bool(invitata["riusata"]),
        )

    # Scopo: Costruisce il nome da mostrare nell'email a partire dal record
    # soggetto. Preferisce ragione_sociale_completa (PG/ENTE) con fallback
    # su cognome+nome (PF).
    @staticmethod
    def _build_display_name(info: dict[str, Any]) -> str:
        rs = (info.get("ragione_sociale") or "").strip()
        if rs:
            return rs
        cognome = (info.get("cognome") or "").strip()
        nome = (info.get("nome") or "").strip()
        combined = f"{nome} {cognome}".strip()
        return combined or "cliente/fornitore"

    # Scopo: L'entita' di partenza dell'invito, o 404. Cliente e fornitore
    # indicati dall'URL che non esistono sono un «non trovato» (E-4 di
    # analisi-be-difetti-emersi-verifica-doc-api-core): fino al 2026-10-08
    # uscivano `E_INVITO_PORTALE` (DATO_ERRATO), cioe' 400, da sette punti
    # scritti uguali. `cliente_id` e `fornitore_id` sono le PK di
    # anagrafiche.clienti / anagrafiche.fornitori: le stesse che nominano
    # `E_CLIENTE_NON_TROVATO` (fn_update_cliente) ed `E_FORNITORE_NON_TROVATO`
    # (fn_guard_fornitore_attivo).
    def _cliente_info(self, cliente_id: int) -> dict[str, Any]:
        info = self._repo.get_cliente_info(cliente_id)
        ErrorManager.require(
            info is not None,
            code="E_CLIENTE_NON_TROVATO",
            message=f"Cliente {cliente_id} non trovato.",
            context={"cliente_id": cliente_id},
        )
        assert info is not None
        return info

    def _fornitore_info(self, fornitore_id: int) -> dict[str, Any]:
        info = self._repo.get_fornitore_info(fornitore_id)
        ErrorManager.require(
            info is not None,
            code="E_FORNITORE_NON_TROVATO",
            message=f"Fornitore {fornitore_id} non trovato.",
            context={"fornitore_id": fornitore_id},
        )
        assert info is not None
        return info

    @staticmethod
    def _clean_email(email: str | None) -> str:
        cleaned = (email or "").strip()
        ErrorManager.require(
            bool(cleaned),
            code=E_INVITO_PORTALE,
            message="Email destinatario obbligatoria.",
        )
        return cleaned

    @staticmethod
    def _split_name(full: str) -> tuple[str, str]:
        full = (full or "").strip()
        if not full:
            return "", ""
        if " " in full:
            first, last = full.split(" ", 1)
            return first.strip(), last.strip()
        return full, ""
