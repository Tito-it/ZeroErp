# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La richiesta all'amministratore. Chi e' fermato da
#        `E_MODIFICA_RISERVATA_AMMINISTRATORE` chiede dal software; un
#        SUPER_ADMIN risponde. Le regole (chi puo', in che stato, che cosa e'
#        una richiesta doppia) stanno nei verbi del database: qui si legge il
#        corpo e si traducono gli errori. Ogni verbo e' una sola istruzione:
#        la transazione e' la sua.
#        Guida: docs/it/guide/gestione-pratiche.md.
# ------------------------------------------------------------

from datetime import datetime
from typing import Any

from apps.core.services.payload_helpers import PayloadValidator, make_db_errors_translator
from apps.pratiche.db.richieste_amministratore_repository import RichiesteAmministratoreRepository

_FN = "richieste_amministratore_service"
_V = PayloadValidator(validation_code="E_PRATICA_VALIDATION")
_db_errors = make_db_errors_translator(
    fn_prefix=_FN,
    fallback_code="E_PRATICA_VALIDATION",
    fallback_message="Operazione sulla richiesta all'amministratore non riuscita.",
)

# Il contratto dei corpi, letto anche dallo schema OpenAPI delle view.
CAMPI_INVIO: frozenset[str] = frozenset({
    "target_tipo", "target_chiave", "codice_rifiuto", "campo", "nota", "data_scadenza",
})
CAMPI_INVIO_OBBLIGATORI: frozenset[str] = frozenset({
    "target_tipo", "target_chiave", "codice_rifiuto",
})
CAMPI_CHIUSURA: frozenset[str] = frozenset({"esito", "risposta"})


# Scopo: L'operatore manda la richiesta sull'oggetto del rifiuto.
# Risultato: `pratica_id` e `gia_aperta`.
def invia(payload: dict[str, Any]) -> dict[str, Any]:
    _V.validate_allowed_keys(payload, allowed=CAMPI_INVIO)
    target_tipo = _V.require_string(payload, "target_tipo")
    target_chiave = _V.require_string(payload, "target_chiave")
    codice_rifiuto = _V.require_string(payload, "codice_rifiuto")
    campo = _V.optional_string(payload, "campo")
    nota = _V.optional_string(payload, "nota")
    data_scadenza = _V.optional_date(payload, "data_scadenza")
    with _db_errors("invia"):
        return RichiesteAmministratoreRepository().invia(
            target_tipo=target_tipo,
            target_chiave=target_chiave,
            codice_rifiuto=codice_rifiuto,
            campo=campo,
            nota=nota,
            data_scadenza=data_scadenza,
        )


# Scopo: Il SUPER_ADMIN risponde con uno degli esiti che il database ammette.
def chiudi(pratica_id: int, payload: dict[str, Any]) -> None:
    _V.validate_allowed_keys(payload, allowed=CAMPI_CHIUSURA)
    esito = _V.require_string(payload, "esito")
    risposta = _V.require_string(payload, "risposta")
    with _db_errors("chiudi"):
        RichiesteAmministratoreRepository().chiudi(pratica_id, esito=esito, risposta=risposta)


# Scopo: Chi ha chiesto ritira la sua richiesta.
def ritira(pratica_id: int) -> None:
    with _db_errors("ritira"):
        RichiesteAmministratoreRepository().ritira(pratica_id)


# Scopo: Chi ha chiesto segna letta la risposta.
def segna_letta(pratica_id: int) -> datetime:
    with _db_errors("segna_letta"):
        return RichiesteAmministratoreRepository().segna_letta(pratica_id)


# Scopo: Le richieste di chi chiama; senza `anche_concluse`, quelle da seguire.
def list_mie(
    auth_user_id: int, *, anche_concluse: bool, limit: int, offset: int,
) -> tuple[list[dict[str, Any]], int]:
    return RichiesteAmministratoreRepository().list_di_utente(
        auth_user_id, anche_concluse=anche_concluse, limit=limit, offset=offset,
    )


# Scopo: Le richieste di ogni azienda, per il SUPER_ADMIN.
def list_di_tutte_le_aziende(
    *, anche_concluse: bool, limit: int, offset: int,
) -> tuple[list[dict[str, Any]], int]:
    with _db_errors("list_di_tutte_le_aziende"):
        return RichiesteAmministratoreRepository().list_di_tutte_le_aziende(
            anche_concluse=anche_concluse, limit=limit, offset=offset,
        )
