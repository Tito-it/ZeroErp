# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: «Per chi entri?» (B5 di brief-db-accessi-area-clienti §5.5.8,
#        D-BE4-1, D-B5-1, D-B5-2): il passo della scelta del login sul
#        percorso client -> middleware -> view, e la veste di sessione
#        (opzioni e cambio) chiamata sulla view. Veri: le sfide firmate,
#        l'envelope, il cookie. Finti: i repository, la credenziale,
#        l'emissione della sessione, l'audit e la blacklist.
#        Il login vero di una persona referente di due clienti e' in
#        `test_login_credenziale_db`.
# ------------------------------------------------------------

"""
Indice test eseguiti:
 1) test_scelta_apre_la_sessione_sulla_veste_scelta — access, cookie, LOGIN col secondo fattore della sfida
 2) test_la_sfida_del_codice_non_apre_la_scelta — le due specie non si scambiano
 3) test_sfida_di_un_altra_porta_401
 4) test_veste_non_fra_quelle_della_porta_401 — niente sessione
 5) test_senza_identita_id_400
 6) test_blocco_dopo_la_password_ferma_la_scelta
 7) test_credenziale_disattivata_401, test_password_cambiata_dopo_la_sfida_401
 8) test_la_scelta_ha_un_contatore_suo
 9) test_opzioni_tolgono_la_veste_di_sessione — la porta dalla veste del token
10) test_operatore_non_ha_altre_vesti — porta admin: l'elenco ha solo la sua
11) test_cambio_apre_una_sessione_nuova_e_chiude_la_vecchia — D-B5-2
12) test_cambio_sulla_veste_di_sessione_404 — non e' fra le «altre»
13) test_cambio_senza_identita_id_400
14) test_cambio_da_una_sessione_chiusa_404 — l'access di una sessione chiusa non ne apre un'altra
"""

from __future__ import annotations

import json
from datetime import UTC, datetime
from unittest.mock import MagicMock, patch

from django.contrib.auth.models import User
from django.test import Client, SimpleTestCase
from rest_framework.request import Request

from apps.core.api.refresh_cookie import REFRESH_COOKIE_NAME
from apps.core.api.scelta_veste_views import AuditSceltaVesteTokenView, VesteDiSessioneView
from apps.core.services.auth_constants import (
    JWT_CLAIM_IDENTITA_ID,
    JWT_CLAIM_RUOLO_APPLICATIVO,
    JWT_CLAIM_SID,
)
from apps.core.services.sfida_secondo_fattore import SPECIE_CODICE, SPECIE_SCELTA, Sfida, emetti_sfida
from apps.core.tests._helpers.jwt_mock import JwtMockedApiTest

_MOD = "apps.core.api.scelta_veste_views"
_AUTH = "apps.core.api.auth_views"
_THROTTLE_DELLA_SCELTA = list(AuditSceltaVesteTokenView.throttle_classes)
_URL = "/api/v1/portale/token/veste/"
_IP = "203.0.113.7"
_IMPRONTA = "impronta-della-password"
_ALFA = {"id": 7, "soggetto_ruolo_id": 70, "ruolo_applicativo": "CLIENTE", "denominazione": "Alfa Srl"}
_BETA = {"id": 8, "soggetto_ruolo_id": 80, "ruolo_applicativo": "CLIENTE", "denominazione": "Beta Spa"}
_GAMMA = {"id": 9, "soggetto_ruolo_id": 90, "ruolo_applicativo": "FORNITORE_PORTALE", "denominazione": "Gamma"}


def _sfida(*, porta: str = "portale", specie: str = SPECIE_SCELTA, secondo_fattore: str | None = "TOTP") -> str:
    return emetti_sfida(
        Sfida(auth_user_id=42, identita_id=None, porta=porta, provenienza=_IP, impronta=_IMPRONTA,
              secondo_fattore=secondo_fattore),
        specie=specie,
    )


def _refresh_finto(sid: str = "sid-nuovo") -> MagicMock:
    token = MagicMock()
    token.__getitem__.side_effect = lambda k: sid if k == JWT_CLAIM_SID else None
    token.__str__.return_value = "refresh.nuovo"
    token.access_token.__str__.return_value = "access.nuovo"
    return token


