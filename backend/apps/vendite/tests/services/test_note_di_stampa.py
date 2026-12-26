# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test unit di `_note_di_stampa` (lotto D di
#        brief-db-righe-documento-posizione-descrizione-note, §7 riga 6): le
#        note da stampare nella forma dei modelli standard, e l'aggancio alle
#        righe nei builder di preventivo, fattura e contratto (le tre chiavi
#        di riga: `id`, `fatture_righe_id`, `override_riga_id`). Mock-only sul
#        repository: QUALI note si stampano lo decide il DB, e lo prova il
#        pgTAP `vendite/test-note-da-stampare-v1`.
# ------------------------------------------------------------

"""
Indice test eseguiti:
 1) test_testata_nelle_tre_chiavi — HEADER/SEZIONE/FOOTER in intestazione,
    sezione, piede; le tre chiavi ci sono anche vuote
 2) test_riga_prima_e_dopo_nell_ordine_di_arrivo — BEFORE/AFTER per riga,
    nell'ordine in cui la funzione le consegna
 3) test_markdown_diventa_html_marcato — `html` e' Markup ripulito, `testo` vuoto
 4) test_testo_semplice_senza_html — `html` None, il testo resta com'e'
    (l'escape lo fa il render)
 5) test_posizione_sconosciuta_ferma_la_stampa — E_DOCUMENTI_RENDER_FAILED
 6) test_riga_senza_id_ha_elenchi_vuoti — una testa di kit senza note
 6b) test_note_del_kit_su_ogni_testa — ancora KIT, per `kit_key`; e nel log se
    la testa non c'e'
 6c) test_chiave_kit_si_legge_stretta
 7) test_elenchi_nuovi_per_ogni_riga — due righe non condividono un elenco
 8) test_nota_su_riga_fuori_contesto_nel_log — avviso, e niente avviso con
    `avvisa_orfane=False`
 9) test_sulle_righe_non_tocca_le_righe_in_ingresso
10) test_preventivo_aggancia_per_id — builder: chiamata col tipo PREVENTIVO,
    `note_documento` nel contesto, note sulla riga giusta
11) test_fattura_aggancia_per_fatture_righe_id — e la testa del kit per `kit_key`
12) test_contratto_anteprima_aggancia_per_override_riga_id
"""

from __future__ import annotations

from typing import Any
from unittest.mock import MagicMock

from django.test import SimpleTestCase
from markupsafe import Markup

from apps.core.services.service_errors import ServiceError
from apps.vendite.services._note_di_stampa import leggi_note_di_stampa


def _nota(
    *,
    anchor: str = "RIGA",
    posizione: str = "AFTER",
    riga: int | None = 10,
    kit: str | None = None,
    testo: str = "t",
    md: bool = False,
    stile: str = "NORMALE",
) -> dict[str, Any]:
    return {
        "target_riga_id": riga if anchor == "RIGA" else None,
        "target_kit_key": kit,
        "anchor_tipo": anchor,
        "posizione": posizione,
        "testo": testo,
        "in_markdown": md,
        "stile": stile,
    }


def _repo(note: list[dict[str, Any]]) -> MagicMock:
    repo = MagicMock()
    repo.list_note_da_stampare.return_value = note
    return repo


