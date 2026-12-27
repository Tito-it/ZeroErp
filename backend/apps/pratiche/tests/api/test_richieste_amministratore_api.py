# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Endpoint della richiesta all'amministratore: corpo, porte e forma
#        della risposta. Service finto, nessun database.
# ------------------------------------------------------------

"""
Indice test:
 1. test_invia_passa_il_corpo_al_repository
 2. test_invia_rifiuta_corpo_incompleto_o_ignoto
 3. test_le_mie_sono_di_chi_chiama
 4. test_letta_e_ritira
 5. test_chi_risponde_passa_dalla_porta_admin
 6. test_chiudi
"""

from datetime import date
from unittest.mock import Mock, patch

from apps.core.api.base_views import AdminAPIView
from apps.core.tests._helpers.jwt_mock import ClientApi, JwtMockedApiTest
from apps.pratiche.api import views_richieste_amministratore as views

_REPO = (
    "apps.pratiche.services.richieste_amministratore_service.RichiesteAmministratoreRepository"
)
_AUTH = "rest_framework_simplejwt.authentication.JWTAuthentication.authenticate"
_UTENTE = 42
_URL = "/api/v1/pratiche/richieste-amministratore/"
_CORPO = {
    "target_tipo": "SOGGETTO", "target_chiave": "abc",
    "codice_rifiuto": "E_MODIFICA_RISERVATA_AMMINISTRATORE",
}


class RichiesteAmministratoreApiTests(JwtMockedApiTest):
    come_super_admin = True

    def setUp(self):
        super().setUp()
        self.client = ClientApi()
        autentica = patch(_AUTH, return_value=(Mock(id=_UTENTE), None))
        autentica.start()
        self.addCleanup(autentica.stop)
        patcher = patch(_REPO, autospec=True)
        self.repo = patcher.start().return_value
        self.addCleanup(patcher.stop)

    def _post(self, percorso="", corpo=None):
        return self.client.post(_URL + percorso, data=corpo or {}, content_type="application/json")

    def test_invia_passa_il_corpo_al_repository(self):
        self.repo.invia.return_value = {"pratica_id": 7, "gia_aperta": False}
        resp = self._post(corpo={**_CORPO, "nota": " x ", "data_scadenza": "2027-01-10"})
        self.assertEqual(resp.status_code, 200, resp.content)
        self.assertEqual(resp.json()["data"], {"pratica_id": 7, "gia_aperta": False})
        self.repo.invia.assert_called_once_with(
            **_CORPO, campo=None, nota="x", data_scadenza=date(2027, 1, 10))

    def test_invia_rifiuta_corpo_incompleto_o_ignoto(self):
        senza = {k: v for k, v in _CORPO.items() if k != "target_chiave"}
        for corpo in (senza, {**_CORPO, "modifica_voluta": {}}):
            with self.subTest(corpo=corpo):
                resp = self._post(corpo=corpo)
                self.assertEqual(resp.status_code, 400)
                self.assertEqual(resp.json()["error"]["code"], "E_PRATICA_VALIDATION")
        self.repo.invia.assert_not_called()

    def test_le_mie_sono_di_chi_chiama(self):
        self.repo.list_di_utente.return_value = ([{"pratica_id": 7}], 1)
        resp = self.client.get(_URL + "?limit=5")
        self.assertEqual(resp.json()["data"], {"count": 1, "results": [{"pratica_id": 7}]})
        args, kwargs = self.repo.list_di_utente.call_args
        self.assertEqual(args, (_UTENTE,))
        self.assertEqual(kwargs, {"anche_concluse": False, "limit": 5, "offset": 0})

    def test_letta_e_ritira(self):
        self.repo.segna_letta.return_value = "2026-12-27T10:00:00Z"
        self.assertEqual(self._post("7/letta/").json()["data"]["risposta_letta_il"],
                         "2026-12-27T10:00:00Z")
        self.assertEqual(self._post("7/ritira/").status_code, 200)
        self.repo.ritira.assert_called_once_with(7)

    def test_chi_risponde_passa_dalla_porta_admin(self):
        for view in (views.ApiRichiestaAmministratoreChiudi,
                     views.ApiRichiesteAmministratoreTutteLeAziende):
            self.assertTrue(issubclass(view, AdminAPIView))

    def test_chiudi(self):
        resp = self._post("7/chiudi/", {"esito": "RIFIUTATA", "risposta": "No."})
        self.assertEqual(resp.status_code, 200, resp.content)
        self.repo.chiudi.assert_called_once_with(7, esito="RIFIUTATA", risposta="No.")
        self.assertEqual(self._post("7/chiudi/", {"esito": "RIFIUTATA"}).status_code, 400)
