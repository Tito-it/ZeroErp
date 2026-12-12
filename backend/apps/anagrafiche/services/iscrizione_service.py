# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: L'iscrizione da se' del cliente, lato BE (brief-db-accessi-area-clienti
#        §5.15.16 A1-A5, guida `architettura-multi-face-auth` §8.2): la
#        domanda con l'email del link, la pagina del link, la conferma.
# Note: ⛔ Il BE TRASPORTA. Porta, azienda, freno, utility aperte, dati del
#       soggetto, scadenza, esito della conferma: li decide il DB, coi codici
#       delle sue regole. Qui: la forma del corpo, il token (il testo per il
#       link, l'hash per il DB), la password (le regole di Django e l'hash),
#       l'email.
#       ⭐ La risposta della domanda e' SEMPRE la stessa («ti abbiamo
#       scritto»), tranne gli errori dei dati: il verbo non dice mai che un
#       soggetto o un'email esistono.
#       ⚠️ L'email e' best-effort FUORI dalla transazione, come l'invito: la
#       domanda resta, e una domanda nuova con la stessa email e lo stesso
#       identificativo dalla stessa porta prende il posto di questa.
# ------------------------------------------------------------
from __future__ import annotations

import logging
from typing import Any

from django.contrib.auth.hashers import make_password
from django.db import transaction

from apps.anagrafiche.db.iscrizioni_repository import (
    CAMPI_FACOLTATIVI_ISCRIZIONE,
    TIPI_FACOLTATIVI_ISCRIZIONE,
    IscrizioniRepository,
)
from apps.anagrafiche.db.soggetti_repository import CAMPI_PAYLOAD_SOGGETTO, SoggettiRepository
from apps.anagrafiche.services.geo_service import GeoService
from apps.core.db.lookup_repository import LookupRepository
from apps.core.db.porte_repository import PorteRepository
from apps.core.services.auth_helpers import valida_nuova_password
from apps.core.services.email_service import EmailDispatchService
from apps.core.services.error_manager import ErrorManager
from apps.core.services.invito_veste import nome_azienda_nelle_email
from apps.core.services.locale_formatters import format_datetime
from apps.core.services.payload_helpers import PayloadValidator, campi_db_sul_corpo
from apps.core.services.token_service import TokenService

logger = logging.getLogger(__name__)

E_ISCRIZIONE_VALIDAZIONE = "E_ANAG_VALIDAZIONE"
# L'indirizzo della richiesta non e' una porta accesa: lo stesso codice del DB
# (`script.fn_porta_dell_indirizzo` per il login e la domanda).
E_PORTA_NON_TROVATA = "E_PORTA_NON_TROVATA"
# Il ruolo che l'iscrizione da se' crea: le nature del modulo sono le sue
# (Q-BE-A-2 (a)), la stessa regola della creazione del cliente da operatore.
TIPO_RUOLO_ISCRIZIONE = "CL"
# Il codice delle regole della password (vuota, diversa dalla conferma,
# rifiutata dai validatori di Django), sul campo della password (R-A-3). Lo
# giudica il backend: il DB non vede mai la password in chiaro, e resta suo
# `E_ISCRIZIONE_PASSWORD_MANCANTE` (la password non arrivata alla conferma).
E_ISCRIZIONE_PASSWORD = "E_ISCRIZIONE_PASSWORD_NON_VALIDA"  # noqa: S105 — codice errore, non una password
# Il campo e' la CHIAVE DEL CORPO della conferma, `new_password` (V-2 della
# /verifica, 2026-12-09): il DB lo chiama `password`, e anche il suo
# `E_ISCRIZIONE_PASSWORD_MANCANTE` torna su questa chiave.
CAMPO_PASSWORD = "new_password"  # noqa: S105 — nome del campo, non una password
_CAMPI_PAYLOAD_CONFERMA = {"password": CAMPO_PASSWORD}
# Il template dell'email col link: lo semina il team DB (richiesta R-A-1).
TEMPLATE_ISCRIZIONE = "ISCRIZIONE_CONFERMA"
# Il percorso della pagina del link nel FE, sotto l'url della porta.
PERCORSO_LINK = "/iscrizione"
# La sola risposta della domanda.
MESSAGGIO_DOMANDA = (
    "Ti abbiamo scritto: apri il link che trovi nell'email per completare l'iscrizione."
)
# Gli esiti della conferma (`anagrafiche.fn_conferma_iscrizione`), con la frase.
MESSAGGI_ESITO: dict[str, str] = {
    "CONFERMATA": "Iscrizione completata: accedi con la tua email.",
    "RICHIESTA": "La domanda e' passata all'azienda, che la controlla: riceverai un'email quando sara' decisa.",
    "RIFIUTATA": "L'accesso presso questa azienda non e' disponibile.",
}

_V = PayloadValidator(validation_code=E_ISCRIZIONE_VALIDAZIONE)
_CHIAVI_DOMANDA = frozenset({"email", "tipo_soggetto_dettaglio_id", "indirizzi", *CAMPI_FACOLTATIVI_ISCRIZIONE})


