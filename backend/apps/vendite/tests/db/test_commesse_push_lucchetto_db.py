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
2) CommessePushLucchettoDbTests.test_errore_sql_nel_push_singolo_non_lascia_il_lucchetto — K5-bis:
   la transazione annullata da un errore SQL libera il lucchetto, e l'errore esce com'e'
3) CommessePushLucchettoDbTests.test_push_singolo_tiene_il_lucchetto_fino_alla_fine_della_transazione
4) CommessePushLucchettoDbTests.test_batch_e_push_singolo_si_escludono — sessione e transazione
   si vedono, da due connessioni
"""
from __future__ import annotations

import unittest
from typing import Any
from unittest.mock import MagicMock

from django.db import DatabaseError, connection, transaction

from apps.core.tests.db_e2e import richiedi_db_provvisto
from apps.vendite.services.commesse_push_orchestrator import (
    _LOCK_PARAMETRI,
    CommessaPushOrchestrator,
)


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

    # Scopo: un orchestratore col lucchetto vero e il registro finto, che nel
    #        mezzo del giro esegue `all_apertura`. Nessuna scrittura sul database.
    def _orchestratore(self, all_apertura: Any) -> CommessaPushOrchestrator:
        repo = MagicMock()
        repo.start_push_run.side_effect = all_apertura
        return CommessaPushOrchestrator(repo, [])

    def _richiedi_lucchetto_libero(self) -> None:
        self.assertEqual([], self._tenuti())
        self.addCleanup(self._libera)
        if not CommessaPushOrchestrator._try_acquire_lock():
            self.skipTest("un push delle commesse e' in corso su questo database")
        CommessaPushOrchestrator._release_lock()

    def test_errore_sql_nel_push_singolo_non_lascia_il_lucchetto(self) -> None:
        self._richiedi_lucchetto_libero()

        def _errore_sql(**_kw: Any) -> int:
            self.assertEqual([2], self._tenuti())
            with connection.cursor() as cur:
                cur.execute("SELECT 1/0")
            return 0

        with self.assertRaisesRegex(DatabaseError, "division by zero|divisione per zero"):
            with transaction.atomic():
                self._orchestratore(_errore_sql).run()
        self.assertEqual([], self._tenuti())

    def test_push_singolo_tiene_il_lucchetto_fino_alla_fine_della_transazione(self) -> None:
        self._richiedi_lucchetto_libero()
        with transaction.atomic():
            with transaction.atomic():
                self._orchestratore(lambda **_kw: 1).run()
            self.assertEqual([2], self._tenuti())
        self.assertEqual([], self._tenuti())

    def test_batch_e_push_singolo_si_escludono(self) -> None:
        self._richiedi_lucchetto_libero()
        altra = connection.copy()
        self.addCleanup(altra.close)

        # Scopo: l'altra connessione prova la stessa chiave, nella forma di sessione.
        def _libero_per_altri() -> bool:
            with altra.cursor() as cur:
                cur.execute(
                    "SELECT pg_try_advisory_lock(hashtext(%s), hashtext(%s))",
                    _LOCK_PARAMETRI,
                )
                preso = bool(cur.fetchone()[0])
                if preso:
                    cur.execute(
                        "SELECT pg_advisory_unlock(hashtext(%s), hashtext(%s))",
                        _LOCK_PARAMETRI,
                    )
            return preso

        visto: list[bool] = []
        with transaction.atomic():
            self._orchestratore(lambda **_kw: (visto.append(_libero_per_altri()), 1)[1]).run()
        self.assertEqual([False], visto)
        self.assertTrue(_libero_per_altri())

        # Al contrario: il batch tiene la sessione, il push singolo esce SKIPPED.
        with altra.cursor() as cur:
            cur.execute(
                "SELECT pg_try_advisory_lock(hashtext(%s), hashtext(%s))", _LOCK_PARAMETRI,
            )
            self.assertTrue(cur.fetchone()[0])
        with transaction.atomic():
            report = self._orchestratore(lambda **_kw: 1).run()
        self.assertEqual("SKIPPED", report.stato)
