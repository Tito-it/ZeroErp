# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le due rotte della correzione di una fattura numerata
#        (brief-db-be-correzione-fattura-numerata §7.9): passaggio al service,
#        idempotenza, permesso.
# Note: Il service e' un mock: la correzione vera, dal service al database, sta
#       in `tests/db/test_correzione_fattura_db.py`.
# ------------------------------------------------------------
"""
Indice test eseguiti:
1) CorrezioneFatturaApiTests.test_apri_passa_il_corpo
2) CorrezioneFatturaApiTests.test_chiudi_restituisce_l_esito
3) CorrezioneFatturaApiTests.test_vogliono_la_chiave_di_idempotenza
4) CorrezioneFatturaPermessoApiTests.test_senza_azione_403 — il service non parte
"""
import json
from unittest.mock import Mock, patch

from django.test import Client

from apps.core.tests._helpers.jwt_mock import JwtMockedApiTest
from apps.core.tests._helpers.operatore_di_prova import operatore_di_prova

_BASE = "/api/v1/vendite/fatture/7/correzione/"
_SERVICE = "apps.vendite.api.views_correzione_fattura.CorrezioneFatturaService"
_AUTH = "rest_framework_simplejwt.authentication.JWTAuthentication.authenticate"


def _post(client: Client, verbo: str, corpo: dict, **headers: str):
    return client.post(
        f"{_BASE}{verbo}/", data=json.dumps(corpo), content_type="application/json",
        headers=headers,
    )


class CorrezioneFatturaApiTests(JwtMockedApiTest):
    come_super_admin = True

    def setUp(self) -> None:
        super().setUp()
        self.client = Client()
        p = patch(_AUTH, return_value=(Mock(), None))
        p.start()
        self.addCleanup(p.stop)
        p = patch(_SERVICE, autospec=True)
        self.service = p.start().return_value
        self.addCleanup(p.stop)

    def test_apri_passa_il_corpo(self) -> None:
        self.service.apri.return_value = {"correzione_id": 3, "fattura_id": 7}
        r = _post(self.client, "apri", {"motivo": "prezzo"}, **{"Idempotency-Key": "corr-apri-1"})
        self.assertEqual(r.status_code, 200, r.content)
        self.assertEqual(r.json()["data"], {"correzione_id": 3, "fattura_id": 7})
        self.service.apri.assert_called_once_with(7, {"motivo": "prezzo"})

    def test_chiudi_restituisce_l_esito(self) -> None:
        self.service.chiudi.return_value = {"correzione_id": 3, "righe_scoperte": 1}
        r = _post(self.client, "chiudi", {}, **{"Idempotency-Key": "corr-chiudi-1"})
        self.assertEqual(r.status_code, 200, r.content)
        self.assertEqual(r.json()["data"]["righe_scoperte"], 1)
        self.service.chiudi.assert_called_once_with(7)

    def test_vogliono_la_chiave_di_idempotenza(self) -> None:
        for verbo in ("apri", "chiudi"):
            with self.subTest(verbo=verbo):
                r = _post(self.client, verbo, {"motivo": "x"})
                self.assertEqual(r.json()["error"]["code"], "E_IDEMPOTENCY_KEY_REQUIRED")
        self.service.apri.assert_not_called()
        self.service.chiudi.assert_not_called()


class CorrezioneFatturaPermessoApiTests(JwtMockedApiTest):
    def setUp(self) -> None:
        super().setUp()
        self.client = Client()
        for bersaglio in ("save_user_cache", "PermissionResolver"):
            p = patch(f"apps.core.api.permissions.{bersaglio}")
            mock = p.start()
            self.addCleanup(p.stop)
        # Scrive sull'area, ma non ha l'azione.
        mock.is_super_admin.return_value = False
        mock.get_area_schema_db.return_value = "vendite"
        mock.get_livello_area.return_value = "TUTTO"
        mock.get_livello_effettivo.return_value = "TUTTO"
        mock.check_azione.return_value = False
        for p in (
            patch(_AUTH, return_value=(operatore_di_prova(user_id=42), None)),
            patch("apps.core.api.permissions.load_user_cache", return_value=None),
        ):
            p.start()
            self.addCleanup(p.stop)
        p = patch(_SERVICE)
        self.service = p.start().return_value
        self.addCleanup(p.stop)

    def test_senza_azione_403(self) -> None:
        for verbo in ("apri", "chiudi"):
            with self.subTest(verbo=verbo):
                r = _post(self.client, verbo, {"motivo": "x"}, **{"Idempotency-Key": f"corr-{verbo}"})
                self.assertEqual(r.status_code, 403, r.content)
        self.service.apri.assert_not_called()
        self.service.chiudi.assert_not_called()
