# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il lucchetto del push delle commesse sul DATABASE VERO: presa e
#        rilascio usano la stessa chiave, nella forma a due argomenti di
#        linee-guida-sql §5b. I test unitari dell'orchestratore lo mockano.
# Note: ⚠️ Un lucchetto di sessione non si annulla col ROLLBACK: se il rilascio
#       sbagliasse chiave resterebbe preso, percio' la pulizia lo toglie.
#       Opt-in `ZEROERP_TEST_DB_E2E=1`.
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) CommessePushLucchettoDbTests.test_presa_e_rilascio_sulla_stessa_chiave — la presa tiene un
   lucchetto a due argomenti, il rilascio lo toglie
"""
from __future__ import annotations

import unittest

from django.db import connection

from apps.core.tests.db_e2e import richiedi_db_provvisto
from apps.vendite.services.commesse_push_orchestrator import CommessaPushOrchestrator


class CommessePushLucchettoDbTests(unittest.TestCase):

    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto()

    # Scopo: i lucchetti consultivi di questa connessione. `objsubid` = 2 e' la
    #        forma a due argomenti, 1 quella a un argomento solo.
    def _tenuti(self) -> list[int]:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT objsubid FROM pg_locks"
                " WHERE locktype = 'advisory' AND granted AND pid = pg_backend_pid()",
            )
            return [int(r[0]) for r in cur.fetchall()]

    def _libera(self) -> None:
        with connection.cursor() as cur:
            cur.execute("SELECT pg_advisory_unlock_all()")

    def test_presa_e_rilascio_sulla_stessa_chiave(self) -> None:
        self.assertEqual([], self._tenuti())
        self.addCleanup(self._libera)
        if not CommessaPushOrchestrator._try_acquire_lock():
            self.skipTest("un push delle commesse e' in corso su questo database")
        self.assertEqual([2], self._tenuti())
        CommessaPushOrchestrator._release_lock()
        self.assertEqual([], self._tenuti())
