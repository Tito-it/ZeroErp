# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le note di RIGA di un documento di vendita sulla PAGINA delle sue
#        righe (`righe/lista/`), per vederle a video accanto alla riga a cui
#        sono agganciate (§7 riga 3 di brief-db-righe-documento-posizione-
#        descrizione-note): ogni riga porta `note_prima` (`BEFORE`) e
#        `note_dopo` (`AFTER`), due elenchi anche vuoti.
#        Una sede per i cinque documenti del perimetro: preventivo, ordine,
#        DDT, reso, fattura.
#
#        Confini:
#         - a video la nota si vede SEMPRE (D-RD-5, D-RD-21): qui si leggono
#           tutte, da stampare e interne; `in_stampa` viaggia con la nota e il
#           frontend lo mostra. Quali note vanno sulla carta e' un'altra
#           lettura (`_note_di_stampa`, sul verdetto di `fn_note_da_stampare`);
#         - chi puo' cambiarle lo dice il DB (lucchetto delle note da stampare
#           fuori bozza, D-RD-16; note di riga della fattura solo dalla
#           generazione, D-RD-19): qui non si decide niente.
#
# ⚠️ Una riga senza chiave (la testa sintetica di un kit in fattura, che non ha
#    `fatture_righe_id`) ha due elenchi vuoti: le note del kit sono il giro
#    del §15 del brief (ancora `KIT`).
# ------------------------------------------------------------

from __future__ import annotations

import logging
from collections.abc import Mapping
from typing import Any

from apps.core.db.partitioned_note_repository import PartitionedNoteRepository

logger = logging.getLogger(__name__)

# La posizione di una nota di riga e la chiave sulla riga: lo stesso
# vocabolario della stampa (`_note_di_stampa.CHIAVI_RIGA`, che lo importa da
# qui), ristretto dal CHECK di `vendite.note.posizione`.
CHIAVI_RIGA: Mapping[str, str] = {
    "BEFORE": "note_prima",
    "AFTER": "note_dopo",
}

# I campi di una nota a video: quanto serve per mostrarla (testo, stile,
# lingua, il segno «non si stampa») e per aprirla (`id`).
_CAMPI_NOTA_A_VIDEO: tuple[str, ...] = (
    "id", "testo", "testo_md", "in_stampa",
    "stile_codice_interno", "stile_descrizione", "lingua_codice_iso",
)


# Scopo: raggruppa le note lette per riga e posizione.
# ⚠️ Una posizione di riga che il vocabolario non conosce (il modello ne ha
#    aggiunta una e la videata non e' allineata) NON ferma la lista delle righe
#    e NON fa sparire la nota: va in `note_dopo`, dove l'operatore la vede, e
#    il log lo dice come errore col documento e la nota.
def note_per_riga(
    note: list[dict[str, Any]], *, target_tipo: str, documento_id: Any,
) -> dict[int, dict[str, list[dict[str, Any]]]]:
    per_riga: dict[int, dict[str, list[dict[str, Any]]]] = {}
    for n in note:
        chiave = CHIAVI_RIGA.get(n["posizione"])
        if chiave is None:
            logger.error(
                "Nota di riga con posizione sconosciuta alla videata: %s %s, nota %s, posizione %r",
                target_tipo, documento_id, n["id"], n["posizione"],
            )
            chiave = CHIAVI_RIGA["AFTER"]
        gruppi = per_riga.setdefault(n["target_riga_id"], {})
        gruppi.setdefault(chiave, []).append({c: n[c] for c in _CAMPI_NOTA_A_VIDEO})
    return per_riga


class NoteDiRigaPaginaMixin:
    """Aggiunge `note_prima` / `note_dopo` alle righe della PAGINA
    (`list_righe_pagina` del BB `RigheListaMixin`). Va PRIMA del BB nelle basi
    della classe: chiama la pagina del BB e la arricchisce.

    Le sottoclassi definiscono:

    - ``_righe_note``: il `PartitionedNoteRepository` della partizione del
      documento (``NOTE_REPO_ORDINE``);

    e possono ridefinire:

    - ``_righe_note_chiave``: la colonna della pagina che porta l'id della
      riga in tabella, cioe' il `target_riga_id` delle note (default ``"id"``;
      ``"fatture_righe_id"`` sulla fattura).
    """

    _righe_note: PartitionedNoteRepository
    _righe_note_chiave: str = "id"

    # Scopo: la pagina del BB, con le note di riga su ogni riga. Una lettura
    #        sola per la pagina; nessuna se la pagina non ha righe con chiave.
    def list_righe_pagina(
        self, documento_id: Any, **opzioni: Any,
    ) -> tuple[list[dict[str, Any]], int]:
        righe, totale = super().list_righe_pagina(documento_id, **opzioni)  # type: ignore[misc]
        chiave = self._righe_note_chiave
        ids = sorted({r[chiave] for r in righe if r.get(chiave) is not None})
        per_riga = note_per_riga(
            self._righe_note.list_note_di_righe(documento_id, ids),
            target_tipo=self._righe_note.target_tipo,
            documento_id=documento_id,
        )
        for r in righe:
            gruppi = per_riga.get(r.get(chiave)) or {}
            for nome in CHIAVI_RIGA.values():
                r[nome] = gruppi.get(nome, [])
        return righe, totale