class NoteDiStampaFormaTests(SimpleTestCase):
    """La forma delle note, senza builder."""

    def test_testata_nelle_tre_chiavi(self) -> None:
        note = leggi_note_di_stampa("ORDINE_VENDITA", 7, repo=_repo([
            _nota(anchor="DOCUMENTO", posizione="HEADER", testo="h"),
            _nota(anchor="DOCUMENTO", posizione="FOOTER", testo="f"),
        ]))
        self.assertEqual(
            note.documento,
            {
                "intestazione": [{"testo": "h", "html": None, "stile": "NORMALE"}],
                "sezione": [],
                "piede": [{"testo": "f", "html": None, "stile": "NORMALE"}],
            },
        )
        self.assertEqual(note.per_riga, {})

    def test_riga_prima_e_dopo_nell_ordine_di_arrivo(self) -> None:
        note = leggi_note_di_stampa("DDT_VENDITA", 7, repo=_repo([
            _nota(posizione="AFTER", testo="dopo-2"),
            _nota(posizione="BEFORE", testo="prima"),
            _nota(posizione="AFTER", testo="dopo-1"),
        ]))
        gruppi = note.della_riga(10)
        self.assertEqual([n["testo"] for n in gruppi["note_prima"]], ["prima"])
        # L'ordine dentro il gruppo e' quello di arrivo: non si riordina.
        self.assertEqual([n["testo"] for n in gruppi["note_dopo"]], ["dopo-2", "dopo-1"])

    def test_markdown_diventa_html_marcato(self) -> None:
        note = leggi_note_di_stampa("PREVENTIVO", 1, repo=_repo([
            _nota(anchor="DOCUMENTO", posizione="SEZIONE", testo="**forte** <script>x</script>", md=True,
                  stile="AVVISO"),
        ]))
        n = note.documento["sezione"][0]
        self.assertEqual(n["testo"], "")
        self.assertEqual(n["stile"], "AVVISO")
        self.assertIsInstance(n["html"], Markup)
        self.assertIn("<strong>forte</strong>", n["html"])
        self.assertNotIn("script", n["html"])

    def test_testo_semplice_senza_html(self) -> None:
        note = leggi_note_di_stampa("PREVENTIVO", 1, repo=_repo([_nota(testo="<b>a</b>\nb")]))
        n = note.della_riga(10)["note_dopo"][0]
        self.assertIsNone(n["html"])
        self.assertEqual(n["testo"], "<b>a</b>\nb")

    def test_posizione_sconosciuta_ferma_la_stampa(self) -> None:
        for nota in (
            _nota(anchor="DOCUMENTO", posizione="MARGINE"),
            _nota(anchor="RIGA", posizione="HEADER"),
            _nota(anchor="ALTRO", posizione="AFTER"),
            _nota(anchor="KIT", posizione="HEADER", kit="K"),
            _nota(anchor="KIT", posizione="AFTER", kit=None),
        ):
            with self.subTest(nota=nota), self.assertRaises(ServiceError) as cm:
                leggi_note_di_stampa("FATTURA", 3, repo=_repo([nota]))
            self.assertEqual(cm.exception.code, "E_DOCUMENTI_RENDER_FAILED")

    def test_riga_senza_id_ha_elenchi_vuoti(self) -> None:
        note = leggi_note_di_stampa("FATTURA", 3, repo=_repo([_nota()]))
        self.assertEqual(note.della_riga(None), {"note_prima": [], "note_dopo": []})
        self.assertEqual(note.della_riga(99), {"note_prima": [], "note_dopo": []})

    def test_note_del_kit_su_ogni_testa(self) -> None:
        note = leggi_note_di_stampa("FATTURA", 3, repo=_repo([
            _nota(anchor="KIT", posizione="BEFORE", kit="K1", testo="del kit"),
        ]))
        righe = [
            {"id": 10, "kit_key": None},
            {"id": None, "kit_key": "K1"},
            {"id": None, "kit_key": "K1"},
            {"id": None, "kit_key": "K2"},
        ]
        with self.assertNoLogs("apps.vendite.services._note_di_stampa", level="WARNING"):
            nuove = note.sulle_righe(righe, chiave_kit="kit_key")
        self.assertEqual([[n["testo"] for n in r["note_prima"]] for r in nuove],
                         [[], ["del kit"], ["del kit"], []])
        self.assertIsNot(nuove[1]["note_prima"], nuove[2]["note_prima"])
        with self.assertLogs("apps.vendite.services._note_di_stampa", level="WARNING") as log:
            note.sulle_righe(righe[:1], chiave_kit="kit_key")
        self.assertIn("K1", log.output[0])

    def test_chiave_kit_si_legge_stretta(self) -> None:
        note = leggi_note_di_stampa("FATTURA", 3, repo=_repo([]))
        with self.assertRaises(KeyError):
            note.sulle_righe([{"id": None}], chiave_kit="kit_key")

    def test_elenchi_nuovi_per_ogni_riga(self) -> None:
        note = leggi_note_di_stampa("FATTURA", 3, repo=_repo([_nota()]))
        a, b = note.della_riga(10), note.della_riga(10)
        self.assertIsNot(a["note_dopo"], b["note_dopo"])
        a["note_dopo"].append({"testo": "x"})
        self.assertEqual(len(note.della_riga(10)["note_dopo"]), 1)

    def test_nota_su_riga_fuori_contesto_nel_log(self) -> None:
        note = leggi_note_di_stampa("CONTRATTO", 5, repo=_repo([_nota(riga=77)]))
        with self.assertLogs("apps.vendite.services._note_di_stampa", level="WARNING") as log:
            note.sulle_righe([{"id": 10}])
        self.assertIn("CONTRATTO 5", log.output[0])
        self.assertIn("77", log.output[0])
        with self.assertNoLogs("apps.vendite.services._note_di_stampa", level="WARNING"):
            note.sulle_righe([{"id": 10}], avvisa_orfane=False)

    def test_sulle_righe_non_tocca_le_righe_in_ingresso(self) -> None:
        riga = {"id": 10, "descrizione": "d"}
        note = leggi_note_di_stampa("ORDINE_VENDITA", 7, repo=_repo([_nota()]))
        [nuova] = note.sulle_righe([riga])
        self.assertEqual(riga, {"id": 10, "descrizione": "d"})
        self.assertEqual(nuova["descrizione"], "d")
        self.assertEqual([n["testo"] for n in nuova["note_dopo"]], ["t"])
        self.assertEqual(nuova["note_prima"], [])


