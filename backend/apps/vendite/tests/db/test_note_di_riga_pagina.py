# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il BB `NoteDiRigaPaginaMixin` senza DB (§7 riga 3 di
#        brief-db-righe-documento-posizione-descrizione-note): le note di
#        riga sulla pagina, per chiave della riga, nelle due posizioni; la
#        testa di un kit con le note del kit, per `kit_key`; nessuna lettura
#        di note per una pagina vuota; una posizione sconosciuta resta a video.
#        E i cinque documenti del perimetro dichiarano la loro partizione.
# ------------------------------------------------------------
"""
Indice test eseguiti:
1) NotePerRigaTests.test_raggruppa_per_riga_e_posizione
2) NotePerRigaTests.test_posizione_sconosciuta_resta_a_video
3) NoteDiRigaPaginaMixinTests.test_le_note_vanno_sulla_riga_per_chiave
4) NoteDiRigaPaginaMixinTests.test_le_note_del_kit_vanno_su_ogni_testa
5) NoteDiRigaPaginaMixinTests.test_la_colonna_del_kit_si_legge_stretta
6) NoteDiRigaPaginaMixinTests.test_pagina_vuota_non_legge_le_note
7) NoteDiRigaPaginaMixinTests.test_i_cinque_documenti_dichiarano_la_partizione
"""
from __future__ import annotations

import unittest
from typing import Any
from unittest.mock import MagicMock

from apps.vendite.db._note_di_riga_pagina import NoteDiRigaPaginaMixin, note_per_riga
from apps.vendite.db.ddt_repository import DdtRepository
from apps.vendite.db.fatture_repository import FattureRepository
from apps.vendite.db.note_repositories import (
    NOTE_REPO_DDT,
    NOTE_REPO_FATTURA,
    NOTE_REPO_ORDINE,
    NOTE_REPO_PREVENTIVO,
    NOTE_REPO_RESO,
)
from apps.vendite.db.ordini_repository import OrdiniRepository
from apps.vendite.db.preventivi_repository import PreventiviRepository
from apps.vendite.db.resi_repository import ResiRepository


# `riga`: l'id di una riga, o la `kit_key` della testa di un kit.
def _nota(id_: int, riga: int | str, posizione: str, testo: str, *, in_stampa: bool = True) -> dict[str, Any]:
    kit = isinstance(riga, str)
    return {
        "id": id_, "anchor_tipo": "KIT" if kit else "RIGA",
        "target_riga_id": None if kit else riga, "target_kit_key": riga if kit else None,
        "posizione": posizione, "testo": testo,
        "testo_md": testo, "in_stampa": in_stampa, "stile_codice_interno": "NORMALE",
        "stile_descrizione": "Normale", "lingua_codice_iso": "it", "seq": 10,
    }


class NotePerRigaTests(unittest.TestCase):
    def test_raggruppa_per_riga_e_posizione(self):
        gruppi = note_per_riga(
            [_nota(1, 7, "BEFORE", "a"), _nota(2, 7, "AFTER", "b"), _nota(3, 8, "AFTER", "c", in_stampa=False)],
            target_tipo="ORDINE_VENDITA", documento_id=1,
        )
        self.assertEqual([n["testo"] for n in gruppi[7]["note_prima"]], ["a"])
        self.assertEqual([n["testo"] for n in gruppi[7]["note_dopo"]], ["b"])
        self.assertIs(gruppi[8]["note_dopo"][0]["in_stampa"], False)
        # Solo i campi della videata: niente riga, posizione o seq.
        self.assertNotIn("target_riga_id", gruppi[7]["note_dopo"][0])

    def test_posizione_sconosciuta_resta_a_video(self):
        with self.assertLogs("apps.vendite.db._note_di_riga_pagina", level="ERROR"):
            gruppi = note_per_riga([_nota(1, 7, "ALTROVE", "x")], target_tipo="DDT_VENDITA", documento_id=3)
        self.assertEqual([n["testo"] for n in gruppi[7]["note_dopo"]], ["x"])


class _Base:
    def __init__(self, righe: list[dict[str, Any]]) -> None:
        self.righe = righe

    def list_righe_pagina(self, documento_id: Any, **opzioni: Any):
        return self.righe, len(self.righe)


