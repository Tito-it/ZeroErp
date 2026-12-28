# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Endpoint dell'agenda dell'operatore: vista, finestra, forma della
#        risposta e scelta del reparto. Repository finto, nessun database.
# ------------------------------------------------------------

"""
Indice test:
 1. test_parte_dalla_vista_personale
 2. test_la_vista_del_reparto_passa_al_database
 3. test_una_vista_ignota_e_un_400
 4. test_il_reparto_si_offre_con_azione_e_reparto
 5. test_la_fascia_e_i_giorni_passano_al_repository
 6. test_un_filtro_che_non_si_capisce_e_un_400
"""

from datetime import date
from unittest.mock import patch

from apps.core.services.permissions_resolver import PermissionResolver
from apps.core.tests._helpers.jwt_mock import ClientApi, JwtMockedApiTest
from apps.core.tests._helpers.operatore_di_prova import operatore_di_prova

_REPO = "apps.pratiche.services.agenda_service.AgendaRepository"
_AUTH = "rest_framework_simplejwt.authentication.JWTAuthentication.authenticate"
_URL = "/api/v1/pratiche/agenda/"
_CONTEGGI = [{"fascia": "SCADUTA", "giorni": None, "numero": 1}]


class AgendaApiTests(JwtMockedApiTest):

    def setUp(self):
        super().setUp()
        self.client = ClientApi()
        # Un operatore qualunque, senza livelli: la rotta non chiede l'area.
        for patcher in (
            patch(_AUTH, return_value=(operatore_di_prova(user_id=42), None)),
            patch.object(PermissionResolver, "get_ruolo_applicativo", autospec=True,
                         return_value="OPERATORE"),
        ):
            patcher.start()
            self.addCleanup(patcher.stop)
        azione = patch.object(PermissionResolver, "check_azione", autospec=True, return_value=False)
        self.azione = azione.start()
        self.addCleanup(azione.stop)
        repo = patch(_REPO, autospec=True)
        self.repo = repo.start().return_value
        self.addCleanup(repo.stop)
        self.repo.list_voci.return_value = ([{"tipo": "ATTIVITA"}], 1)
        self.repo.list_conteggi.return_value = _CONTEGGI
        self.repo.ha_reparto.return_value = True

    def test_parte_dalla_vista_personale(self):
        resp = self.client.get(_URL + "?limit=5")
        self.assertEqual(resp.status_code, 200, resp.content)
        self.assertEqual(resp.json()["data"], {
            "vista": "PERSONALE",
            "vista_reparto_disponibile": False,
            "conteggi": _CONTEGGI,
            "count": 1,
            "results": [{"tipo": "ATTIVITA"}],
        })
        self.repo.list_voci.assert_called_once_with(
            "PERSONALE", limit=5, offset=0, fascia=None, dal=None, al=None)

    def test_la_vista_del_reparto_passa_al_database(self):
        self.assertEqual(self.client.get(_URL + "?vista=reparto").status_code, 200)
        self.assertEqual(self.repo.list_voci.call_args.args, ("REPARTO",))
        self.repo.list_conteggi.assert_called_once_with("REPARTO")

    def test_una_vista_ignota_e_un_400(self):
        resp = self.client.get(_URL + "?vista=direzione")
        self.assertEqual(resp.status_code, 400)
        self.assertEqual(resp.json()["error"]["code"], "E_PRATICA_VALIDATION")
        self.repo.list_voci.assert_not_called()

    def test_il_reparto_si_offre_con_azione_e_reparto(self):
        for azione, reparto in ((True, True), (True, False), (False, True)):
            with self.subTest(azione=azione, reparto=reparto):
                self.azione.return_value = azione
                self.repo.ha_reparto.return_value = reparto
                dati = self.client.get(_URL).json()["data"]
                self.assertIs(dati["vista_reparto_disponibile"], azione and reparto)

    def test_la_fascia_e_i_giorni_passano_al_repository(self):
        resp = self.client.get(_URL + "?fascia=scaduta&dal=2026-12-28&al=2027-01-03")
        self.assertEqual(resp.status_code, 200, resp.content)
        self.repo.list_voci.assert_called_once_with(
            "PERSONALE", limit=25, offset=0, fascia="SCADUTA",
            dal=date(2026, 12, 28), al=date(2027, 1, 3))
        # I conteggi restano di tutta la vista.
        self.repo.list_conteggi.assert_called_once_with("PERSONALE")

    def test_un_filtro_che_non_si_capisce_e_un_400(self):
        for query in ("fascia=IERI", "dal=2026-12-28", "al=2026-12-28",
                      "dal=2027-01-03&al=2026-12-28", "dal=28/12/2026&al=2027-01-03"):
            with self.subTest(query=query):
                resp = self.client.get(f"{_URL}?{query}")
                self.assertEqual(resp.status_code, 400, resp.content)
        self.repo.list_voci.assert_not_called()
