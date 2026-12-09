# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Lo spostamento di una riga (§7 riga 2 di
#        brief-db-righe-documento-posizione-descrizione-note) sul DATABASE
#        PROVVISTO, dal service del documento al verbo
#        `vendite.fn_documento_riga_sposta`: il binding che un mock non vede
#        (la sorgente di ogni repository, `_righe_sorgente`), la posizione
#        finale restituita, e i rifiuti tradotti col codice che arriva al client.
#          · preventivo e ordine in bozza: la riga si sposta, le altre scalano;
#          · la riga di un altro documento: 404 del controllo di riga, il verbo
#            non parte;
#          · oltre l'ultima riga: E_RIGA_POSIZIONE_FUORI_DOCUMENTO;
#          · ordine confermato: E_RIGA_DOC_NON_BOZZA;
#          · DDT e reso in bozza: la sorgente giusta (il verbo la riconosce).
#        La scalata nel dettaglio, la porta e il guard li prova il pgTAP
#        `vendite/test-righe-posizione-v1`.
# Note: Il mondo si COSTRUISCE coi builder pgTAP (regola zero), col contesto di
#       un SUPER_ADMIN costruito. Transazione SEMPRE annullata. Opt-in
#       `ZEROERP_TEST_DB_E2E=1`.
# ------------------------------------------------------------
"""
Indice test eseguiti:
1) RigaPosizioneDbTests.test_preventivo_la_riga_si_sposta
2) RigaPosizioneDbTests.test_preventivo_riga_di_un_altro_documento_404
3) RigaPosizioneDbTests.test_preventivo_oltre_l_ultima_riga
4) RigaPosizioneDbTests.test_ordine_in_bozza_la_riga_si_sposta
5) RigaPosizioneDbTests.test_ordine_confermato_non_in_bozza
6) RigaPosizioneDbTests.test_ddt_e_reso_in_bozza_la_sorgente_giusta
"""
from __future__ import annotations

import json
import unittest
from collections.abc import Callable
from typing import Any

from django.db import connection, transaction

from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import apri_super_admin_costruito, richiedi_db_provvisto
from apps.vendite.services import ddt_service, ordini_service, preventivi_service, resi_service

