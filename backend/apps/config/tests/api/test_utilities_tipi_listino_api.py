# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: API della matrice utility / tipi di listino, dal percorso vero fino al
#        repository, che e' finto: envelope, contratto del corpo, 404, admin.
#        La giuntura col verbo del DB la prova
#        `config/tests/db/test_utilities_tipi_listino_db.py`.
# ------------------------------------------------------------
"""
Indice test eseguiti:
 1) test_get_consegna_tutte_le_coppie
 2) test_put_accende_e_ritorna_la_coppia_riletta
 3) test_put_corpo_fuori_contratto — attivo assente, null, stringa, chiave in piu' -> 400, verbo mai chiamato
 4) test_put_coppia_inesistente — 404, verbo mai chiamato
 5) test_solo_super_admin — GET e PUT -> 403
"""
from __future__ import annotations

import json
from unittest.mock import Mock, patch

from apps.core.tests._helpers.jwt_mock import ClientApi, JwtMockedApiTest

_AUTH = "rest_framework_simplejwt.authentication.JWTAuthentication.authenticate"
_PERM = "apps.core.api.permissions.IsAdminZeroERP.has_permission"
_REPO = "apps.config.services.utilities_tipi_listino_service.UtilitiesTipiListinoRepository"
_BASE = "/api/v1/config/utilities-tipi-listino/"

_COPPIA = {
    "utility_id": 5, "utility_codice": "BASE", "utility_descrizione": "Servizio Base",
    "tipologia_id": 6, "tipologia_codice": "SERVIZI", "tipologia_descrizione": "Servizi",
    "id": None, "attivo": False, "nata_dal_seed": False,
    "listini_count": 0,
}


@patch(_AUTH, return_value=(Mock(), None))
class UtilitiesTipiListinoApiTests(JwtMockedApiTest):
    def setUp(self) -> None:
        super().setUp()
        self.client = ClientApi()

    def _put(self, corpo: object, percorso: str = "5/6/"):
        return self.client.put(
            _BASE + percorso, data=json.dumps(corpo), content_type="application/json",
        )

    def test_get_consegna_tutte_le_coppie(self, _auth) -> None:
        with patch(_PERM, return_value=True), patch(_REPO, autospec=True) as repo:
            repo.return_value.list_coppie.return_value = [_COPPIA]
            resp = self.client.get(_BASE)
        self.assertEqual(resp.status_code, 200)
        self.assertEqual(resp.json()["data"], {"count": 1, "results": [_COPPIA]})

    def test_put_accende_e_ritorna_la_coppia_riletta(self, _auth) -> None:
        accesa = {**_COPPIA, "id": 40, "attivo": True}
        with patch(_PERM, return_value=True), patch(_REPO, autospec=True) as repo:
            repo.return_value.get_coppia.side_effect = [_COPPIA, accesa]
            resp = self._put({"attivo": True})
        self.assertEqual(resp.status_code, 200)
        self.assertEqual(resp.json()["data"], accesa)
        repo.return_value.imposta_coppia.assert_called_once_with(5, 6, True)

    def test_put_corpo_fuori_contratto(self, _auth) -> None:
        for corpo in ({}, {"attivo": None}, {"attivo": "true"}, {"attivo": True, "utility_id": 1}):
            with (
                self.subTest(corpo=corpo),
                patch(_PERM, return_value=True),
                patch(_REPO, autospec=True) as repo,
            ):
                resp = self._put(corpo)
                self.assertEqual(resp.status_code, 400)
                self.assertEqual(resp.json()["error"]["code"], "E_CONFIG_VALIDATION")
                repo.return_value.imposta_coppia.assert_not_called()

    def test_put_coppia_inesistente(self, _auth) -> None:
        with patch(_PERM, return_value=True), patch(_REPO, autospec=True) as repo:
            repo.return_value.get_coppia.return_value = None
            resp = self._put({"attivo": True}, "5/99999/")
        self.assertEqual(resp.status_code, 404)
        self.assertEqual(resp.json()["error"]["code"], "E_CONFIG_MATRICE_NOT_FOUND")
        repo.return_value.imposta_coppia.assert_not_called()

    def test_solo_super_admin(self, _auth) -> None:
        with patch(_PERM, return_value=False), patch(_REPO, autospec=True) as repo:
            self.assertEqual(self.client.get(_BASE).status_code, 403)
            self.assertEqual(self._put({"attivo": True}).status_code, 403)
        repo.assert_not_called()
