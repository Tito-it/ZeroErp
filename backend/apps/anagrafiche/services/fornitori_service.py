# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Service layer per gestione fornitori.
#        Creazione (ruolo FO + fornitore + contatto + indirizzi) dalla madre del
#        DB `anagrafiche.fn_crea_fornitore`, per il BB delle specializzazioni
#        (`nasci_specializzazione`). Lista paginata, dettaglio, update.
# ------------------------------------------------------------

from __future__ import annotations

from typing import Any

from apps.anagrafiche.db.fornitori_repository import (
    FORNITORE_UPDATE_ALLOWED,
    FornitoriRepository,
)
from apps.anagrafiche.error_codes import (
    E_ANAG_NOT_FOUND,
    E_ANAG_VALIDAZIONE,
)
from apps.anagrafiche.services._validators import (
    extract_optional_fields,
    require_found,
)
from apps.anagrafiche.services.specializzazioni_service import (
    CHIAVI_NASCITA,
    SPEC_FORNITORE,
    nasci_specializzazione,
)
from apps.anagrafiche.services.valuta_resolver import resolve_valuta_default
from apps.core.services.error_manager import ErrorManager
from apps.core.services.payload_helpers import PayloadValidator


# Contratto della PATCH, validato QUI con 400 `E_ANAG_VALIDAZIONE` (2026-09-26):
# dal passaggio al BB `execute_dynamic_update` il repository rifiuta con
# `RuntimeError` (500) ogni colonna fuori whitelist — fino a quel giorno la
# scartava in silenzio. Parte dalle colonne scrivibili del repository.
_UPDATE_FORNITORE_KEYS: frozenset[str] = FORNITORE_UPDATE_ALLOWED

# Le chiavi della CREAZIONE: quelle che `crea_fornitore` legge (i campi di
# `_extract_fornitore_data`, il soggetto, contatto e indirizzi inline), come
# `_CREATE_KEYS_CLIENTE` e `_CREA_EMITTENTE_KEYS`. ⛔ Fino al 2026-11-21 la
# creazione non controllava le chiavi e scartava in silenzio quelle ignote: col
# regime rinominato `regime_fiscale_rf`, un payload con `regime_fiscale` creava
# un fornitore SENZA regime e rispondeva 200. Ora e' un 400 che la nomina.
# Le chiavi della nascita (soggetto, contatto, indirizzi) sono quelle di ogni
# specializzazione (`CHIAVI_NASCITA`, 2026-11-30).
_CREA_FORNITORE_KEYS: frozenset[str] = CHIAVI_NASCITA | frozenset({
    "codice",
    "valuta_id", "modalita_pagamento_id", "termine_pagamento_id",
    "ritenuta_acconto", "ritenuta_aliquota",
    "regime_fiscale_rf",
    "rating", "qualifica_scadenza",
    "note",
})

# Validator stateless del dominio (solo il codice errore): condivisibile.
_V = PayloadValidator(validation_code=E_ANAG_VALIDAZIONE)

# Il regime fiscale del fornitore (brief-db-fornitore-doppioni-del-soggetto,
# 2026-11-21): `regime_fiscale_rf`, FK su `config.regimi_fiscali.codice_interno`,
# nullable (un fornitore privato non ha regime). Il codice fuori catalogo lo
# rifiuta il DB prima della FK (`E_PADRE_INESISTENTE`, 400 sul campo, dal
# 2026-12-03); il vuoto e' NULL, come ogni campo facoltativo. Fino al
# 2026-11-21 era `regime_fiscale`, testo libero.