_SONDA = "vendite.fn_documento_riga_sposta(character varying,bigint,integer)"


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

    def _ordine(self, cur: Any, etichetta: str, stato: str) -> tuple[int, list[int]]:
        righe = [{"quantita": q, "prezzo": 10} for q in (1, 2, 3)]
        cur.execute(
            "SELECT ordine_id FROM dbops.fn_pgtap_crea_ordine_con_righe(%s, %s, "
            "p_righe => %s::jsonb) LIMIT 1",
            [etichetta, stato, json.dumps(righe)],
        )
        ordine_id = int(cur.fetchone()[0])
        return ordine_id, self._righe(cur, "ordini_righe", "ordine_id", ordine_id)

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

    def test_preventivo_la_riga_si_sposta(self) -> None:
        def corpo(cur: Any) -> None:
            preventivo_id, (r1, r2, r3) = self._preventivo(cur, "BE riga posizione")
            apri_super_admin_costruito(cur, etichetta="BE riga posizione")
            esito = preventivi_service.sposta_riga(preventivo_id, r3, {"posizione": 1})
            self.assertEqual(esito, {"riga_id": r3, "posizione": 1})
            self.assertEqual(
                self._righe(cur, "preventivi_righe", "preventivo_id", preventivo_id), [r3, r1, r2],
            )
            esito = preventivi_service.sposta_riga(preventivo_id, r3, {"posizione": 3})
            self.assertEqual(esito["posizione"], 3)
            self.assertEqual(
                self._righe(cur, "preventivi_righe", "preventivo_id", preventivo_id), [r1, r2, r3],
            )
        self._in_transazione_annullata(corpo)

    def test_preventivo_riga_di_un_altro_documento_404(self) -> None:
        def corpo(cur: Any) -> None:
            preventivo_id, _ = self._preventivo(cur, "BE riga posizione A")
            _, (altra, *_resto) = self._preventivo(cur, "BE riga posizione B")
            apri_super_admin_costruito(cur, etichetta="BE riga posizione altro")
            self.assertEqual(
                self._codice(lambda: preventivi_service.sposta_riga(
                    preventivo_id, altra, {"posizione": 1})),
                "E_PREV_RIGA_NOT_FOUND",
            )
        self._in_transazione_annullata(corpo)

    def test_preventivo_oltre_l_ultima_riga(self) -> None:
        def corpo(cur: Any) -> None:
            preventivo_id, (r1, *_resto) = self._preventivo(cur, "BE riga posizione fuori")
            apri_super_admin_costruito(cur, etichetta="BE riga posizione fuori")
            self.assertEqual(
                self._codice(lambda: preventivi_service.sposta_riga(
                    preventivo_id, r1, {"posizione": 4})),
                "E_RIGA_POSIZIONE_FUORI_DOCUMENTO",
            )
        self._in_transazione_annullata(corpo)

    def test_ordine_in_bozza_la_riga_si_sposta(self) -> None:
        def corpo(cur: Any) -> None:
            ordine_id, (r1, r2, r3) = self._ordine(cur, "BE riga posizione ordine", "DRAFT")
            apri_super_admin_costruito(cur, etichetta="BE riga posizione ordine")
            esito = ordini_service.sposta_riga(ordine_id, r1, {"posizione": 2})
            self.assertEqual(esito, {"riga_id": r1, "posizione": 2})
            self.assertEqual(self._righe(cur, "ordini_righe", "ordine_id", ordine_id), [r2, r1, r3])
        self._in_transazione_annullata(corpo)

    def test_ordine_confermato_non_in_bozza(self) -> None:
        def corpo(cur: Any) -> None:
            ordine_id, (r1, *_resto) = self._ordine(cur, "BE riga posizione conf", "CONFERMATO")
            apri_super_admin_costruito(cur, etichetta="BE riga posizione conf")
            self.assertEqual(
                self._codice(lambda: ordini_service.sposta_riga(ordine_id, r1, {"posizione": 2})),
                "E_RIGA_DOC_NON_BOZZA",
            )
        self._in_transazione_annullata(corpo)

    # Una riga sola: spostarla a 1 prova che il verbo riconosce la sorgente del
    # repository, spostarla a 2 che legge il documento giusto.
    def test_ddt_e_reso_in_bozza_la_sorgente_giusta(self) -> None:
        def corpo(cur: Any) -> None:
            cur.execute(
                "SELECT ddt_id, ddt_riga_id FROM dbops.fn_pgtap_crea_ddt_senza_ordine("
                "'BE riga posizione ddt', 'DRAFT')",
            )
            ddt_id, ddt_riga = (int(v) for v in cur.fetchone())
            cur.execute(
                "SELECT ddt_id FROM dbops.fn_pgtap_crea_ddt_senza_ordine('BE riga posizione reso')",
            )
            ddt_consegnato = int(cur.fetchone()[0])
            cur.execute(
                "SELECT reso_id, resi_riga_id FROM dbops.fn_pgtap_crea_reso("
                "'BE riga posizione reso', %s, 1, p_stato_codice_interno => 'DRAFT')",
                [ddt_consegnato],
            )
            reso_id, reso_riga = (int(v) for v in cur.fetchone())
            apri_super_admin_costruito(cur, etichetta="BE riga posizione ddt reso")

            self.assertEqual(
                ddt_service.sposta_riga(ddt_id, ddt_riga, {"posizione": 1}),
                {"riga_id": ddt_riga, "posizione": 1},
            )
            self.assertEqual(
                resi_service.sposta_riga(reso_id, reso_riga, {"posizione": 1}),
                {"riga_id": reso_riga, "posizione": 1},
            )
            for gesto in (
                lambda: ddt_service.sposta_riga(ddt_id, ddt_riga, {"posizione": 2}),
                lambda: resi_service.sposta_riga(reso_id, reso_riga, {"posizione": 2}),
            ):
                self.assertEqual(self._codice(gesto), "E_RIGA_POSIZIONE_FUORI_DOCUMENTO")
        self._in_transazione_annullata(corpo)
