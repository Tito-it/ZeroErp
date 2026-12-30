# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il command `invia_conferme_negozio`, senza DB: chi si registra sul
#        giornale, quando la corsa chiude rossa, e le mail che non sono errori.
#        Il lavoro vero lo prova `tests/db/test_negozio_invio_db.py`.
# ------------------------------------------------------------

"""Indice test:

1. test_si_registra_e_scrive_il_riepilogo — processo, lock, meta; verde
2. test_un_altro_giro_in_corso — non lavora niente
3. test_rossa_per_l_azienda_non_lavorata — fallita o senza utente tecnico, a meta scritto
4. test_una_mail_fallita_non_fa_rossa_la_corsa
5. test_una_riga_sparita_nel_frattempo_non_e_un_errore — e non consuma un tentativo
"""

from __future__ import annotations

from decimal import Decimal
from io import StringIO
from typing import Any
from unittest.mock import Mock, create_autospec, patch

from django.core.management import call_command
from django.test import SimpleTestCase

from apps.core.services.service_errors import ServiceError
from apps.core.tests.job_run_fakes import fake_registered_job
from apps.portale.db.negozio_repository import NegozioInvioRepository
from apps.portale.services.negozio_invio_service import CHIAVI_ESITO, NegozioInvioService

_CMD = "apps.portale.management.commands.invia_conferme_negozio"


def _esito(**extra: Any) -> dict[str, Any]:
    return {
        **dict.fromkeys(CHIAVI_ESITO, 0), "aziende_servite": 1, "aziende_fallite": [],
        "aziende_non_servite": [], "per_azienda": [], **extra,
    }


class InviaConfermeNegozioTests(SimpleTestCase):
    def _lancia(self, esito: dict[str, Any], *, acquired: bool = True):
        cm, job, catturato = fake_registered_job(acquired=acquired)
        err = StringIO()
        with patch(f"{_CMD}.registered_job", cm), \
                patch(f"{_CMD}.invia_conferme_per_roster", return_value=esito) as giro:
            try:
                call_command("invia_conferme_negozio", stdout=StringIO(), stderr=err)
                errore = None
            except ServiceError as exc:
                errore = exc.code
        return job, catturato, giro, errore, err.getvalue()

    def test_si_registra_e_scrive_il_riepilogo(self) -> None:
        esito = _esito(lette=2, partite=2)
        job, catturato, _giro, errore, _err = self._lancia(esito)
        self.assertIsNone(errore)
        self.assertEqual(catturato["kwargs"]["processo_codice"], "invia_conferme_negozio")
        self.assertEqual(catturato["kwargs"]["lock_key"], "invia_conferme_negozio")
        job.set_meta.assert_called_once_with(esito)
        job.set_rows_affected.assert_called_once_with(2)

    def test_un_altro_giro_in_corso(self) -> None:
        _job, _catturato, giro, errore, _err = self._lancia(_esito(), acquired=False)
        giro.assert_not_called()
        self.assertIsNone(errore)

    def test_rossa_per_l_azienda_non_lavorata(self) -> None:
        for extra in (
            {"aziende_fallite": [{"emittente_codice": "ACME", "errore": "x"}]},
            {"aziende_non_servite": ["ACME"]},
        ):
            with self.subTest(extra=extra):
                job, _c, _g, errore, err = self._lancia(_esito(**extra))
                self.assertEqual(errore, "E_JOB_ELEMENTI_NON_COMPLETATI")
                self.assertIn("ACME", err)
                job.set_meta.assert_called_once()

    def test_una_mail_fallita_non_fa_rossa_la_corsa(self) -> None:
        self.assertIsNone(self._lancia(_esito(lette=1, fallite=1))[3])

    def test_una_riga_sparita_nel_frattempo_non_e_un_errore(self) -> None:
        repo = create_autospec(NegozioInvioRepository, instance=True)
        repo.list_lavoro.return_value = [{"tipo": "AVVISO", "id": 1, "email_id": None, "destinatario": "a@example.invalid"}]
        servizio = NegozioInvioService(utente_tecnico=Mock(), emittente_soggetto_ruolo_id=1, repo=repo)
        sparita = ServiceError(code="E_SHOP_INVIO_NON_TROVATO", message="La mail da mandare non c'è.")
        with patch.object(NegozioInvioService, "_prepara", autospec=True, side_effect=sparita):
            conto = servizio.lavora()
        self.assertEqual((conto["lette"], conto["superate"]), (1, 1))
        repo.segna_fallito.assert_not_called()

    # La quantita' nell'avviso: senza gli zeri della colonna, e senza mangiare
    # quelli del numero.
    def test_la_quantita_dell_avviso(self) -> None:
        bozze = Mock()
        bozze.prepare_draft.return_value = {"id": 1}
        servizio = NegozioInvioService(utente_tecnico=Mock(), emittente_soggetto_ruolo_id=1, bozze=bozze)
        voce = {
            "esito": "RIFIUTO", "motivo": "x", "uom_codice": "PZ", "articolo_codice": "A",
            "articolo_descrizione": "a", "destinatario": "a@example.invalid",
            "emittente_fiscale_id": 1, "soggetto_ruolo_id": 1,
        }
        modulo = "apps.portale.services.negozio_invio_service"
        for quantita, attesa in (("3.000000", "3"), ("2.500000", "2,5"), ("100.000000", "100"), ("1500.000000", "1.500")):
            with self.subTest(quantita=quantita), patch(f"{modulo}.nome_azienda_nelle_email", return_value="ACME"):
                servizio._bozza_avviso({**voce, "quantita": Decimal(quantita)})
                self.assertEqual(bozze.prepare_draft.call_args.kwargs["variabili"]["quantita"], attesa)
