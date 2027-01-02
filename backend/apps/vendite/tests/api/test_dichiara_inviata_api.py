# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le due rotte di «Dichiara inviata», sulla fattura e sul lotto
#        (brief-area-clienti-fatture-e-saldi §8 punto 11): passaggio al
#        service, idempotenza, permesso.
# Note: Il service e' un mock: il verbo vero, dal service al database, sta in
#       `tests/db/test_dichiara_inviata_db.py`.
# ------------------------------------------------------------
"""
Indice test eseguiti:
1) DichiaraInviataApiTests.test_la_fattura_passa_il_suo_id
2) DichiaraInviataApiTests.test_il_lotto_passa_il_suo_id — e rende le fatture che il service ha reso
3) DichiaraInviataApiTests.test_vogliono_la_chiave_di_idempotenza
4) DichiaraInviataPermessoApiTests.test_senza_azione_403 — il service non parte
"""
from unittest.mock import Mock, patch

from django.test import Client

from apps.core.tests._helpers.jwt_mock import JwtMockedApiTest
from apps.core.tests._helpers.operatore_di_prova import operatore_di_prova

_FATTURA = "/api/v1/vendite/fatture/7/dichiara-inviata/"
_LOTTO = "/api/v1/vendite/lotti/3/dichiara-inviate/"
_SERVICE = "apps.vendite.api.views_dichiara_inviata.DichiaraInviataService"
_AUTH = "rest_framework_simplejwt.authentication.JWTAuthentication.authenticate"


def _post(client: Client, url: str, **headers: str):
    return client.post(url, data="{}", content_type="application/json", headers=headers)


class DichiaraInviataApiTests(JwtMockedApiTest):
    come_super_admin = True

    def setUp(self) -> None:
        super().setUp()
        self.client = Client()
        p = patch(_AUTH, return_value=(Mock(id=42, is_authenticated=True), None))
        p.start()
        self.addCleanup(p.stop)
        p = patch(_SERVICE, autospec=True)
        self.service = p.start().return_value
        self.addCleanup(p.stop)

    def test_la_fattura_passa_il_suo_id(self) -> None:
        esito = {"fattura_id": 7, "fattura_sdi_id": 11, "tentativo_num": 1}
        self.service.dichiara_fattura.return_value = esito
        r = _post(self.client, _FATTURA, **{"Idempotency-Key": "dich-fatt-1"})
        self.assertEqual(r.status_code, 200, r.content)
        self.assertEqual(r.json()["data"], esito)
        self.service.dichiara_fattura.assert_called_once_with(7)

    def test_il_lotto_passa_il_suo_id(self) -> None:
        esito = {"lotto_id": 3, "fatture": [{"fattura_id": 7, "fattura_sdi_id": 11, "tentativo_num": 1}]}
        self.service.dichiara_lotto.return_value = esito
        r = _post(self.client, _LOTTO, **{"Idempotency-Key": "dich-lotto-1"})
        self.assertEqual(r.status_code, 200, r.content)
        self.assertEqual(r.json()["data"], esito)
        # Il lotto e basta: quali fatture, e chi agisce, lo sa il verbo.
        self.service.dichiara_lotto.assert_called_once_with(3)

    def test_vogliono_la_chiave_di_idempotenza(self) -> None:
        for url in (_FATTURA, _LOTTO):
            with self.subTest(url=url):
                self.assertEqual(_post(self.client, url).json()["error"]["code"], "E_IDEMPOTENCY_KEY_REQUIRED")
        self.service.dichiara_fattura.assert_not_called()
        self.service.dichiara_lotto.assert_not_called()


class DichiaraInviataPermessoApiTests(JwtMockedApiTest):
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
        self.resolver = mock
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
        for url in (_FATTURA, _LOTTO):
            with self.subTest(url=url):
                r = _post(self.client, url, **{"Idempotency-Key": f"dich-{url}"})
                self.assertEqual(r.status_code, 403, r.content)
        self.service.dichiara_fattura.assert_not_called()
        self.service.dichiara_lotto.assert_not_called()
        azioni = {c.args[-1] for c in self.resolver.check_azione.call_args_list}
        self.assertEqual(azioni, {"dichiara_fatture_inviate"})