class SceltaVesteTokenTests(JwtMockedApiTest):
    def setUp(self) -> None:
        super().setUp()
        self.client = Client()
        ip = patch("apps.core.services.request_context.get_client_ip", return_value=_IP)
        ip.start()
        self.addCleanup(ip.stop)
        throttle = patch.object(AuditSceltaVesteTokenView, "throttle_classes", [])
        throttle.start()
        self.addCleanup(throttle.stop)

        self.utente = MagicMock(id=42, is_active=True)
        self.utente.get_username.return_value = "mario@example.com"
        self.utente.get_session_auth_hash.return_value = _IMPRONTA
        user_cls = patch("apps.core.services.sfida_secondo_fattore.User")
        self.user_cls = user_cls.start()
        self.user_cls.objects.filter.return_value.first.return_value = self.utente
        self.addCleanup(user_cls.stop)

        repo = patch(f"{_MOD}._auth_repo")
        self.repo = repo.start()
        self.repo.list_vesti_della_porta.return_value = [_ALFA, _BETA, _GAMMA]
        self.addCleanup(repo.stop)

        # Il lucchetto e il blocco riletto sotto vogliono il DB: li prova
        # `test_sessione_fine_e_riuso_db`. La password resta quella dell'utente.
        for nome in ("lucchetto_sessioni", "richiedi_credenziale_non_bloccata"):
            p = patch(f"{_AUTH}.{nome}")
            setattr(self, nome, p.start())
            self.addCleanup(p.stop)
        chiudi = patch(f"{_AUTH}.chiudi_accesso_riuscito", return_value=False)
        self.chiudi = chiudi.start()
        self.addCleanup(chiudi.stop)
        emetti = patch(f"{_AUTH}.emetti_refresh_veste", return_value=_refresh_finto())
        self.emetti = emetti.start()
        self.addCleanup(emetti.stop)

    # La pagina da cui si entra (`X-Pagina-Percorso`, P-PERCORSO): conta lei,
    # non il percorso dell'API.
    def _post(self, corpo: dict):
        return self.client.post(
            _URL, corpo, content_type="application/json", HTTP_X_PAGINA_PERCORSO="/rossi/login",
        )

    def _assert_superata(self, resp) -> None:
        self.assertEqual(resp.status_code, 401, resp.content)
        self.assertEqual(resp.json()["error"]["code"], "E_TOTP_SFIDA_NON_VALIDA")
        self.assertNotIn(REFRESH_COOKIE_NAME, resp.cookies)
        self.emetti.assert_not_called()
        self.chiudi.assert_not_called()

    def test_scelta_apre_la_sessione_sulla_veste_scelta(self):
        resp = self._post({"sfida": _sfida(), "identita_id": 8})
        self.assertEqual(resp.status_code, 200, resp.content)
        self.assertEqual(resp.json()["data"], {"access": "access.nuovo"})
        self.assertEqual(resp.cookies[REFRESH_COOKIE_NAME].value, "refresh.nuovo")
        self.assertEqual(self.emetti.call_args.args[1]["id"], 8)
        chiusura = self.chiudi.call_args.kwargs
        self.assertEqual(chiusura["identita_id"], 8)
        self.assertEqual(chiusura["sid"], "sid-nuovo")
        self.assertEqual(chiusura["dettaglio"], {"secondo_fattore": "TOTP"})
        # La porta e l'indirizzo della richiesta: le vesti le decide il DB.
        self.assertEqual(
            self.repo.list_vesti_della_porta.call_args.args,
            (42, "portale", "testserver/rossi/login"),
        )
        self.repo.check_blocco_login.assert_called_once()

    def test_la_sfida_del_codice_non_apre_la_scelta(self):
        self._assert_superata(self._post({"sfida": _sfida(specie=SPECIE_CODICE), "identita_id": 8}))

    def test_sfida_di_un_altra_porta_401(self):
        self._assert_superata(self._post({"sfida": _sfida(porta="shop"), "identita_id": 8}))

    def test_veste_non_fra_quelle_della_porta_401(self):
        self._assert_superata(self._post({"sfida": _sfida(), "identita_id": 99}))

    def test_senza_identita_id_400(self):
        resp = self._post({"sfida": _sfida()})
        self.assertEqual(resp.status_code, 400, resp.content)
        self.assertEqual(resp.json()["error"]["code"], "E_VALIDATION_INPUT")
        self.emetti.assert_not_called()

    def test_blocco_dopo_la_password_ferma_la_scelta(self):
        from django.db import DatabaseError

        self.repo.check_blocco_login.side_effect = DatabaseError("E_CREDENZIALE_BLOCCATA")
        resp = self._post({"sfida": _sfida(), "identita_id": 8})
        self.assertNotEqual(resp.status_code, 200)
        self.emetti.assert_not_called()
        self.chiudi.assert_not_called()

    def test_credenziale_disattivata_401(self):
        self.user_cls.objects.filter.return_value.first.return_value = None
        self._assert_superata(self._post({"sfida": _sfida(), "identita_id": 8}))

    # Scopo: Un reset fra la password e la scelta chiude il login a meta' (B-3).
    def test_password_cambiata_dopo_la_sfida_401(self):
        self.utente.get_session_auth_hash.return_value = "impronta-della-password-nuova"
        self._assert_superata(self._post({"sfida": _sfida(), "identita_id": 8}))

    # Scopo: Come il secondo passo, un secchio suo: col login condiviso chi
    #        ha piu' vesti consumerebbe due accessi per entrare.
    def test_la_scelta_ha_un_contatore_suo(self):
        from apps.core.api.auth_views import PortaleTokenView
        from apps.core.api.secondo_fattore_token_views import AuditSecondoFattoreTokenView
        from apps.core.api.throttling import SceltaVesteRateThrottle

        self.assertEqual(_THROTTLE_DELLA_SCELTA, [SceltaVesteRateThrottle])
        altri = {t.scope for t in PortaleTokenView.throttle_classes}
        altri |= {t.scope for t in AuditSecondoFattoreTokenView.throttle_classes}
        self.assertNotIn(SceltaVesteRateThrottle.scope, altri)