class FornitoriService:
    """Service per gestione fornitori completa."""

    def __init__(self) -> None:
        self._repo = FornitoriRepository()

    # =================================================================
    # Lista e dettaglio
    # =================================================================

    # Scopo: Lista paginata fornitori.
    def list_fornitori(self, **params: Any) -> tuple[list, int]:
        return self._repo.list_fornitori(**params)

    # Scopo: Risolve i filtri attivi della lista fornitori in dict
    #        {label_italiano: descrizione_leggibile} per l'header
    #        dell'export DEF-1. Stesso pattern di
    #        `ClientiService.resolve_filtri_export_label` /
    #        `SoggettiService.resolve_filtri_export_label`: sostituisce il
    #        dump JSON opaco ("stato_fornitore_id: 3") con etichette
    #        comprensibili ("Stato: Attivo").
    #
    #        Fallback: se il lookup non trova match (id obsoleto), usa
    #        "id=N" per non perdere informazione.
    def resolve_filtri_export_label(
        self,
        *,
        stato_fornitore_id: int | None = None,
    ) -> dict[str, Any]:
        out: dict[str, Any] = {}
        if stato_fornitore_id is not None:
            desc = self._repo.get_stato_fornitore_descrizione(
                stato_fornitore_id,
            )
            out["Stato"] = desc or f"id={stato_fornitore_id}"
        return out

    # Scopo: i valori che il form di un fornitore nuovo propone: la valuta
    #        dell'azienda di chi agisce, dal BB dei documenti
    #        (`resolve_valuta_default`: azienda, poi gestore). Chiavi sempre
    #        presenti, `None` se nessuna sorgente la da'.
    # ⚠️ E' una proposta del form: la madre non la scrive da se'.
    def form_defaults(self, *, auth_user_id: int | None) -> dict[str, Any]:
        return {
            "valuta_id": None, "valuta_codice": None, "valuta_descrizione": None,
            **resolve_valuta_default(auth_user_id=auth_user_id),
        }

    # Scopo: Dettaglio completo di un fornitore.
    def get_fornitore(self, fornitore_id: int) -> dict[str, Any]:
        return require_found(self._repo.get_fornitore(fornitore_id), "Fornitore non trovato.")

    # =================================================================
    # Aggiornamento
    # =================================================================

    # Scopo: Aggiorna campi editabili di un fornitore (pagamento, fiscale, rating, note).
    def update_fornitore(self, fornitore_id: int, payload: dict[str, Any]) -> dict[str, Any]:
        _V.validate_allowed_keys(
            payload, allowed=_UPDATE_FORNITORE_KEYS, message="Payload fornitore non valido.",
        )
        # Verifica che il fornitore esista
        self.get_fornitore(fornitore_id)
        # Un PATCH vuoto e' un 400, non il 404 che dava il rowcount (2026-10-14).
        _V.require_campi_da_aggiornare(payload)
        updated = self._repo.update_fornitore(fornitore_id, payload)
        ErrorManager.require(updated, code=E_ANAG_NOT_FOUND, message="Fornitore non trovato.")
        return {"updated": True}

    # =================================================================
    # Creazione fornitore
    # =================================================================

    # Scopo: Crea un fornitore completo: ruolo FO, fornitore nello stato VE,
    #        contatto del ruolo (opzionale) e indirizzi del ruolo, con la madre
    #        del DB `anagrafiche.fn_crea_fornitore` (un'istruzione: atomica, e i
    #        trigger DEFERRED degli indirizzi obbligatori trovano tutto).
    #        Qui restano le chiavi e i campi del fornitore; soggetto, contatto
    #        inline, indirizzi e vincoli sono del BB `nasci_specializzazione`.
    #        Risultato: dict con id del fornitore e soggetto_ruolo_id.
    # ⭐ Dal 2026-10-18 (2b-2, lotto 4): fino ad allora i quattro passi stavano
    #    qui dentro un `transaction.atomic`.
    def crea_fornitore(self, payload: dict[str, Any]) -> dict[str, Any]:
        _V.validate_allowed_keys(
            payload, allowed=_CREA_FORNITORE_KEYS, message="Payload fornitore non valido.",
        )
        fornitore_data = self._extract_fornitore_data(payload)
        # ⭐ La nascita e' quella di ogni specializzazione (BB
        #    `nasci_specializzazione`, D-BE-T13-1, 2026-11-30): soggetto,
        #    contatto e indirizzi del ruolo, madre del DB, vincoli tradotti.
        return nasci_specializzazione(SPEC_FORNITORE, payload, fornitore_data)

    # Scopo: Estrae i campi opzionali del fornitore dal payload via extract_optional_fields.
    def _extract_fornitore_data(self, payload: dict[str, Any]) -> dict[str, Any]:
        # codice incluso solo se fornito (altrimenti il DB lo genera se
        # sistema_codici configurato); i bool a None = "non fornito" → default DB.
        return extract_optional_fields(
            payload,
            ints=("valuta_id", "modalita_pagamento_id", "termine_pagamento_id",
                  "rating"),
            bools=("ritenuta_acconto",),
            strings=("codice", "regime_fiscale_rf", "note"),
            numeric=("ritenuta_aliquota",),
            dates=("qualifica_scadenza",),
        )
