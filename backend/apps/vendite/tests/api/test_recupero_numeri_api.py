# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le tre rotte della procedura di recupero dei numeri di fattura
#        (brief-db-fattura-numerata-non-inviata §13.2 K-12 e K-13): la forma
#        dei parametri, il passaggio al service, l'idempotenza e il permesso
#        dichiarato dal gesto.
# Note: ⚠️ Il service e' un mock: qui non si prova che cosa e' liberabile, che
#       e' del database (pgTAP `vendite/test-recupero-fatture-domanda-v1` e
#       `test-recupera-numeri-fatture-v1`). La chiamata vera del verbo dal
#       service sta in `tests/db/test_recupero_numeri_db.py`.
# ------------------------------------------------------------
"""
Indice test eseguiti:
1) RecuperoNumeriApiTests.test_punti_ok — anno e serie al service, risposta com'e'
2) RecuperoNumeriApiTests.test_punti_serie_assente_e_il_contatore_senza_serie
2b) RecuperoNumeriApiTests.test_la_serie_non_si_ripulisce
3) RecuperoNumeriApiTests.test_punti_anno_zero_e_un_anno — la numerazione continua
4) RecuperoNumeriApiTests.test_punti_senza_anno_400
5) RecuperoNumeriApiTests.test_punti_anno_fuori_dallo_smallint_400
6) RecuperoNumeriApiTests.test_insieme_ok
7) RecuperoNumeriApiTests.test_insieme_senza_numero_da_400
8) RecuperoNumeriApiTests.test_recupera_ok — il corpo arriva intero al service
9) RecuperoNumeriApiTests.test_recupera_vuole_la_chiave_di_idempotenza
10) RecuperoNumeriApiTests.test_recupera_dichiara_l_azione_del_verbo
11) RecuperoNumeriJwtApiTests.test_recupera_vuole_il_jwt
12) RecuperoNumeriPermessoApiTests.test_recupera_senza_azione_403 — il service non parte
13) RecuperoNumeriPermessoApiTests.test_letture_col_solo_livello_di_lettura
"""

import json
from unittest.mock import Mock, patch

from django.test import Client

from apps.core.tests._helpers.jwt_mock import JwtMockedApiTest
from apps.core.tests._helpers.operatore_di_prova import operatore_di_prova
from apps.vendite.api.views_recupero_numeri import ApiRecuperoNumeri
from apps.vendite.services.recupero_numeri_service import AZIONE_RECUPERA_NUMERI

_BASE = "/api/v1/vendite/registri/7/recupero-numeri/"
_SERVICE = "apps.vendite.api.views_recupero_numeri.RecuperoNumeriService"
_AUTH = "rest_framework_simplejwt.authentication.JWTAuthentication.authenticate"
_SCOPE = "apps.vendite.api.views_recupero_numeri.PermissionResolver.get_emittenti_sr_ids"

_CORPO = {
    "anno": 2026, "serie": "VX2", "numero_da": 109,
    "motivo": "Lotto da rifare", "fatture_attese": [45105],
}


