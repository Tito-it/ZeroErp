# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La descrizione di una riga di documento letta dal payload, una sede
#        per preventivo, ordine, DDT e reso (§7 riga 4 di
#        brief-db-righe-documento-posizione-descrizione-note; regola del 2, ok
#        Tid 2026-12-10). Le due regole:
#          · alla NASCITA puo' mancare: vuota, la riempie il database con
#            quella dell'articolo (`trgfn_righe_default_posizione_descrizione`);
#          · in MODIFICA, se il payload la porta, non puo' essere vuota: quel
#            default e' solo della nascita, e la colonna e' NOT NULL.
#        In entrambe al massimo `DESCRIZIONE_RIGA_MAX` caratteri, senza spazi in
#        testa e in coda; un rifiuto e' un 400 col codice di validazione del
#        documento (quello del validatore) e `field: descrizione`.
# ------------------------------------------------------------

from __future__ import annotations

from typing import Any

from apps.core.services.payload_helpers import PayloadValidator

_CHIAVE = "descrizione"

# Specchio di `varchar(200)` sulle righe dei quattro documenti (D-RD-2). Il
# confronto con le colonne e' in `tests/db/test_riga_descrizione_db.py`; il
# gemello a video e' `FIELD_LENGTH.RIGA_DESCRIZIONE_MAX`.
DESCRIZIONE_RIGA_MAX = 200


# Scopo: La descrizione di una riga che nasce; None (assente, nulla o vuota)
#        lascia la scelta al database.
def descrizione_riga_nuova(
    validatore: PayloadValidator, payload: dict[str, Any], *, function_name: str,
) -> str | None:
    return validatore.optional_string(
        payload, _CHIAVE, max_len=DESCRIZIONE_RIGA_MAX, function_name=function_name,
    )


# Scopo: Normalizza SUL POSTO la descrizione fra i campi da aggiornare di una
#        riga. Assente = non si tocca; presente, deve esserci un testo.
def normalizza_descrizione_riga(
    validatore: PayloadValidator, campi: dict[str, Any], *, function_name: str,
) -> None:
    if _CHIAVE in campi:
        campi[_CHIAVE] = validatore.require_string(
            campi, _CHIAVE, max_len=DESCRIZIONE_RIGA_MAX, function_name=function_name,
        )