class NoteDiStampaNeiBuilderTests(SimpleTestCase):
    """L'aggancio alle righe dentro i builder, con la loro chiave di riga."""

    def test_preventivo_aggancia_per_id(self) -> None:
        from apps.vendite.services.preventivo_document_context_builder import (
            PreventivoDocumentContextBuilder,
        )

        repo = MagicMock()
        repo.get_preventivo.return_value = {"id": 1}
        repo.list_righe.return_value = [{"id": 10, "riga_nr": 2}, {"id": 11, "riga_nr": 1}]
        repo.list_riepilogo_iva.return_value = []
        repo.list_indirizzi.return_value = []
        note_repo = _repo([
            _nota(riga=11, posizione="BEFORE", testo="sopra la 11"),
            _nota(anchor="DOCUMENTO", posizione="HEADER", testo="testata"),
        ])
        ctx = PreventivoDocumentContextBuilder(repo=repo, note_repo=note_repo).build_context(
            1, auth_user_id=1,
        )
        note_repo.list_note_da_stampare.assert_called_once_with("PREVENTIVO", 1)
        # L'ordine delle righe resta quello del repository (riga_nr).
        self.assertEqual([r["id"] for r in ctx["righe"]], [10, 11])
        self.assertEqual(ctx["righe"][0]["note_prima"], [])
        self.assertEqual([n["testo"] for n in ctx["righe"][1]["note_prima"]], ["sopra la 11"])
        self.assertEqual([n["testo"] for n in ctx["note_documento"]["intestazione"]], ["testata"])
        self.assertEqual(ctx["_meta"]["context_version"], 3)

    def test_fattura_aggancia_per_fatture_righe_id(self) -> None:
        from apps.vendite.services.fattura_document_context_builder import (
            FatturaDocumentContextBuilder,
        )

        repo = MagicMock()
        repo.list_note_da_stampare.return_value = [
            _nota(riga=500, testo="nota della riga"),
            _nota(anchor="KIT", kit="ORD:1:R:2", testo="nota del kit"),
        ]
        repo.list_fattura_riepilogo_iva.return_value = []
        repo.list_fattura_scadenze.return_value = []
        repo.list_fattura_annotazioni.return_value = []
        repo.list_fattura_origini.return_value = []
        righe_repo = MagicMock()
        periodo = {"competenza_dal": None, "competenza_al": None, "ha_periodo": False}
        righe_repo.list_righe.return_value = [
            # La riga NORMALE: `id` della vista non e' la riga di fattura.
            {"riga_key": "R-1", "id": 1, "fatture_righe_id": 500, "kit_key": None, **periodo},
            # La testa di un kit: nessuna riga di `fatture_righe`.
            {"riga_key": "K-1", "id": 500, "fatture_righe_id": None, "kit_key": "ORD:1:R:2",
             "componenti": [], **periodo},
        ]
        builder = FatturaDocumentContextBuilder(
            repo=repo, righe_repo=righe_repo,
            correzioni_repo=MagicMock(aperta=MagicMock(return_value=None)),
        )
        builder._shape_fattura = MagicMock(return_value={})  # type: ignore[method-assign]
        builder._shape_cliente = MagicMock(return_value={})  # type: ignore[method-assign]
        repo.get_fattura_testata.return_value = {"id": 3}
        ctx = builder.build_context(3, auth_user_id=1)
        repo.list_note_da_stampare.assert_called_once_with("FATTURA", 3)
        self.assertEqual([n["testo"] for n in ctx["righe"][0]["note_dopo"]], ["nota della riga"])
        self.assertEqual([n["testo"] for n in ctx["righe"][1]["note_dopo"]], ["nota del kit"])
        self.assertEqual(ctx["_meta"]["context_version"], 7)

    def test_contratto_anteprima_aggancia_per_override_riga_id(self) -> None:
        from apps.vendite.services.contratto_document_context_builder import (
            ContrattoDocumentContextBuilder,
        )

        repo = MagicMock()
        repo.get_contratto.return_value = {"id": 5, "listino_id": 100}
        repo.list_righe.return_value = [{"id": 40}]
        repo.list_righe_preview.return_value = [
            {"articolo_id": "a", "override_riga_id": None},
            {"articolo_id": "b", "override_riga_id": 40},
        ]
        repo.get_utility.return_value = None
        repo.list_indirizzi.return_value = []
        note_repo = _repo([_nota(riga=40, testo="della 40")])
        ctx = ContrattoDocumentContextBuilder(repo=repo, note_repo=note_repo).build_context(
            5, auth_user_id=1,
        )
        self.assertEqual(ctx["righe"][0]["note_dopo"], [])
        self.assertEqual([n["testo"] for n in ctx["righe"][1]["note_dopo"]], ["della 40"])
        self.assertEqual([n["testo"] for n in ctx["righe_contratto"][0]["note_dopo"]], ["della 40"])
        self.assertEqual(ctx["_meta"]["context_version"], 3)
