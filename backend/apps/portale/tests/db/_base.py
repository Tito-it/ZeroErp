# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La base dei test dell'area clienti sul DB vero: il mondo dei pgTAP
#        (`dbops.fn_pgtap_crea_mondo_negozio`), la sessione della sua veste
#        CLIENTE e le chiamate HTTP con l'esito atteso. La usano i test del
#        negozio e quelli delle fatture.
# Note: ⭐ Tutto in transazione annullata.
#       ⚠️ Il cliente del mondo e' una societa', che senza secondo fattore il
#       cancello degli obblighi ferma prima della view: il cancello ha i suoi
#       test, e qui si toglie.
# ------------------------------------------------------------

from __future__ import annotations

import tempfile
import unittest
from pathlib import Path
from typing import Any
from unittest.mock import patch
from uuid import uuid4

from django.contrib.auth.models import User
from django.db import connection, transaction
from rest_framework.test import APIClient

from apps.core.api.multi_veste_token_serializer import emetti_refresh_veste
from apps.core.db._helpers import row_to_dict
from apps.core.services.storage.filesystem import build_filesystem_storage
from apps.core.tests.db_e2e import (
    apri_contesto_su,
    apri_transazione_annullata,
    richiedi_db_provvisto,
)


class MondoNegozioDbTest(unittest.TestCase):
    # I moduli di service che leggono i file dallo storage: nel test lo
    # storage e' una cartella sua.
    servizi_con_storage: tuple[str, ...] = ()
    etichetta_mondo = "area clienti be"

    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto()

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        cancello = patch("apps.core.api.jwt_audit_authentication.verifica_obblighi", return_value=None)
        cancello.start()
        self.addCleanup(cancello.stop)
        self.mondo = self._crea_mondo(self.etichetta_mondo)
        self.http = self._sessione_cliente(self.mondo)
        cartella = tempfile.TemporaryDirectory()
        self.addCleanup(cartella.cleanup)
        self.storage = build_filesystem_storage(root=Path(cartella.name), prefix="documenti")
        for modulo in self.servizi_con_storage:
            deposito = patch(f"{modulo}.get_storage", return_value=self.storage)
            deposito.start()
            self.addCleanup(deposito.stop)

    # Scopo: un mondo del negozio: azienda, operatore, cliente con la veste.
    @staticmethod
    def _crea_mondo(etichetta: str) -> dict[str, Any]:
        with connection.cursor() as cur:
            cur.execute("SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio(%s)", [etichetta])
            mondo = row_to_dict(cur)
        assert mondo is not None
        return mondo

    # Scopo: il client HTTP con la sessione della veste CLIENTE di un mondo.
    @staticmethod
    def _sessione_cliente(mondo: dict[str, Any]) -> APIClient:
        utente = User.objects.get(id=mondo["cliente_auth_user_id"])
        access = emetti_refresh_veste(
            utente, {"id": mondo["cliente_identita_id"], "ruolo_applicativo": "CLIENTE"},
        ).access_token
        http = APIClient()
        http.credentials(HTTP_AUTHORIZATION=f"Bearer {access}")
        return http

    # Scopo: un gesto dell'operatore di un mondo sul DB, fuori dalle rotte. La
    #        chiamata HTTP successiva riapre il contesto del cliente.
    def _da_operatore(self, sql: str, params: list[Any], *, mondo: dict[str, Any] | None = None) -> Any:
        with connection.cursor() as cur:
            apri_contesto_su(cur, (mondo or self.mondo)["operatore_auth_user_id"])
            cur.execute(sql, params)
            return cur.fetchone()

    # Scopo: una chiamata che deve riuscire; ne rende il `data`.
    def _ok(self, metodo: str, url: str, corpo: dict[str, Any] | None = None) -> Any:
        risposta = self._chiama(metodo, url, corpo)
        self.assertEqual(risposta.status_code, 200, risposta.content)
        return risposta.json()["data"]

    def _chiama(self, metodo: str, url: str, corpo: dict[str, Any] | None = None):
        extra = {"HTTP_IDEMPOTENCY_KEY": f"test-{uuid4()}"} if metodo == "post" else {}
        return getattr(self.http, metodo)(url, corpo, format="json" if corpo is not None else None, **extra)

    # Scopo: una chiamata rifiutata con quello status e quel codice.
    # ⚠️ In un savepoint suo: l'errore del DB interrompe la transazione che lo
    #    contiene, e qui e' quella di tutto il test.
    def _rifiuto(self, status: int, codice: str, metodo: str, url: str, corpo=None) -> dict[str, Any]:
        with transaction.atomic():
            risposta = self._chiama(metodo, url, corpo)
            transaction.set_rollback(True)
        errore = risposta.json()["error"]
        self.assertEqual((risposta.status_code, errore["code"]), (status, codice), risposta.content)
        return errore
