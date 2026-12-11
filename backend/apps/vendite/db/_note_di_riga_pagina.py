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
# ⭐ La testa di un kit in fattura non e' una riga in tabella (non ha
#    `fatture_righe_id`): le sue note hanno l'ancora `KIT` e si agganciano per
#    `kit_key` (D-KT-2, §15 del brief). La testa si puo' ripetere con la stessa
#    chiave (due periodi, due aliquote): le note vanno su ognuna.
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


# La chiave del gruppo di una nota: l'id della riga, o la `kit_key` della testa
# (il tipo li distingue: un intero e un testo non si confondono).
ChiaveRiga = int | str


# Scopo: raggruppa le note lette per riga (o testa di kit) e posizione.
# ⚠️ Una posizione di riga che il vocabolario non conosce (il modello ne ha
#    aggiunta una e la videata non e' allineata) NON ferma la lista delle righe
#    e NON fa sparire la nota: va in `note_dopo`, dove l'operatore la vede, e
#    il log lo dice come errore col documento e la nota.
def note_per_riga(
    note: list[dict[str, Any]], *, target_tipo: str, documento_id: Any,
) -> dict[ChiaveRiga, dict[str, list[dict[str, Any]]]]:
    per_riga: dict[ChiaveRiga, dict[str, list[dict[str, Any]]]] = {}
    for n in note:
        chiave = CHIAVI_RIGA.get(n["posizione"])
        if chiave is None:
            logger.error(
                "Nota di riga con posizione sconosciuta alla videata: %s %s, nota %s, posizione %r",
                target_tipo, documento_id, n["id"], n["posizione"],
            )
            chiave = CHIAVI_RIGA["AFTER"]
        riga = n["target_kit_key"] if n["anchor_tipo"] == "KIT" else n["target_riga_id"]
        gruppi = per_riga.setdefault(riga, {})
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
      ``"fatture_righe_id"`` sulla fattura);
    - ``_righe_note_chiave_kit``: la colonna con la chiave del kit, dove fra
      le righe ci sono teste di kit (``"kit_key"`` sulla fattura); ``None``,
      il default, dove non ce ne sono.
    """

    _righe_note: PartitionedNoteRepository
    _righe_note_chiave: str = "id"
    _righe_note_chiave_kit: str | None = None

    # Scopo: la chiave delle note di una riga della pagina: il suo id, o la
    #        chiave del kit se e' la testa di un kit. La colonna del kit si
    #        legge STRETTA: se sparisce dalla vista e' un errore, non una testa
    #        senza note.
    def _chiave_note(self, riga: Mapping[str, Any]) -> ChiaveRiga | None:
        riga_id = riga.get(self._righe_note_chiave)
        if riga_id is not None or self._righe_note_chiave_kit is None:
            return riga_id
        return riga[self._righe_note_chiave_kit]

    # Scopo: la pagina del BB, con le note di riga su ogni riga. Una lettura
    #        sola per la pagina; nessuna se la pagina non ha righe con chiave.
    def list_righe_pagina(
        self, documento_id: Any, **opzioni: Any,
    ) -> tuple[list[dict[str, Any]], int]:
        righe, totale = super().list_righe_pagina(documento_id, **opzioni)  # type: ignore[misc]
        chiavi = [self._chiave_note(r) for r in righe]
        ids = sorted({c for c in chiavi if isinstance(c, int)})
        kit_keys = sorted({c for c in chiavi if isinstance(c, str)})
        per_riga = note_per_riga(
            self._righe_note.list_note_di_righe(documento_id, ids, kit_keys=kit_keys),
            target_tipo=self._righe_note.target_tipo,
            documento_id=documento_id,
        )
        for r, chiave in zip(righe, chiavi, strict=True):
            gruppi = per_riga.get(chiave, {}) if chiave is not None else {}
            for nome in CHIAVI_RIGA.values():
                # Un elenco per riga: la testa di un kit si puo' ripetere.
                r[nome] = list(gruppi.get(nome, ()))
        return righe, totale
