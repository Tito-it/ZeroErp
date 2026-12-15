# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Lo spostamento di una riga (§7 riga 2 e §14.4 di
#        brief-db-righe-documento-posizione-descrizione-note, D-SP-1 (a)) sul
#        DATABASE PROVVISTO, dal service del documento al verbo
#        `vendite.fn_documento_riga_scambia`: il binding che un mock non vede
#        (la sorgente di ogni repository, `_righe_sorgente`, e la direzione),
#        la posizione finale restituita, e i rifiuti tradotti col codice che
#        arriva al client.
#          · preventivo in bozza: la riga si scambia con la vicina, su e giu';
#          · la riga di un altro documento: 404 del controllo di riga, il verbo
#            non parte;
#          · al bordo: E_RIGA_SPOSTAMENTO_AL_BORDO;
#          · ordine con un onere in mezzo: l'articolo salta l'onere (la vicina
#            e' della sua sezione), l'onere resta dov'e';
#          · preventivo con un onere in mezzo: il pannello di smistamento segue
#            l'ordine del documento, gli oneri in fondo (D-SP-2 (a));
#          · ordine confermato: E_RIGA_DOC_NON_BOZZA;
#          · DDT e reso in bozza: la sorgente giusta (il verbo la riconosce).
#        La vicina, i buchi e le righe spente li prova il pgTAP
#        `vendite/test-righe-scambio-vicina-v1` (e `-buchi-v1`).
# Note: Il mondo si COSTRUISCE coi builder pgTAP (regola zero), col contesto di
#       un SUPER_ADMIN costruito. Transazione SEMPRE annullata. Opt-in
#       `ZEROERP_TEST_DB_E2E=1`.
# ------------------------------------------------------------
"""
Indice test eseguiti:
1) RigaPosizioneDbTests.test_preventivo_la_riga_si_scambia
2) RigaPosizioneDbTests.test_preventivo_riga_di_un_altro_documento_404
3) RigaPosizioneDbTests.test_preventivo_al_bordo
4) RigaPosizioneDbTests.test_ordine_l_articolo_salta_l_onere
5) RigaPosizioneDbTests.test_preventivo_lo_smistamento_segue_l_ordine_del_documento
6) RigaPosizioneDbTests.test_ordine_confermato_non_in_bozza
7) RigaPosizioneDbTests.test_ddt_e_reso_in_bozza_la_sorgente_giusta
"""
from __future__ import annotations

import json
import unittest
from collections.abc import Callable
from typing import Any

from django.db import connection, transaction

from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import apri_super_admin_costruito, richiedi_db_provvisto
from apps.vendite.db.preventivi_repository import PreventiviRepository
from apps.vendite.services import ddt_service, ordini_service, preventivi_service, resi_service
from apps.vendite.tests.db._articolo_onere import crea_articolo_onere

_SONDA = "vendite.fn_documento_riga_scambia(character varying,bigint,text)"
_SU = {"direzione": "SU"}
_GIU = {"direzione": "GIU"}


class RigaPosizioneDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto(_SONDA)

    # ── Fixture ────────────────────────────────────────────────────────

    # Un preventivo in bozza con tre righe (la prima dal builder, due aggiunte).
    def _preventivo(self, cur: Any, etichetta: str) -> tuple[int, list[int]]:
        cur.execute(
            "SELECT preventivo_id FROM dbops.fn_pgtap_crea_preventivo_con_righe(%s, 'DRAFT')",
            [etichetta],
        )
        preventivo_id = int(cur.fetchone()[0])
        for _ in range(2):
            cur.execute(
                "SELECT 1 FROM dbops.fn_pgtap_crea_preventivo_con_righe(%s, 'DRAFT', "
                "p_preventivo_id => %s)",
                [etichetta, preventivo_id],
            )
        return preventivo_id, self._righe(cur, "preventivi_righe", "preventivo_id", preventivo_id)

    def _ordine(
        self, cur: Any, etichetta: str, stato: str, righe: list[dict[str, Any]] | None = None,
    ) -> tuple[int, list[int]]:
        righe = righe or [{"quantita": q, "prezzo": 10} for q in (1, 2, 3)]
        cur.execute(
            "SELECT ordine_id FROM dbops.fn_pgtap_crea_ordine_con_righe(%s, %s, "
            "p_righe => %s::jsonb) LIMIT 1",
            [etichetta, stato, json.dumps(righe)],
        )
        ordine_id = int(cur.fetchone()[0])
        return ordine_id, self._righe(cur, "ordini_righe", "ordine_id", ordine_id)

    # Una merce e un articolo-onere (la sezione 2 del documento), costruiti:
    # la sezione la dice l'articolo (`script.fn_riga_sezione_documento`).
    def _merce_e_onere(self, cur: Any, etichetta: str) -> tuple[str, str]:
        cur.execute("SELECT dbops.fn_pgtap_crea_articolo(%s, false)", [f"BE-RPS-M-{etichetta}"])
        return str(cur.fetchone()[0]), crea_articolo_onere(cur, etichetta=f"RPS-{etichetta}")

    # Le righe del documento nell'ordine della posizione.
    def _righe(self, cur: Any, tabella: str, fk: str, documento_id: int) -> list[int]:
        cur.execute(
            f"SELECT id FROM vendite.{tabella} WHERE {fk} = %s ORDER BY riga_nr",
            [documento_id],
        )
        return [int(r[0]) for r in cur.fetchall()]

    def _codice(self, gesto: Callable[[], Any]) -> str:
        with self.assertRaises(ServiceError) as cm, transaction.atomic():
            gesto()
        return cm.exception.code

    def _in_transazione_annullata(self, corpo: Callable[[Any], None]) -> None:
        with transaction.atomic():
            try:
                with connection.cursor() as cur:
                    corpo(cur)
            finally:
                transaction.set_rollback(True)

    # ── Test ───────────────────────────────────────────────────────────

    def test_preventivo_la_riga_si_scambia(self) -> None:
        def corpo(cur: Any) -> None:
            preventivo_id, (r1, r2, r3) = self._preventivo(cur, "BE riga scambio")
            apri_super_admin_costruito(cur, etichetta="BE riga scambio")
            esito = preventivi_service.sposta_riga(preventivo_id, r3, _SU)
            self.assertEqual(esito, {"riga_id": r3, "posizione": 2})
            self.assertEqual(
                self._righe(cur, "preventivi_righe", "preventivo_id", preventivo_id), [r1, r3, r2],
            )
            esito = preventivi_service.sposta_riga(preventivo_id, r1, _GIU)
            self.assertEqual(esito["posizione"], 2)
            self.assertEqual(
                self._righe(cur, "preventivi_righe", "preventivo_id", preventivo_id), [r3, r1, r2],
            )
        self._in_transazione_annullata(corpo)

    def test_preventivo_riga_di_un_altro_documento_404(self) -> None:
        def corpo(cur: Any) -> None:
            preventivo_id, _ = self._preventivo(cur, "BE riga scambio A")
            _, (_prima, altra, *_resto) = self._preventivo(cur, "BE riga scambio B")
            apri_super_admin_costruito(cur, etichetta="BE riga scambio altro")
            self.assertEqual(
                self._codice(lambda: preventivi_service.sposta_riga(preventivo_id, altra, _SU)),
                "E_PREVENTIVO_RIGA_NON_TROVATA",
            )
        self._in_transazione_annullata(corpo)

    def test_preventivo_al_bordo(self) -> None:
        def corpo(cur: Any) -> None:
            preventivo_id, (r1, _r2, r3) = self._preventivo(cur, "BE riga scambio bordo")
            apri_super_admin_costruito(cur, etichetta="BE riga scambio bordo")
            for riga, verso in ((r1, _SU), (r3, _GIU)):
                with self.subTest(verso=verso["direzione"]):
                    self.assertEqual(
                        self._codice(lambda riga=riga, verso=verso: preventivi_service.sposta_riga(
                            preventivo_id, riga, verso)),
                        "E_RIGA_SPOSTAMENTO_AL_BORDO",
                    )
        self._in_transazione_annullata(corpo)

    # Articolo, onere, articolo: «su» sul secondo articolo salta l'onere e lo
    # scambia col primo; l'onere, unico della sua sezione, non sale e non scende.
    def test_ordine_l_articolo_salta_l_onere(self) -> None:
        def corpo(cur: Any) -> None:
            merce, onere = self._merce_e_onere(cur, "ORD")
            ordine_id, (a1, o2, a3) = self._ordine(
                cur, "BE riga scambio onere", "DRAFT",
                [{"articolo_id": art, "quantita": q, "prezzo": 10}
                 for art, q in ((merce, 1), (onere, 2), (merce, 3))],
            )
            apri_super_admin_costruito(cur, etichetta="BE riga scambio onere")
            esito = ordini_service.sposta_riga(ordine_id, a3, _SU)
            self.assertEqual(esito, {"riga_id": a3, "posizione": 1})
            self.assertEqual(self._righe(cur, "ordini_righe", "ordine_id", ordine_id), [a3, o2, a1])
            for verso in (_SU, _GIU):
                with self.subTest(verso=verso["direzione"]):
                    self.assertEqual(
                        self._codice(lambda verso=verso: ordini_service.sposta_riga(
                            ordine_id, o2, verso)),
                        "E_RIGA_SPOSTAMENTO_AL_BORDO",
                    )
        self._in_transazione_annullata(corpo)

    # Articolo, onere, articolo: il pannello di smistamento elenca le righe come
    # il documento, con l'onere in fondo e il suo numero di riga invariato.
    def test_preventivo_lo_smistamento_segue_l_ordine_del_documento(self) -> None:
        def corpo(cur: Any) -> None:
            merce, onere = self._merce_e_onere(cur, "SMI")
            preventivo_id: int | None = None
            for articolo in (merce, onere, merce):
                cur.execute(
                    "SELECT preventivo_id FROM dbops.fn_pgtap_crea_preventivo_con_righe("
                    "'BE smistamento onere', 'DRAFT', p_preventivo_id => %s, "
                    "p_articolo_id => %s)",
                    [preventivo_id, articolo],
                )
                preventivo_id = int(cur.fetchone()[0])
            assert preventivo_id is not None
            a1, o2, a3 = self._righe(cur, "preventivi_righe", "preventivo_id", preventivo_id)
            apri_super_admin_costruito(cur, etichetta="BE smistamento onere")
            repo = PreventiviRepository()
            pannello = repo.list_righe_smistamento(preventivo_id)
            self.assertEqual(
                [(r["riga_id"], r["riga_nr"]) for r in pannello], [(a1, 1), (a3, 3), (o2, 2)],
            )
            self.assertEqual(
                [r["riga_id"] for r in pannello],
                [r["id"] for r in repo.list_righe(preventivo_id)],
            )
        self._in_transazione_annullata(corpo)

    def test_ordine_confermato_non_in_bozza(self) -> None:
        def corpo(cur: Any) -> None:
            ordine_id, (r1, *_resto) = self._ordine(cur, "BE riga scambio conf", "CONFERMATO")
            apri_super_admin_costruito(cur, etichetta="BE riga scambio conf")
            self.assertEqual(
                self._codice(lambda: ordini_service.sposta_riga(ordine_id, r1, _GIU)),
                "E_RIGA_DOC_NON_BOZZA",
            )
        self._in_transazione_annullata(corpo)

    # Una riga sola, unica della sua sezione: il bordo in tutti e due i versi
    # prova che il verbo riconosce la sorgente del repository e legge il
    # documento giusto (una sorgente sbagliata e' E_VALIDAZIONE, una riga
    # cercata nella tabella sbagliata e' NON_TROVATA).
    def test_ddt_e_reso_in_bozza_la_sorgente_giusta(self) -> None:
        def corpo(cur: Any) -> None:
            cur.execute(
                "SELECT ddt_id, ddt_riga_id FROM dbops.fn_pgtap_crea_ddt_senza_ordine("
                "'BE riga scambio ddt', 'DRAFT')",
            )
            ddt_id, ddt_riga = (int(v) for v in cur.fetchone())
            cur.execute(
                "SELECT ddt_id FROM dbops.fn_pgtap_crea_ddt_senza_ordine('BE riga scambio reso')",
            )
            ddt_consegnato = int(cur.fetchone()[0])
            cur.execute(
                "SELECT reso_id, resi_riga_id FROM dbops.fn_pgtap_crea_reso("
                "'BE riga scambio reso', %s, 1, p_stato_codice_interno => 'DRAFT')",
                [ddt_consegnato],
            )
            reso_id, reso_riga = (int(v) for v in cur.fetchone())
            apri_super_admin_costruito(cur, etichetta="BE riga scambio ddt reso")
            for verso in (_SU, _GIU):
                for gesto in (
                    lambda verso=verso: ddt_service.sposta_riga(ddt_id, ddt_riga, verso),
                    lambda verso=verso: resi_service.sposta_riga(reso_id, reso_riga, verso),
                ):
                    self.assertEqual(self._codice(gesto), "E_RIGA_SPOSTAMENTO_AL_BORDO")
        self._in_transazione_annullata(corpo)
