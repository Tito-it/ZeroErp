# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: I filtri del lookup soggetti-ruoli (`con_ruolo`, `solo_utilizzabili`)
#        arrivano dalla query al service, e un valore non riconosciuto e' un
#        400, non un filtro spento in silenzio.
# Note: ⚠️ La regola la provano i test sul DATABASE VERO
#       (`tests/db/test_lookup_soggetti_ruoli_utilizzabili_db.py`,
#       `..._con_ruolo_db.py`) sul repository; qui si prova il TRASPORTO. Una
#       view che non passasse `solo_utilizzabili` farebbe proporre al picker
#       del vettore e del PSP i ruoli spenti (D-BE-1,
#       brief-db-revisione-anagrafiche §28.6 (1)), coi test del repository e
#       dello spec FE verdi.
#       Mock del service e JWT auth, nessun accesso DB (compatibilita' CI).
# ------------------------------------------------------------

"""
Indice test eseguiti:
 1) test_senza_filtri_spenti — assenti: tutti e due False
 2) test_solo_utilizzabili_arriva_al_service — col tipo di ruolo del vettore
 3) test_con_ruolo_arriva_al_service — senza accendere `solo_utilizzabili`
 4) test_solo_utilizzabili_non_riconosciuto_400 — `E_VALIDATION_INPUT`, service non chiamato
"""

from unittest.mock import Mock, patch

from django.core.cache import cache
from django.test import Client

from apps.core.tests._helpers.jwt_mock import JwtMockedApiTest

_AUTH = "rest_framework_simplejwt.authentication.JWTAuthentication.authenticate"
_SVC = "apps.anagrafiche.api.views_soggetti.SoggettiService"
_PERM = "apps.anagrafiche.api.views_soggetti.PermissionResolver"
_URL = "/api/v1/anagrafiche/soggetti-ruoli/lookup/"
_VUOTO = {"results": [], "total_count": 0, "limit": 20}


@patch(_AUTH, return_value=(Mock(), None))
@patch(_PERM)
@patch(_SVC)
class TestLookupRuoliFiltriApi(JwtMockedApiTest):
    come_super_admin = True

    def setUp(self) -> None:
        super().setUp()
        self.client = Client()
        # Cache del throttle condivisa dalla suite (vedi test_clienti_api).
        cache.clear()

    # Scopo: la GET col service finto; restituisce risposta e kwargs del service.
    def _get(self, mock_svc_cls, mock_perm, query: str):
        mock_perm.get_emittenti_sr_ids.return_value = [11]
        mock_svc_cls.return_value.search_ruoli_lookup.return_value = _VUOTO
        resp = self.client.get(f"{_URL}?{query}")
        chiamata = mock_svc_cls.return_value.search_ruoli_lookup.call_args
        return resp, (chiamata.kwargs if chiamata else None)

    # 1. Assenti: nessun filtro.
    def test_senza_filtri_spenti(self, mock_svc_cls, mock_perm, _auth):
        resp, kwargs = self._get(mock_svc_cls, mock_perm, "q=rossi")
        self.assertEqual(resp.status_code, 200)
        self.assertIs(kwargs["con_ruolo"], False)
        self.assertIs(kwargs["solo_utilizzabili"], False)

    # 2. Il picker del vettore: tipo VT e solo utilizzabili, tutti e due al service.
    def test_solo_utilizzabili_arriva_al_service(self, mock_svc_cls, mock_perm, _auth):
        resp, kwargs = self._get(
            mock_svc_cls, mock_perm, "q=rossi&tipo_ruolo=VT&solo_utilizzabili=true",
        )
        self.assertEqual(resp.status_code, 200)
        self.assertIs(kwargs["solo_utilizzabili"], True)
        self.assertEqual(kwargs["tipo_ruolo"], "VT")
        self.assertIs(kwargs["con_ruolo"], False)
        self.assertEqual(kwargs["emittente_ids"], [11])

    # 3. `con_ruolo` da solo non accende `solo_utilizzabili`.
    def test_con_ruolo_arriva_al_service(self, mock_svc_cls, mock_perm, _auth):
        resp, kwargs = self._get(mock_svc_cls, mock_perm, "q=rossi&con_ruolo=true")
        self.assertEqual(resp.status_code, 200)
        self.assertIs(kwargs["con_ruolo"], True)
        self.assertIs(kwargs["solo_utilizzabili"], False)

    # 4. Un valore non riconosciuto e' un 400: non si legge come «assente».
    def test_solo_utilizzabili_non_riconosciuto_400(self, mock_svc_cls, mock_perm, _auth):
        resp, kwargs = self._get(mock_svc_cls, mock_perm, "q=rossi&solo_utilizzabili=forse")
        self.assertEqual(resp.status_code, 400)
        self.assertEqual(resp.json()["error"]["code"], "E_VALIDATION_INPUT")
        self.assertIsNone(kwargs)
