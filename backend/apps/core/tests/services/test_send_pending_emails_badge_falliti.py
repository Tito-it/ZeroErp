# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test di `send_pending_emails` sui badge falliti (D9 di
#        brief-db-presidio-job-run-a-chi-tocca): un'azienda il cui giro non
#        parte non lascia righe in `config.email_log`, quindi la corsa chiude
#        rossa con E_JOB_ELEMENTI_NON_COMPLETATI dopo aver servito le altre.
#        Senza DB: giornale, roster e giro sono sostituiti.
# ------------------------------------------------------------
"""
Indice test eseguiti:
1) BadgeFallitiTests.test_badge_fallito_chiude_rossa_dopo_le_altre
2) BadgeFallitiTests.test_tutti_i_badge_buoni_chiude_verde
3) CodaIsolataTests.test_una_mail_che_solleva_non_ferma_le_altre
4) CodaIsolataTests.test_l_esito_che_non_si_scrive_non_ferma_le_altre
"""
from __future__ import annotations

from contextlib import contextmanager
from io import StringIO
from unittest import TestCase
from unittest.mock import MagicMock, patch

from django.core.management import call_command

from apps.core.management.commands.send_pending_emails import Command
from apps.core.services.job_run import E_JOB_ELEMENTI_NON_COMPLETATI
from apps.core.services.service_errors import ServiceError
from apps.core.tests.job_run_fakes import fake_registered_job

_CMD = "apps.core.management.commands.send_pending_emails"
_BB = "apps.core.services.giro_per_azienda"


def _badge(codice: str, auth_user_id: int) -> dict:
    return {
        "auth_user_id": auth_user_id, "username": f"tecnico.{codice.lower()}",
        "identita_id": auth_user_id, "emittente_fiscale_id": auth_user_id,
        "emittente_codice": codice,
    }


class BadgeFallitiTests(TestCase):

    def _lancia(self, *, falliscono: set[str]):
        cm, self.handle, _catturato = fake_registered_job()
        processi = MagicMock()
        processi.roster_processo.return_value = [_badge("ACME", 7), _badge("BETA", 8)]
        processi.emittenti_non_serviti.return_value = []
        self.serviti: list[str] = []

        @contextmanager
        def _identita(auth_user_id, **kwargs):
            if kwargs["username"] in {f"tecnico.{c.lower()}" for c in falliscono}:
                raise RuntimeError("identita' spenta")
            self.serviti.append(kwargs["username"])
            yield

        giro = {"processate": 1, "inviate": 1, "fallite": 0}
        with patch(f"{_CMD}.registered_job", cm), \
                patch(f"{_BB}.ProcessiRepository", autospec=True, return_value=processi), \
                patch(f"{_BB}.operator_identity_context", _identita), \
                patch(f"{_CMD}.Command._esegui_giro", return_value=giro):
            call_command("send_pending_emails", stdout=StringIO(), stderr=StringIO())

    # 1. ⭐ Il giro di ACME non parte: BETA e' servita lo stesso, il meta col
    #    dettaglio arriva al giornale, e la corsa chiude rossa col codice D9.
    def test_badge_fallito_chiude_rossa_dopo_le_altre(self):
        with self.assertRaises(ServiceError) as ctx:
            self._lancia(falliscono={"ACME"})
        self.assertEqual(ctx.exception.code, E_JOB_ELEMENTI_NON_COMPLETATI)
        self.assertIn("ACME", ctx.exception.detail or "")
        self.assertEqual(self.serviti, ["tecnico.beta"])
        meta = self.handle.set_meta.call_args.args[0]
        self.assertEqual([b["emittente_codice"] for b in meta["badge_falliti"]], ["ACME"])

    # 2. Tutti i badge funzionano: la corsa resta verde, come prima.
    def test_tutti_i_badge_buoni_chiude_verde(self):
        self._lancia(falliscono=set())
        self.assertEqual(self.serviti, ["tecnico.acme", "tecnico.beta"])
        self.assertEqual(self.handle.set_meta.call_args.args[0]["badge_falliti"], [])


class CodaIsolataTests(TestCase):

    def _giro(self, *, esito_non_scrivibile: bool = False):
        righe = [
            {"id": i, "ambito": "SISTEMA", "email_account_id": 1, "destinatario": "a@b.test",
             "stato": "PENDING", "tentativi": 0, "max_tentativi": 3}
            for i in (1, 2)
        ]
        with patch(f"{_CMD}.connection"), \
                patch(f"{_CMD}.rows_to_list", return_value=righe), \
                patch(f"{_CMD}._account_del_rilancio", return_value={"id": 1}), \
                patch(f"{_CMD}.EmailRepository", autospec=True) as repo, \
                patch(f"{_CMD}.EmailDispatchService", autospec=True) as dispatch:
            dispatch.return_value.spedisci_riga_registro.side_effect = [
                RuntimeError("imprevisto"), True,
            ]
            if esito_non_scrivibile:
                repo.return_value.update_log_stato.side_effect = RuntimeError("db")
            esito = Command(stdout=StringIO(), stderr=StringIO())._esegui_giro(
                {"dry_run": False, "limit": 10}
            )
        return esito, repo.return_value

    # 3. La prima solleva: chiude FAILED col motivo, e la seconda parte.
    def test_una_mail_che_solleva_non_ferma_le_altre(self):
        esito, repo = self._giro()
        self.assertEqual(esito, {"processate": 2, "inviate": 1, "fallite": 1})
        args, kwargs = repo.update_log_stato.call_args
        self.assertEqual(args, (1, "FAILED"))
        self.assertIn("imprevisto", kwargs["errore"])

    # 4. Nemmeno l'esito si scrive: il giro va avanti lo stesso.
    def test_l_esito_che_non_si_scrive_non_ferma_le_altre(self):
        esito, _repo = self._giro(esito_non_scrivibile=True)
        self.assertEqual(esito, {"processate": 2, "inviate": 1, "fallite": 1})