class IscrizioneService:
    def __init__(
        self, repo: IscrizioniRepository | None = None,
        porte: PorteRepository | None = None,
        email_service: EmailDispatchService | None = None,
    ) -> None:
        self._repo = repo or IscrizioniRepository()
        self._porte = porte or PorteRepository()
        self._email = email_service or EmailDispatchService()

    # Scopo: La domanda. `indirizzo`: quello della richiesta (host + percorso
    #        della pagina), passato com'e'; `provenienza`: l'IP del client,
    #        la chiave del freno del DB. Manda l'email col link e rende la
    #        risposta di sempre.
    #        La view la legge col BB `provenienza_obbligatoria`: senza IP la
    #        domanda e' rifiutata prima (fail-closed, come il login).
    def registra(self, payload: dict[str, Any], *, indirizzo: str, provenienza: str) -> dict[str, Any]:
        ErrorManager.require(isinstance(payload, dict), code=E_ISCRIZIONE_VALIDAZIONE,
                             message="Corpo non valido: atteso un oggetto.")
        estranee = sorted(set(payload) - _CHIAVI_DOMANDA)
        ErrorManager.require(
            not estranee, code=E_ISCRIZIONE_VALIDAZIONE,
            message="Campo non ammesso nella domanda d'iscrizione.",
            detail=f"chiavi: {', '.join(estranee)}",
            context={"field": estranee[0] if estranee else None},
        )
        email = _V.require_string(payload, "email", max_len=254)
        tipo_id = _V.require_positive_int(payload, "tipo_soggetto_dettaglio_id")
        indirizzi = _V.voci(payload.get("indirizzi", []), lambda voce, _i: voce, campo="indirizzi")

        token_plain, token_hash = TokenService.nuova_coppia()
        # La prova della nascita giudica coi guard del soggetto, che nominano
        # le colonne (`comune_id`): il campo torna sulla chiave della domanda.
        with campi_db_sul_corpo(CAMPI_PAYLOAD_SOGGETTO), transaction.atomic():
            domanda = self._repo.registra(
                indirizzo=indirizzo, email=email, tipo_soggetto_dettaglio_id=tipo_id,
                token_hash=token_hash, provenienza=provenienza,
                facoltativi=_facoltativi(payload), indirizzi=indirizzi,
            )
        # La porta c'e': il verbo l'ha appena trovata dallo stesso indirizzo.
        porta = self._porte.porta_dell_indirizzo(indirizzo)
        if porta is not None:
            self._spedisci(
                email, f"{porta['url']}{PERCORSO_LINK}/{token_plain}", domanda["scadenza"],
                azienda_sr_id=int(porta["emittente_soggetto_ruolo_id"]),
            )
        return {"message": MESSAGGIO_DOMANDA}

    # Scopo: La pagina del link: la conferma chiedera' la password? Un token
    #        che non vale risponde `E_TOKEN` dal DB. `valid` c'e' sempre, vero:
    #        e' la forma delle pagine dei link (BB FE `AttivazioneVestePage`),
    #        che chiedono `{valid, requires_password}`.
    def richiede_password(self, token: str) -> dict[str, Any]:
        return {"valid": True, "requires_password": self._repo.richiede_password(TokenService.hash_di(token))}

    # Scopo: La conferma. La password si giudica PRIMA del verbo (una password
    #        rifiutata non brucia il link) e solo se il DB la chiede: se la
    #        credenziale c'e' gia', la password non si usa.
    def conferma(
        self, token: str, *, password: str, password_confirm: str, ip: str | None,
    ) -> dict[str, Any]:
        token_hash = TokenService.hash_di(token)
        password_hash: str | None = None
        if self._repo.richiede_password(token_hash):
            valida_nuova_password(password, password_confirm, user=None, code=E_ISCRIZIONE_PASSWORD,
                                  campo=CAMPO_PASSWORD)
            password_hash = make_password(password)
        with campi_db_sul_corpo(_CAMPI_PAYLOAD_CONFERMA), transaction.atomic():
            esito = self._repo.conferma(token_hash=token_hash, password_hash=password_hash, ip=ip)
        codice = str(esito["esito"])
        return {"esito": codice, "message": MESSAGGI_ESITO.get(codice, codice)}

    # Scopo: Il modulo della porta (Q-BE-A-1 (a)): cio' che la pagina anonima
    #        propone, in una lettura sola. Le utility che l'azienda tiene
    #        aperte (vuote = iscrizione chiusa, una = nessuna scelta), le nature
    #        del ruolo cliente col default dell'azienda, e per ogni natura i
    #        tipi di indirizzo e le forme giuridiche; stati e province.
    # ⛔ Le regole sono le stesse dei lookup dell'operatore (stessi
    #    repository): qui cambia solo chi le chiede.
    def modulo(self, *, indirizzo: str) -> dict[str, Any]:
        azienda = int(self._porta(indirizzo)["emittente_soggetto_ruolo_id"])
        resolver = SoggettiRepository().get_config_resolver(
            TIPO_RUOLO_ISCRIZIONE,
            contesto_cascata={"emittente_fiscale_id": self._repo.emittente_fiscale_id(azienda)},
        )
        ErrorManager.require(resolver is not None, code="E_ANAG_NOT_FOUND",
                             message="Tipo ruolo non trovato.",
                             detail=f"Nessun tipo ruolo con codice '{TIPO_RUOLO_ISCRIZIONE}'.")
        assert resolver is not None
        lookup = LookupRepository()
        nature = resolver["tipi_soggetto_dettaglio"]
        geo = GeoService()
        return {
            "utilities": self._repo.utility_aperte(azienda),
            "nature": nature,
            "default_tipo_soggetto_dettaglio_id": resolver["default_tipo_soggetto_dettaglio_id"],
            "per_natura": {
                str(n["id"]): {
                    "tipi_indirizzo": lookup.list_tipi_indirizzo_proponibili("natura", n["id"]),
                    "forme_giuridiche": lookup.list_forme_giuridiche(tipo_soggetto_dettaglio_id=n["id"]),
                }
                for n in nature
            },
            "stati": geo.lookup_stati(),
            "province": geo.lookup_province(),
        }

    # Scopo: Le ricerche geografiche del modulo anonimo (comuni, codici
    #        postali del comune, stradario del comune, stradario generale):
    #        le stesse letture dell'operatore, solo da una porta accesa.
    def comuni(self, *, indirizzo: str, search: str | None, limit: int, offset: int) -> tuple[list[dict[str, Any]], int]:
        self._porta(indirizzo)
        return LookupRepository().search_comuni(search=search, limit=limit, offset=offset)

    def codici_postali(self, *, indirizzo: str, comune_id: int, limit: int) -> tuple[list[dict[str, Any]], int]:
        self._porta(indirizzo)
        return GeoService().list_codici_postali_paginated(comune_id=comune_id, limit=limit, offset=0)

    def stradario(self, *, indirizzo: str, comune_id: int | None, search: str | None, limit: int) -> list[dict[str, Any]]:
        self._porta(indirizzo)
        return LookupRepository().search_stradario(comune_id=comune_id, search=search, limit=limit)

    def stradario_generale(
        self, *, indirizzo: str, search: str | None, toponomastica_id: int | None, limit: int,
    ) -> list[dict[str, Any]]:
        self._porta(indirizzo)
        return LookupRepository().search_stradario_generale(
            search=search, toponomastica_id=toponomastica_id, limit=limit,
        )

    # La porta accesa dell'indirizzo della richiesta, o il rifiuto: le letture
    # anonime servono le pagine di un'azienda, non chiunque.
    def _porta(self, indirizzo: str) -> dict[str, Any]:
        porta = self._porte.porta_dell_indirizzo(indirizzo)
        ErrorManager.require(porta is not None, code=E_PORTA_NON_TROVATA,
                             message="Questo indirizzo non e' la porta di nessuna azienda.")
        assert porta is not None
        return porta

    # ⭐ `scadenza` e' una data e ora, non una durata (Q-RA1-1, 2026-12-09):
    #    la durata del link la decide il verbo, non il BE, e si passa cio' che
    #    il verbo ha reso. Gli inviti e il reset passano `scadenza_ore`
    #    perche' la loro durata e' una costante del BE.
    def _spedisci(self, email: str, link: str, scadenza: Any, *, azienda_sr_id: int) -> None:
        try:
            self._email.send_email(
                codice_template=TEMPLATE_ISCRIZIONE,
                destinatario=email,
                variabili={
                    "azienda": nome_azienda_nelle_email(azienda_sr_id, self._porte),
                    "link": link,
                    "scadenza": format_datetime(scadenza),
                },
                ambito="SISTEMA",
            )
        except Exception:
            # Mai l'indirizzo nel log: la risposta non deve rivelare niente,
            # nemmeno a chi legge i log (B-11).
            logger.exception("iscrizione.email_non_spedita")


# Scopo: I campi facoltativi presenti nel corpo, letti per tipo (il tipo SQL
#        dell'argomento del verbo, dal repository). Una chiave
#        assente non si manda (vale il DEFAULT del verbo); `null` e il vuoto
#        valgono «non detto».
def _facoltativi(payload: dict[str, Any]) -> dict[str, Any]:
    letti: dict[str, Any] = {}
    for nome in CAMPI_FACOLTATIVI_ISCRIZIONE:
        if nome not in payload:
            continue
        tipo = TIPI_FACOLTATIVI_ISCRIZIONE[nome]
        if tipo in ("integer", "bigint"):
            letti[nome] = _V.optional_int(payload, nome)
        elif tipo == "date":
            letti[nome] = _V.optional_date(payload, nome)
        elif tipo == "numeric":
            letti[nome] = _V.optional_decimal(payload, nome)
        else:
            letti[nome] = _V.optional_string(payload, nome)
    return letti
