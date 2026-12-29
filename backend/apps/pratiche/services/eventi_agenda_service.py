# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Gli eventi dell'agenda di un operatore. Le regole (durata, ripetizione,
#        visibilita', azienda, collegamento) stanno nei verbi del database: qui
#        si legge il corpo e si traducono gli errori. Ogni verbo e' una sola
#        istruzione: la transazione e' la sua.
#        Guida: docs/it/guide/gestione-pratiche.md, «Gli eventi».
# ------------------------------------------------------------

from datetime import date, datetime
from typing import Any

from apps.core.api.payload_validators import optional_istante
from apps.core.services.error_manager import ErrorManager
from apps.core.services.list_helpers import collezione_completa, validate_enum_param
from apps.core.services.payload_helpers import PayloadValidator, make_db_errors_translator
from apps.pratiche.db.eventi_agenda_repository import EventiAgendaRepository
from apps.pratiche.services.agenda_service import VISTA_PERSONALE, VISTE

_FN = "eventi_agenda_service"
_CODICE = "E_PRATICA_VALIDATION"
_V = PayloadValidator(validation_code=_CODICE)
_db_errors = make_db_errors_translator(
    fn_prefix=_FN,
    fallback_code=_CODICE,
    fallback_message="Operazione sull'evento dell'agenda non riuscita.",
)

# Il contratto del corpo, letto anche dallo schema OpenAPI delle view.
CAMPI_EVENTO: frozenset[str] = frozenset({
    "titolo", "visibilita", "note",
    "inizio", "fine", "giorno_dal", "giorno_al",
    "ripeti_unita", "ripeti_ogni", "ripeti_giorni", "ripeti_fino_al",
    "billing_account_id", "pratica_id",
})
CAMPI_EVENTO_OBBLIGATORI: frozenset[str] = frozenset({"titolo", "visibilita"})


# Scopo: Un istante con l'offset, o il campo da correggere.
def _istante(payload: dict[str, Any], campo: str) -> datetime | None:
    try:
        return optional_istante(payload, campo)
    except ValueError as exc:
        ErrorManager.raise_error(
            code=_CODICE,
            message="Data e ora non valide.",
            detail=f"`{campo}`: atteso un istante ISO 8601 con l'offset ({exc}).",
            context={"field": campo},
            function_name=f"{_FN}._istante",
            log_to_db=False,
        )


# Scopo: Il corpo nella forma del verbo: ogni campo c'e', `None` se vuoto.
def _campi(payload: dict[str, Any]) -> dict[str, Any]:
    _V.validate_allowed_keys(payload, allowed=CAMPI_EVENTO)
    giorni = payload.get("ripeti_giorni")
    return {
        "titolo": _V.optional_string(payload, "titolo"),
        "visibilita": _V.optional_string(payload, "visibilita"),
        "note": _V.optional_string(payload, "note"),
        "inizio": _istante(payload, "inizio"),
        "fine": _istante(payload, "fine"),
        "giorno_dal": _V.optional_date(payload, "giorno_dal"),
        "giorno_al": _V.optional_date(payload, "giorno_al"),
        "ripeti_unita": _V.optional_string(payload, "ripeti_unita"),
        "ripeti_ogni": _V.optional_smallint(payload, "ripeti_ogni"),
        "ripeti_giorni": (
            None if giorni is None else _V.interi_positivi(giorni, campo="ripeti_giorni", massimo=7)),
        "ripeti_fino_al": _V.optional_date(payload, "ripeti_fino_al"),
        "billing_account_id": _V.optional_positive_int(payload, "billing_account_id"),
        "pratica_id": _V.optional_positive_int(payload, "pratica_id"),
    }


# Scopo: Gli eventi del periodo, uno per occorrenza: propri e condivisi con chi
#        guarda, o i soli condivisi nella vista del reparto.
# Note: il periodo massimo e il rifiuto della vista del reparto sono del database.
def leggi(*, dal: date | None, al: date | None, vista: str | None) -> dict[str, Any]:
    scelta = validate_enum_param(
        vista,
        allowed=VISTE,
        param_name="vista",
        error_code=_CODICE,
        function_name=f"{_FN}.leggi",
    ) or VISTA_PERSONALE
    ErrorManager.require(
        dal is not None and al is not None,
        code=_CODICE,
        message="Il periodo degli eventi e' obbligatorio.",
        detail="`dal` e `al` vanno insieme.",
        context={"field": "dal" if dal is None else "al"},
        function_name=f"{_FN}.leggi",
        log_to_db=False,
    )
    assert dal is not None and al is not None
    with _db_errors("leggi"):
        return collezione_completa(EventiAgendaRepository().list_eventi(dal, al, scelta))


# Scopo: Crea un evento di chi agisce.
def crea(payload: dict[str, Any]) -> str:
    campi = _campi(payload)
    with _db_errors("crea"):
        return EventiAgendaRepository().salva(campi, evento_uid=None)


# Scopo: Riscrive per intero un proprio evento; se si ripete, tutta la serie.
# Note: ⚠️ il verbo svuota cio' che non riceve. Una chiave dimenticata dal
#       chiamante cancellerebbe un dato in silenzio, quindi qui ci sono tutte:
#       chi vuole svuotare un campo manda `null`.
def riscrivi(evento_uid: str, payload: dict[str, Any]) -> str:
    campi = _campi(payload)
    mancanti = sorted(CAMPI_EVENTO - payload.keys())
    ErrorManager.require(
        not mancanti,
        code=_CODICE,
        message="La modifica di un evento vuole tutti i campi.",
        detail=f"Mancano: {', '.join(mancanti)}. Un campo vuoto si manda `null`.",
        context={"mancanti": mancanti},
        function_name=f"{_FN}.riscrivi",
        log_to_db=False,
    )
    with _db_errors("riscrivi"):
        return EventiAgendaRepository().salva(campi, evento_uid=evento_uid)


# Scopo: Toglie una data da un proprio evento che si ripete.
# Risultato: falso se era l'ultima, e allora l'evento e' eliminato.
def salta(evento_uid: str, payload: dict[str, Any]) -> bool:
    _V.validate_allowed_keys(payload, allowed=frozenset({"giorno"}))
    giorno = _V.require_date(payload, "giorno")
    with _db_errors("salta"):
        return EventiAgendaRepository().salta_data(evento_uid, giorno)


# Scopo: Elimina un proprio evento; se si ripete, tutta la serie.
def elimina(evento_uid: str) -> None:
    with _db_errors("elimina"):
        EventiAgendaRepository().elimina(evento_uid)
