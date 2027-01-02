# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le rotte delle fatture dell'area clienti senza DB: la porta, i
#        parametri, cio' che arriva al repository e la cache. Le funzioni vere
#        le prova `tests/db/test_fatture_db.py`.
# ------------------------------------------------------------

"""Indice test:

1. test_l_operatore_non_entra — 403 con la veste OPERATORE, su ogni rotta
2. test_i_totali_escono_come_sono
3. test_l_elenco_passa_finestra_e_filtri — il filtro in maiuscolo, il periodo, la forma
   `{count, results}` dal `{totale_righe, righe}` del DB
4. test_senza_filtri_vale_il_default_del_db — filtro e periodo assenti arrivano `None`
5. test_un_parametro_sbagliato_e_un_400 — filtro fuori vocabolario, data, finestra: senza
   chiamare il repository, e il filtro senza `field`
6. test_il_dettaglio_e_la_richiesta_della_mail — l'id arriva al repository
7. test_la_richiesta_della_mail_vuole_la_key
8. test_nessuna_risposta_resta_nella_cache — le letture e il file
"""

from __future__ import annotations

from datetime import date
from typing import Any
from unittest.mock import Mock, patch

from django.test import Client, override_settings

from apps.core.tests._helpers.jwt_mock import JwtMockedApiTest
from apps.portale.services.fatture_service import FILTRI_FATTURE

_AUTH = "rest_framework_simplejwt.authentication.JWTAuthentication.authenticate"
_RUOLO = "apps.core.api.permissions.PermissionResolver.get_ruolo_applicativo"
_BASE = "/api/v1/portale/fatture"
_SENZA_CACHE = "private, no-store"


class FattureViewsTests(JwtMockedApiTest):
    def setUp(self) -> None:
        super().setUp()
        self.ruolo = self._patch(_RUOLO, return_value="CLIENTE")
        self._patch(_AUTH, return_value=(Mock(id=5, is_authenticated=True), None))
        repo = patch("apps.portale.services.fatture_service.FattureRepository", autospec=True)
        self.repo = repo.start().return_value
        self.addCleanup(repo.stop)
        self.repo.list_fatture.return_value = {"totale_righe": 0, "righe": []}

    def _patch(self, dove: str, **kw: Any) -> Any:
        p = patch(dove, **kw)
        self.addCleanup(p.stop)
        return p.start()

    def test_l_operatore_non_entra(self) -> None:
        self.ruolo.return_value = "OPERATORE"
        for url in ("/", "/totali/", "/9/", "/9/pdf/"):
            with self.subTest(url=url):
                self.assertEqual(self.client.get(f"{_BASE}{url}").status_code, 403)
        self.assertEqual(self.client.post(f"{_BASE}/9/chiedi-mail/", {}, content_type="application/json").status_code, 403)
        self.assertEqual(self.repo.method_calls, [])

    def test_i_totali_escono_come_sono(self) -> None:
        totali = {"alla_data": "2027-01-01", "valute": [{"valuta_codice": "EUR", "da_pagare": "10.00"}]}
        self.repo.get_totali.return_value = totali
        self.assertEqual(self.client.get(f"{_BASE}/totali/").json()["data"], totali)

    def test_l_elenco_passa_finestra_e_filtri(self) -> None:
        self.repo.list_fatture.return_value = {"totale_righe": 41, "righe": [{"fattura_id": 3}]}
        risposta = self.client.get(
            f"{_BASE}/?filtro=scadute&data_da=2026-01-01&data_a=2026-12-31&limit=10&offset=20",
        )
        self.assertEqual(risposta.json()["data"], {"count": 41, "results": [{"fattura_id": 3}]})
        self.repo.list_fatture.assert_called_once_with(
            limit=10, offset=20, filtro="SCADUTE", dal=date(2026, 1, 1), al=date(2026, 12, 31),
        )

    def test_senza_filtri_vale_il_default_del_db(self) -> None:
        self.client.get(f"{_BASE}/?limit=5")
        self.repo.list_fatture.assert_called_once_with(limit=5, offset=0, filtro=None, dal=None, al=None)
        for filtro in FILTRI_FATTURE:
            with self.subTest(filtro=filtro):
                self.assertEqual(self.client.get(f"{_BASE}/?filtro={filtro}").status_code, 200)

    def test_un_parametro_sbagliato_e_un_400(self) -> None:
        for query in ("filtro=PAGATE", "data_da=ieri", "data_a=2026-13-01", "limit=0", "page=2"):
            with self.subTest(query=query):
                risposta = self.client.get(f"{_BASE}/?{query}")
                self.assertEqual(risposta.status_code, 400, risposta.content)
        self.repo.list_fatture.assert_not_called()
        # Un filtro e' un parametro di query: il 400 non accende un campo.
        errore = self.client.get(f"{_BASE}/?filtro=PAGATE").json()["error"]
        self.assertEqual(errore["code"], "E_VALIDATION_INPUT")
        self.assertFalse(errore.get("fields"))

    def test_il_dettaglio_e_la_richiesta_della_mail(self) -> None:
        self.repo.get_fattura.return_value = {"fattura_id": 9, "rate": []}
        self.assertEqual(self.client.get(f"{_BASE}/9/").json()["data"], {"fattura_id": 9, "rate": []})
        self.repo.get_fattura.assert_called_once_with(9)

        stato = {"fattura_id": 9, "mail_richiedibile": False, "mail_stato": "IN_CORSO"}
        self.repo.chiedi_mail.return_value = stato
        risposta = self.client.post(f"{_BASE}/9/chiedi-mail/", {}, content_type="application/json")
        self.assertEqual(risposta.json()["data"], stato)
        self.repo.chiedi_mail.assert_called_once_with(9)

    @override_settings(IDEMPOTENCY_KEY_OBBLIGATORIA=True)
    def test_la_richiesta_della_mail_vuole_la_key(self) -> None:
        risposta = Client().post(f"{_BASE}/9/chiedi-mail/", {}, content_type="application/json")
        self.assertEqual(risposta.status_code, 400)
        self.assertEqual(risposta.json()["error"]["code"], "E_IDEMPOTENCY_KEY_REQUIRED")
        self.repo.chiedi_mail.assert_not_called()

    def test_nessuna_risposta_resta_nella_cache(self) -> None:
        self.repo.get_totali.return_value = {"alla_data": "2027-01-01", "valute": []}
        self.repo.get_fattura.return_value = {"fattura_id": 9}
        self.repo.get_pdf.return_value = {
            "storage_key": "k", "file_name": "fattura.pdf", "mime_type": "application/pdf", "sha256": "x",
        }
        self._patch("apps.portale.services.fatture_service.get_storage")
        self._patch("apps.portale.services.file_concesso.leggi_da_storage", return_value=b"%PDF")
        for url in ("/", "/totali/", "/9/", "/9/pdf/"):
            with self.subTest(url=url):
                self.assertEqual(self.client.get(f"{_BASE}{url}")["Cache-Control"], _SENZA_CACHE)
        pdf = self.client.get(f"{_BASE}/9/pdf/")
        self.assertEqual((pdf.content, pdf["Content-Type"]), (b"%PDF", "application/pdf"))
        self.assertIn("fattura.pdf", pdf["Content-Disposition"])