def _repo(righe: list[dict[str, Any]], note: list[dict[str, Any]], chiave: str = "id",
          chiave_kit: str | None = None):
    note_repo = MagicMock()
    note_repo.target_tipo = "FATTURA"
    note_repo.list_note_di_righe.return_value = note

    class Repo(NoteDiRigaPaginaMixin, _Base):
        _righe_note = note_repo
        _righe_note_chiave = chiave
        _righe_note_chiave_kit = chiave_kit

    return Repo(righe), note_repo


class NoteDiRigaPaginaMixinTests(unittest.TestCase):
    def test_le_note_vanno_sulla_riga_per_chiave(self):
        righe = [
            {"riga_key": "R:5", "fatture_righe_id": 5},
            {"riga_key": "K:1:abc", "fatture_righe_id": None},  # testa di un kit
        ]
        repo, note_repo = _repo(righe, [_nota(1, 5, "AFTER", "dopo")], chiave="fatture_righe_id")
        pagina, totale = repo.list_righe_pagina(9, limit=50)
        self.assertEqual(totale, 2)
        note_repo.list_note_di_righe.assert_called_once_with(9, [5], kit_keys=[])
        self.assertEqual([n["testo"] for n in pagina[0]["note_dopo"]], ["dopo"])
        self.assertEqual(pagina[0]["note_prima"], [])
        self.assertEqual((pagina[1]["note_prima"], pagina[1]["note_dopo"]), ([], []))

    # La testa si ripete con la stessa chiave (due periodi): le note su
    # ognuna, in elenchi distinti. Una riga sciolta non le prende.
    def test_le_note_del_kit_vanno_su_ogni_testa(self):
        righe = [
            {"fatture_righe_id": 5, "kit_key": None},
            {"fatture_righe_id": None, "kit_key": "ORD:1:R:2"},
            {"fatture_righe_id": None, "kit_key": "ORD:1:R:2"},
            {"fatture_righe_id": None, "kit_key": "ORD:1:R:3"},
        ]
        repo, note_repo = _repo(
            righe, [_nota(1, "ORD:1:R:2", "BEFORE", "del kit")],
            chiave="fatture_righe_id", chiave_kit="kit_key",
        )
        pagina, _ = repo.list_righe_pagina(9, limit=50)
        note_repo.list_note_di_righe.assert_called_once_with(
            9, [5], kit_keys=["ORD:1:R:2", "ORD:1:R:3"],
        )
        self.assertEqual(
            [[n["testo"] for n in r["note_prima"]] for r in pagina],
            [[], ["del kit"], ["del kit"], []],
        )
        self.assertIsNot(pagina[1]["note_prima"], pagina[2]["note_prima"])

    def test_la_colonna_del_kit_si_legge_stretta(self):
        repo, _ = _repo([{"fatture_righe_id": None}], [],
                        chiave="fatture_righe_id", chiave_kit="kit_key")
        with self.assertRaises(KeyError):
            repo.list_righe_pagina(9, limit=50)

    def test_pagina_vuota_non_legge_le_note(self):
        repo, note_repo = _repo([], [])
        self.assertEqual(repo.list_righe_pagina(9, limit=50), ([], 0))
        note_repo.list_note_di_righe.assert_called_once_with(9, [], kit_keys=[])

    def test_i_cinque_documenti_dichiarano_la_partizione(self):
        attesi = {
            PreventiviRepository: (NOTE_REPO_PREVENTIVO, "id"),
            OrdiniRepository: (NOTE_REPO_ORDINE, "id"),
            DdtRepository: (NOTE_REPO_DDT, "id"),
            ResiRepository: (NOTE_REPO_RESO, "id"),
            FattureRepository: (NOTE_REPO_FATTURA, "fatture_righe_id"),
        }
        for cls, (note_repo, chiave) in attesi.items():
            with self.subTest(cls=cls.__name__):
                self.assertTrue(issubclass(cls, NoteDiRigaPaginaMixin))
                self.assertIs(cls._righe_note, note_repo)
                self.assertEqual(cls._righe_note_chiave, chiave)
                # Solo in fattura ci sono teste di kit fra le righe.
                self.assertEqual(
                    cls._righe_note_chiave_kit,
                    "kit_key" if cls is FattureRepository else None,
                )
