# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Endpoint degli eventi dell'agenda: contratto del corpo e forma delle
#        risposte. Repository finto, nessun database.
# ------------------------------------------------------------

"""
Indice test:
 1. test_il_periodo_e_la_vista_passano_al_database
 2. test_senza_periodo_e_un_400
 3. test_la_creazione_passa_ogni_campo
 4. test_un_istante_senza_offset_accende_il_suo_campo
 5. test_una_chiave_sconosciuta_e_un_400
 6. test_la_modifica_vuole_tutti_i_campi
 7. test_la_modifica_completa_riscrive_quell_evento
 8. test_salta_dice_se_la_serie_continua
 9. test_elimina
"""

from datetime import date, datetime, timezone
from unittest.mock import patch

from apps.core.services.permissions_resolver import PermissionResolver
from apps.core.tests._helpers.jwt_mock import ClientApi, JwtMockedApiTest
from apps.core.tests._helpers.operatore_di_prova import operatore_di_prova
from apps.pratiche.services.eventi_agenda_service import CAMPI_EVENTO

_REPO = "apps.pratiche.services.eventi_agenda_service.EventiAgendaRepository"
_AUTH = "rest_framework_simplejwt.authentication.JWTAuthentication.authenticate"
_URL = "/api/v1/pratiche/agenda/eventi/"
_UID = "0b0f7a52-6f8e-4b8e-9d5c-2f1f0a3f7c11"
_VUOTO: dict = dict.fromkeys(CAMPI_EVENTO)
_JSON = "application/json"


class EventiAgendaApiTests(JwtMockedApiTest):

    def setUp(self):
        super().setUp()
        self.client = ClientApi()
        for patcher in (
            patch(_AUTH, return_value=(operatore_di_prova(user_id=42), None)),
            patch.object(PermissionResolver, "get_ruolo_applicativo", autospec=True,
                         return_value="OPERATORE"),
        ):
            patcher.start()
            self.addCleanup(patcher.stop)
        repo = patch(_REPO, autospec=True)
        self.repo = repo.start().return_value
        self.addCleanup(repo.stop)
        self.repo.list_eventi.return_value = [{"titolo": "Riunione"}]
        self.repo.salva.return_value = _UID

    def _campo_errato(self, resp, campo):
        self.assertEqual(resp.status_code, 400, resp.content)
        self.assertEqual(resp.json()["error"]["fields"], [campo])
        self.repo.salva.assert_not_called()

    def test_il_periodo_e_la_vista_passano_al_database(self):
        resp = self.client.get(_URL + "?dal=2026-12-28&al=2027-01-03&vista=reparto")
        self.assertEqual(resp.status_code, 200, resp.content)
        self.assertEqual(resp.json()["data"], {"count": 1, "results": [{"titolo": "Riunione"}]})
        self.repo.list_eventi.assert_called_once_with(date(2026, 12, 28), date(2027, 1, 3), "REPARTO")

    def test_senza_periodo_e_un_400(self):
        for query in ("", "?dal=2026-12-28", "?al=2026-12-28", "?dal=ieri&al=2026-12-28",
                      "?dal=2026-12-28&al=2026-12-28&vista=tutti"):
            with self.subTest(query=query):
                self.assertEqual(self.client.get(_URL + query).status_code, 400)
        self.repo.list_eventi.assert_not_called()

    def test_la_creazione_passa_ogni_campo(self):
        resp = self.client.post(_URL, {
            "titolo": " Riunione ", "visibilita": "REPARTO", "inizio": "2026-12-28T08:00:00Z",
            "fine": "2026-12-28T10:00:00+01:00", "ripeti_unita": "SETTIMANA", "ripeti_ogni": 2,
            "ripeti_giorni": [1, 3], "pratica_id": 7,
        }, content_type=_JSON)
        self.assertEqual(resp.status_code, 200, resp.content)
        self.assertEqual(resp.json()["data"], {"evento_uid": _UID})
        campi = self.repo.salva.call_args.args[0]
        self.assertEqual(campi.keys(), CAMPI_EVENTO)
        self.assertEqual(campi["inizio"], datetime(2026, 12, 28, 8, tzinfo=timezone.utc))
        self.assertEqual((campi["ripeti_giorni"], campi["pratica_id"]), ([1, 3], 7))
        self.assertIsNone(campi["billing_account_id"])
        self.assertIsNone(self.repo.salva.call_args.kwargs["evento_uid"])

    def test_un_istante_senza_offset_accende_il_suo_campo(self):
        self._campo_errato(self.client.post(_URL, {
            "titolo": "x", "visibilita": "PERSONALE", "inizio": "2026-12-28T08:00:00",
        }, content_type=_JSON), "inizio")

    def test_una_chiave_sconosciuta_e_un_400(self):
        resp = self.client.post(_URL, {"titolo": "x", "proprietario": 1}, content_type=_JSON)
        self.assertEqual(resp.status_code, 400)
        self.repo.salva.assert_not_called()

    def test_la_modifica_vuole_tutti_i_campi(self):
        # Il verbo svuota cio' che non riceve: le note sparirebbero in silenzio.
        corpo = {k: v for k, v in _VUOTO.items() if k != "note"} | {"titolo": "x"}
        resp = self.client.put(f"{_URL}{_UID}/", corpo, content_type=_JSON, HTTP_IDEMPOTENCY_KEY="k1")
        self.assertEqual(resp.status_code, 400, resp.content)
        self.repo.salva.assert_not_called()

    def test_la_modifica_completa_riscrive_quell_evento(self):
        resp = self.client.put(
            f"{_URL}{_UID}/", _VUOTO | {"titolo": "x", "visibilita": "PERSONALE"},
            content_type=_JSON, HTTP_IDEMPOTENCY_KEY="k2")
        self.assertEqual(resp.status_code, 200, resp.content)
        self.assertEqual(self.repo.salva.call_args.kwargs["evento_uid"], _UID)

    def test_salta_dice_se_la_serie_continua(self):
        for continua in (True, False):
            with self.subTest(continua=continua):
                self.repo.salta_data.return_value = continua
                resp = self.client.post(f"{_URL}{_UID}/salta/", {"giorno": "2026-12-28"}, content_type=_JSON)
                self.assertEqual(resp.json()["data"], {"serie_continua": continua})
        self.repo.salta_data.assert_called_with(_UID, date(2026, 12, 28))

    def test_elimina(self):
        resp = self.client.delete(f"{_URL}{_UID}/", HTTP_IDEMPOTENCY_KEY="k3")
        self.assertEqual(resp.status_code, 200, resp.content)
        self.repo.elimina.assert_called_once_with(_UID)
