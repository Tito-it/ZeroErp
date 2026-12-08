# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le letture dello SMISTAMENTO del preventivo sul DATABASE PROVVISTO:
#        le query del repository contro le colonne vere delle viste
#        `vw_preventivi_smistamento_righe` e
#        `vw_preventivi_righe_smistabili_ordine`. I test del service le
#        mockano, quindi un nome di colonna sbagliato e' un 400/500 che
#        nessuno vede fino allo smoke.
# Note: ⭐ Nasce il 2026-12-09: il giro 1 di
#       brief-db-righe-documento-posizione-descrizione-note (§7 riga 8-ter)
#       ha rinominato `riga_ordine` / `ordine` in `riga_nr`, e
#       `list_righe_smistamento` leggeva ancora `s.riga_ordine` (lo ha
#       trovato `smoke-test-preventivi.sh`, passo 11). Il preventivo nasce in
#       bozza con due righe da `dbops.fn_pgtap_crea_preventivo_con_righe`.
#       Transazione SEMPRE annullata.
# ------------------------------------------------------------
"""
Indice test eseguiti:
1) PreventivoSmistamentoDbTests.test_righe_smistamento_in_ordine_di_riga_nr
2) PreventivoSmistamentoDbTests.test_righe_smistabili_ordine_leggono_riga_nr
"""
from __future__ import annotations

import unittest

from django.db import connection

from apps.core.tests.db_e2e import apri_transazione_annullata, richiedi_db_provvisto
from apps.vendite.db.preventivi_repository import PreventiviRepository


class PreventivoSmistamentoDbTests(unittest.TestCase):

    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto(
            "dbops.fn_pgtap_crea_preventivo_con_righe(text,character varying,bigint,numeric,uuid)"
        )

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        with connection.cursor() as cur:
            cur.execute(
                "SELECT preventivo_id, preventivo_riga_id"
                "  FROM dbops.fn_pgtap_crea_preventivo_con_righe('BE smistamento', 'DRAFT')",
            )
            self.preventivo_id, prima = cur.fetchone()
            cur.execute(
                "SELECT preventivo_riga_id FROM dbops.fn_pgtap_crea_preventivo_con_righe("
                "'BE smistamento', 'DRAFT', p_preventivo_id => %s)",
                [self.preventivo_id],
            )
            seconda = cur.fetchone()[0]
        self.righe = [int(prima), int(seconda)]
        self.repo = PreventiviRepository()

    def test_righe_smistamento_in_ordine_di_riga_nr(self) -> None:
        righe = self.repo.list_righe_smistamento(self.preventivo_id)
        self.assertEqual([r["riga_id"] for r in righe], self.righe)
        self.assertEqual([r["riga_nr"] for r in righe], [1, 2])
        self.assertNotIn("riga_ordine", righe[0])

    def test_righe_smistabili_ordine_leggono_riga_nr(self) -> None:
        # Quali righe siano smistabili lo dice la vista (natura, residuo): qui
        # conta che la query giri sulle colonne vere e ne esca `riga_nr`.
        righe = self.repo.list_righe_smistabili_ordine(self.preventivo_id)
        for r in righe:
            self.assertIn("riga_nr", r)
            self.assertNotIn("ordine", r)
