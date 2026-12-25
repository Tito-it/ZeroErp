# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: `SoggettiRepository.ruolo_in_perimetro` sul DATABASE VERO: il ruolo
#        cliente si vede dall'emittente del suo conto (anche senza la riga
#        `clienti`: la fase del preventivo) e non da un altro, gli altri ruoli
#        da tutti, quello inesistente da nessuno (D-VS-3).
# Note: Mondo costruito in transazione ANNULLATA. Opt-in `ZEROERP_TEST_DB_E2E=1`
#       (acceso in CI).
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) test_il_cliente_si_vede_solo_dal_suo_emittente
2) test_un_ruolo_non_cliente_si_vede_da_ogni_emittente
3) test_un_ruolo_inesistente_non_si_vede_mai
"""
from __future__ import annotations

import unittest

from django.db import connection

from apps.anagrafiche.db.soggetti_repository import SoggettiRepository
from apps.core.tests.db_e2e import (
    ContestoSu,
    apri_transazione_annullata,
    esegui_fixture,
    richiedi_db_provvisto,
)

_FIXTURE: tuple[str | ContestoSu, ...] = (
    """
    CREATE TEMP TABLE _mondo AS
    SELECT m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m
    """,
    ContestoSu("_mondo"),
    """
    CREATE TEMP TABLE _cliente AS
    SELECT c.* FROM dbops.fn_pgtap_crea_cliente_ba(
        'figli ruolo perimetro', NULL, (SELECT soggetto_ruolo_id FROM _mondo)) c
    """,
)


class FigliRuoloPerimetroDbTests(unittest.TestCase):

    def setUp(self) -> None:
        richiedi_db_provvisto()
        apri_transazione_annullata(self)
        with connection.cursor() as cur:
            esegui_fixture(cur, _FIXTURE)
            cur.execute("SELECT soggetto_ruolo_id FROM _mondo")
            self.emittente = int(cur.fetchone()[0])
            cur.execute("SELECT soggetto_ruolo_id FROM _cliente")
            self.ruolo_cliente = int(cur.fetchone()[0])
        self.vede = SoggettiRepository().ruolo_in_perimetro

    def test_il_cliente_si_vede_solo_dal_suo_emittente(self):
        self.assertTrue(self.vede(self.ruolo_cliente, [self.emittente]))
        self.assertTrue(self.vede(self.ruolo_cliente, None))
        self.assertFalse(self.vede(self.ruolo_cliente, [-1]))
        self.assertFalse(self.vede(self.ruolo_cliente, []))

    def test_un_ruolo_non_cliente_si_vede_da_ogni_emittente(self):
        self.assertTrue(self.vede(self.emittente, [-1]))

    def test_un_ruolo_inesistente_non_si_vede_mai(self):
        self.assertFalse(self.vede(-1, None))