class RecuperoNumeriApiTests(JwtMockedApiTest):
    come_super_admin = True

    def setUp(self) -> None:
        super().setUp()
        self.client = Client()
        for bersaglio, kwargs in (
            (_AUTH, {"return_value": (Mock(), None)}),
            (_SCOPE, {"return_value": [11]}),
            (_SERVICE, {"autospec": True}),
        ):
            p = patch(bersaglio, **kwargs)
            mock = p.start()
            self.addCleanup(p.stop)
            if bersaglio == _SERVICE:
                self.service = mock.return_value

    def test_punti_ok(self) -> None:
        self.service.punti_di_partenza.return_value = {"punti": [{"numero_da": 109}]}
        response = self.client.get(_BASE + "punti/", {"anno": "2026", "serie": "VX2"})
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["data"], {"punti": [{"numero_da": 109}]})
        self.service.punti_di_partenza.assert_called_once_with(7, [11], anno=2026, serie="VX2")

    def test_punti_serie_assente_e_il_contatore_senza_serie(self) -> None:
        self.service.punti_di_partenza.return_value = {"punti": []}
        self.client.get(_BASE + "punti/", {"anno": "2026"})
        self.service.punti_di_partenza.assert_called_once_with(7, [11], anno=2026, serie="")

    # La serie e' un pezzo della chiave del contatore: arriva com'e', spazi
    # compresi, alle letture come al gesto.
    def test_la_serie_non_si_ripulisce(self) -> None:
        self.service.punti_di_partenza.return_value = {"punti": []}
        self.client.get(_BASE + "punti/", {"anno": "2026", "serie": " A "})
        self.service.punti_di_partenza.assert_called_once_with(7, [11], anno=2026, serie=" A ")

    def test_punti_anno_zero_e_un_anno(self) -> None:
        self.service.punti_di_partenza.return_value = {"punti": []}
        response = self.client.get(_BASE + "punti/", {"anno": "0"})
        self.assertEqual(response.status_code, 200)
        self.service.punti_di_partenza.assert_called_once_with(7, [11], anno=0, serie="")

    def test_punti_senza_anno_400(self) -> None:
        response = self.client.get(_BASE + "punti/")
        self.assertEqual(response.status_code, 400)
        self.assertEqual(response.json()["error"]["code"], "E_VENDITE_VALIDATION")
        self.service.punti_di_partenza.assert_not_called()

    def test_punti_anno_fuori_dallo_smallint_400(self) -> None:
        response = self.client.get(_BASE + "punti/", {"anno": "40000"})
        self.assertEqual(response.status_code, 400)
        self.service.punti_di_partenza.assert_not_called()

    def test_insieme_ok(self) -> None:
        self.service.insieme.return_value = {"numero_da": 108, "fatture_ids": [1]}
        response = self.client.get(
            _BASE + "insieme/", {"anno": "2026", "serie": "VX2", "numero_da": "109"},
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["data"]["numero_da"], 108)
        self.service.insieme.assert_called_once_with(
            7, [11], anno=2026, serie="VX2", numero_da=109,
        )

    def test_insieme_senza_numero_da_400(self) -> None:
        response = self.client.get(_BASE + "insieme/", {"anno": "2026"})
        self.assertEqual(response.status_code, 400)
        self.assertEqual(response.json()["error"]["code"], "E_VENDITE_VALIDATION")
        self.service.insieme.assert_not_called()

    def test_recupera_ok(self) -> None:
        self.service.recupera.return_value = {"recupero_id": 16, "numero_da": 109}
        response = self.client.post(
            _BASE, data=json.dumps(_CORPO), content_type="application/json",
            headers={"Idempotency-Key": "idem-recupero-1"},
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["data"]["recupero_id"], 16)
        self.service.recupera.assert_called_once_with(7, _CORPO)

    def test_recupera_vuole_la_chiave_di_idempotenza(self) -> None:
        response = self.client.post(_BASE, data=json.dumps(_CORPO), content_type="application/json")
        self.assertEqual(response.status_code, 400)
        self.assertEqual(response.json()["error"]["code"], "E_IDEMPOTENCY_KEY_REQUIRED")
        self.service.recupera.assert_not_called()

    def test_recupera_dichiara_l_azione_del_verbo(self) -> None:
        self.assertEqual(ApiRecuperoNumeri.post_permission, AZIONE_RECUPERA_NUMERI)
        self.assertEqual(AZIONE_RECUPERA_NUMERI, "recupera_numeri_fatture")


class RecuperoNumeriJwtApiTests(JwtMockedApiTest):

    def setUp(self) -> None:
        super().setUp()
        self.client = Client()

    def test_recupera_vuole_il_jwt(self) -> None:
        response = self.client.post(
            _BASE, data=json.dumps(_CORPO), content_type="application/json",
            headers={"Idempotency-Key": "idem-recupero-2"},
        )
        self.assertEqual(response.status_code, 401)


class RecuperoNumeriPermessoApiTests(JwtMockedApiTest):

    def setUp(self) -> None:
        super().setUp()
        self.client = Client()
        for bersaglio in (
            "apps.core.api.permissions.save_user_cache",
            "apps.core.api.permissions.PermissionResolver",
            _AUTH, _SERVICE,
        ):
            p = patch(bersaglio)
            mock = p.start()
            self.addCleanup(p.stop)
            if bersaglio.endswith("PermissionResolver"):
                self.resolver = mock
            elif bersaglio == _AUTH:
                mock.return_value = (operatore_di_prova(user_id=42), None)
            elif bersaglio == _SERVICE:
                self.service = mock.return_value
        p = patch("apps.core.api.permissions.load_user_cache", return_value=None)
        p.start()
        self.addCleanup(p.stop)
        p = patch(_SCOPE, return_value=[11])
        p.start()
        self.addCleanup(p.stop)
        self.resolver.is_super_admin.return_value = False
        self.resolver.get_area_schema_db.return_value = "vendite"

    # Scopo: senza l'azione il cancello della rotta chiude prima del verbo.
    def test_recupera_senza_azione_403(self) -> None:
        self.resolver.get_livello_area.return_value = "TUTTO"
        self.resolver.check_azione.return_value = False
        response = self.client.post(
            _BASE, data=json.dumps(_CORPO), content_type="application/json",
            headers={"Idempotency-Key": "idem-recupero-3"},
        )
        self.assertEqual(response.status_code, 403)
        self.service.recupera.assert_not_called()

    # Scopo: la domanda e' una lettura: basta il livello di lettura sull'area.
    def test_letture_col_solo_livello_di_lettura(self) -> None:
        self.resolver.get_livello_area.return_value = "LETTURA"
        self.service.punti_di_partenza.return_value = {"punti": []}
        response = self.client.get(_BASE + "punti/", {"anno": "2026"})
        self.assertEqual(response.status_code, 200)
        self.resolver.check_azione.assert_not_called()