def _corpo(response) -> dict:
    return json.loads(response.content)


# Scopo: La richiesta di una sessione aperta nella veste `identita_id` del tipo
#        `ruolo`, come la vede la view dopo `JwtAuditAuthentication`.
#        `spec=Request`: `handle_post_json` legge `request.data` solo da una
#        DRF Request.
def _request(payload: dict | None = None, *, identita_id: int = 7, ruolo: str = "CLIENTE") -> MagicMock:
    request = MagicMock(spec=Request)
    request.user = User(id=42, username="mario@example.com")
    request.auth = {JWT_CLAIM_IDENTITA_ID: identita_id, JWT_CLAIM_RUOLO_APPLICATIVO: ruolo, JWT_CLAIM_SID: "sid-vecchio"}
    request.data = payload if payload is not None else {}
    request.COOKIES = {}
    request._request = MagicMock()
    request._request.get_host.return_value = "clienti.example.it"
    request._request.path = "/api/v1/auth/veste/"
    request._request.META = {"HTTP_X_PAGINA_PERCORSO": "/rossi/portale/profile"}
    return request


# Host della richiesta e percorso della PAGINA, non dell'API (P-PERCORSO).
_INDIRIZZO_SESSIONE = "clienti.example.it/rossi/portale/profile"


class VesteDiSessioneTests(SimpleTestCase):
    def setUp(self) -> None:
        super().setUp()
        repo = patch(f"{_MOD}._auth_repo")
        self.repo = repo.start()
        self.repo.list_vesti_della_porta.return_value = [_ALFA, _BETA, _GAMMA]
        self.addCleanup(repo.stop)
        for nome in (
            "emetti_refresh_veste", "chiudi_sessione", "session_audit_service", "lucchetto_sessioni",
            "sessione_aperta",
        ):
            p = patch(f"{_MOD}.{nome}")
            setattr(self, nome, p.start())
            self.addCleanup(p.stop)
        self.emetti_refresh_veste.return_value = _refresh_finto()
        self.fine_sessione = datetime(2026, 12, 25, 20, 0, tzinfo=UTC)
        self.sessione_aperta.return_value = self.fine_sessione

    def test_opzioni_tolgono_la_veste_di_sessione(self):
        resp = VesteDiSessioneView().get(_request())
        self.assertEqual(resp.status_code, 200)
        dati = _corpo(resp)["data"]
        self.assertEqual(dati["identita_id"], 7)
        self.assertEqual([v["identita_id"] for v in dati["altre"]], [8, 9])
        self.assertEqual(dati["altre"][1]["ruolo_applicativo"], "FORNITORE_PORTALE")
        # La porta e' quella della veste del token (il portale), con
        # l'indirizzo della richiesta.
        self.assertEqual(
            self.repo.list_vesti_della_porta.call_args.args,
            (42, "portale", _INDIRIZZO_SESSIONE),
        )

    def test_operatore_non_ha_altre_vesti(self):
        self.repo.list_vesti_della_porta.return_value = [
            {"id": 3, "soggetto_ruolo_id": 30, "ruolo_applicativo": "OPERATORE", "denominazione": "Tid"},
        ]
        resp = VesteDiSessioneView().get(_request(identita_id=3, ruolo="OPERATORE"))
        self.assertEqual(_corpo(resp)["data"]["altre"], [])
        self.assertEqual(
            self.repo.list_vesti_della_porta.call_args.args, (42, "admin", _INDIRIZZO_SESSIONE),
        )

    def test_cambio_apre_una_sessione_nuova_e_chiude_la_vecchia(self):
        resp = VesteDiSessioneView().post(_request({"identita_id": 9}))
        self.assertEqual(resp.status_code, 200, resp.content)
        self.assertEqual(_corpo(resp)["data"], {"access": "access.nuovo"})
        self.assertEqual(resp.cookies[REFRESH_COOKIE_NAME].value, "refresh.nuovo")
        self.assertEqual(self.emetti_refresh_veste.call_args.args[1]["id"], 9)
        # D-VS-2: il cambio non chiede la password, e non allunga la sessione.
        self.assertEqual(self.emetti_refresh_veste.call_args.kwargs, {"fine": self.fine_sessione})
        self.lucchetto_sessioni.assert_called_once_with(42)
        # La sessione di prima si chiude (token del sid in blacklist e riga
        # LOGOUT, il BB `chiudi_sessione`), col motivo del cambio.
        self.assertEqual(self.chiudi_sessione.call_args.args, (42, "sid-vecchio"))
        self.assertEqual(self.chiudi_sessione.call_args.kwargs["dettaglio"], {"cambio_veste_a": 9})
        login = self.session_audit_service.record_login.call_args.kwargs
        self.assertEqual((login["jti"], login["dettaglio"]), ("sid-nuovo", {"cambio_veste_da": 7}))

    # Scopo: L'access di una sessione gia' chiusa (logout, un cambio gia'
    #        fatto) non apre una sessione nuova: niente refresh, niente audit.
    def test_cambio_da_una_sessione_chiusa_404(self):
        self.sessione_aperta.return_value = None
        resp = VesteDiSessioneView().post(_request({"identita_id": 9}))
        self.assertEqual(resp.status_code, 404, resp.content)
        self.assertEqual(_corpo(resp)["error"]["code"], "E_SESSIONE_NOT_FOUND")
        self.assertEqual(self.sessione_aperta.call_args.args, (42, "sid-vecchio"))
        self.emetti_refresh_veste.assert_not_called()
        self.chiudi_sessione.assert_not_called()
        self.session_audit_service.record_login.assert_not_called()
        self.assertNotIn(REFRESH_COOKIE_NAME, resp.cookies)

    def test_cambio_sulla_veste_di_sessione_404(self):
        resp = VesteDiSessioneView().post(_request({"identita_id": 7}))
        self.assertEqual(resp.status_code, 404, resp.content)
        self.assertEqual(_corpo(resp)["error"]["code"], "E_VESTE_NON_TROVATA")
        self.emetti_refresh_veste.assert_not_called()
        self.chiudi_sessione.assert_not_called()
        self.assertNotIn(REFRESH_COOKIE_NAME, resp.cookies)

    def test_cambio_senza_identita_id_400(self):
        resp = VesteDiSessioneView().post(_request({}))
        self.assertEqual(resp.status_code, 400, resp.content)
        self.assertEqual(_corpo(resp)["error"]["code"], "E_VALIDATION_INPUT")
        self.chiudi_sessione.assert_not_called()
