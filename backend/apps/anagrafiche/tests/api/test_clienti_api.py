# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test API endpoints clienti (PATCH update).
#        Mock del service e JWT auth, nessun accesso DB (compatibilita CI).
# ------------------------------------------------------------

"""
Indice test eseguiti:
 1) test_patch_cliente_ok — PATCH aggiorna campi editabili
 2) test_patch_cliente_not_found — PATCH cliente inesistente
 3) test_get_clienti_propaga_scope_emittente — GET risolve scope via PermissionResolver
 4) test_form_defaults_tipo_garanzia_proposto — GET form-defaults: la rotta (prima del
    dettaglio per id) e l'envelope coi valori del service (2026-12-01)
 5) test_reseller_lookup_envelope_results — GET …/reseller/lookup/: l'envelope dei lookup
    (`{"results": [...]}`), dal service col cliente del percorso (2026-12-19)
 6) test_reseller_post_passa_il_corpo_al_service — POST …/reseller/: corpo e cliente al
    service, la risposta col numero dei billing account scritti
 7) test_reseller_post_errore_del_service — il rifiuto del verbo esce nell'envelope d'errore
 8) test_reseller_post_chiede_modifica — la POST del reseller chiede `change` sul cliente,
    come il PATCH, non `add` (/verifica 2026-12-19); il picker chiede `view`
 9) test_altre_forniture_envelope_e_soggetto_obbligatorio — GET altre-forniture: collezione
    intera; senza soggetto, o con un uuid non valido, 400 (2026-12-27)
"""

import json
from unittest.mock import Mock, patch

from django.core.cache import cache
from django.test import Client
from apps.core.tests._helpers.jwt_mock import JwtMockedApiTest

from apps.core.services.service_errors import ServiceError

_AUTH = "rest_framework_simplejwt.authentication.JWTAuthentication.authenticate"
_SVC = "apps.anagrafiche.api.views_clienti.ClientiService"
_PERM = "apps.anagrafiche.api.views_clienti.PermissionResolver"


class TestClientiPatchApi(JwtMockedApiTest):
    """Test endpoint PATCH clienti."""
    come_super_admin = True

    def setUp(self) -> None:
        super().setUp()
        self.client = Client()
        # ⚠️ La cache del throttle e' CONDIVISA da tutta la suite: senza
        #    questa riga il budget consumato dai test che girano prima
        #    arriva qui, e le richieste rispondono 429 invece del loro
        #    codice. Il difetto non e' del test che fallisce — e' di quello
        #    che non pulisce, e si vede solo in suite completa.
        cache.clear()

    @patch(_AUTH, return_value=(Mock(), None))
    @patch(_SVC)
    def test_patch_cliente_ok(self, mock_svc_cls, _auth):
        """PATCH /anagrafiche/clienti/{id}/ — aggiorna campi editabili."""
        mock_svc_cls.return_value.update_cliente.return_value = {"updated": True}
        resp = self.client.patch(
            "/api/v1/anagrafiche/clienti/1/",
            data=json.dumps({"modalita_pagamento_id": 5, "garanzia_tipo": "F"}),
            content_type="application/json",
        )
        self.assertEqual(resp.status_code, 200)
        body = resp.json()
        self.assertTrue(body["data"]["updated"])

    @patch(_AUTH, return_value=(Mock(), None))
    @patch(_PERM)
    @patch(_SVC)
    def test_get_clienti_propaga_scope_emittente(
        self, mock_svc_cls, mock_perm, _auth,
    ):
        """GET /anagrafiche/clienti/ risolve emittente_ids via
        PermissionResolver e lo passa al service (refactor BE-3.5)."""
        mock_perm.get_emittenti_sr_ids.return_value = [11, 22]
        mock_svc_cls.return_value.list_clienti.return_value = ([], 0)
        resp = self.client.get("/api/v1/anagrafiche/clienti/")
        self.assertEqual(resp.status_code, 200)
        # Lo scope risolto dal PermissionResolver deve arrivare al service
        kwargs = mock_svc_cls.return_value.list_clienti.call_args.kwargs
        self.assertEqual(kwargs["emittente_ids"], [11, 22])

    @patch(_AUTH, return_value=(Mock(), None))
    @patch(_SVC)
    def test_form_defaults_tipo_garanzia_proposto(self, mock_svc_cls, _auth):
        """GET /anagrafiche/clienti/form-defaults/ — i valori proposti, dal service."""
        mock_svc_cls.return_value.form_defaults.return_value = {"garanzia_tipo": "F"}
        resp = self.client.get("/api/v1/anagrafiche/clienti/form-defaults/")
        self.assertEqual(resp.status_code, 200)
        self.assertEqual(resp.json()["data"], {"garanzia_tipo": "F"})
        mock_svc_cls.return_value.get_cliente.assert_not_called()

    @patch(_AUTH, return_value=(Mock(), None))
    @patch(_SVC)
    def test_altre_forniture_envelope_e_soggetto_obbligatorio(self, mock_svc_cls, _auth):
        """GET /anagrafiche/clienti/altre-forniture/ — la collezione, e il soggetto richiesto."""
        url = "/api/v1/anagrafiche/clienti/altre-forniture/"
        soggetto = "7b1f0c1e-3c55-4a8e-9a55-0a4c5a1d2e3f"
        righe = [{"cliente_id": 7, "utility_descrizione": "Gas"}]
        leggi = mock_svc_cls.return_value.list_altre_forniture
        leggi.return_value = righe
        resp = self.client.get(url, {"soggetto_id": soggetto})
        self.assertEqual(resp.status_code, 200)
        self.assertEqual(resp.json()["data"], {"count": 1, "results": righe})
        leggi.assert_called_once_with(soggetto)
        for parametri in ({}, {"soggetto_id": ""}, {"soggetto_id": "abc"}):
            with self.subTest(parametri=parametri):
                self.assertEqual(self.client.get(url, parametri).status_code, 400)
        leggi.assert_called_once()

    @patch(_AUTH, return_value=(Mock(), None))
    @patch(_SVC)
    def test_patch_cliente_not_found(self, mock_svc_cls, _auth):
        """PATCH cliente inesistente → errore."""
        mock_svc_cls.return_value.update_cliente.side_effect = ServiceError(
            code="E_ANAG_NOT_FOUND", message="Cliente non trovato.",
        )
        resp = self.client.patch(
            "/api/v1/anagrafiche/clienti/999/",
            data=json.dumps({"modalita_pagamento_id": 5}),
            content_type="application/json",
        )
        self.assertIn(resp.status_code, (400, 404, 422))
        body = resp.json()
        self.assertEqual(body["error"]["code"], "E_ANAG_NOT_FOUND")

    @patch(_AUTH, return_value=(Mock(), None))
    @patch(_SVC)
    def test_reseller_lookup_envelope_results(self, mock_svc_cls, _auth):
        """GET /anagrafiche/clienti/{id}/reseller/lookup/ — `{"results": [...]}`."""
        righe = [{"id": 5, "codice": "RES-0000001", "descrizione": "Rivenditore"}]
        mock_svc_cls.return_value.lookup_resellers.return_value = righe
        resp = self.client.get("/api/v1/anagrafiche/clienti/7/reseller/lookup/")
        self.assertEqual(resp.status_code, 200)
        self.assertEqual(resp.json()["data"], {"results": righe})
        mock_svc_cls.return_value.lookup_resellers.assert_called_once_with(7)

    @patch(_AUTH, return_value=(Mock(), None))
    @patch(_SVC)
    def test_reseller_post_passa_il_corpo_al_service(self, mock_svc_cls, _auth):
        """POST /anagrafiche/clienti/{id}/reseller/ — il verbo dal service."""
        mock_svc_cls.return_value.assegna_reseller.return_value = {"billing_account_aggiornati": 2}
        resp = self.client.post(
            "/api/v1/anagrafiche/clienti/7/reseller/",
            data=json.dumps({"reseller_id": 5}),
            content_type="application/json",
            HTTP_IDEMPOTENCY_KEY="reseller-test-1",
        )
        self.assertEqual(resp.status_code, 200)
        self.assertEqual(resp.json()["data"], {"billing_account_aggiornati": 2})
        mock_svc_cls.return_value.assegna_reseller.assert_called_once_with(7, {"reseller_id": 5})

    @patch(_AUTH, return_value=(Mock(), None))
    @patch(_SVC)
    def test_reseller_post_errore_del_service(self, mock_svc_cls, _auth):
        """Il rifiuto del verbo (qui il cliente con documenti) esce col suo codice."""
        mock_svc_cls.return_value.assegna_reseller.side_effect = ServiceError(
            code="E_BA_RESELLER_CON_STORIA", message="Il cliente ha gia' documenti.",
        )
        resp = self.client.post(
            "/api/v1/anagrafiche/clienti/7/reseller/",
            data=json.dumps({"reseller_id": 5}),
            content_type="application/json",
            HTTP_IDEMPOTENCY_KEY="reseller-test-2",
        )
        self.assertEqual(resp.status_code, 409)
        self.assertEqual(resp.json()["error"]["code"], "E_BA_RESELLER_CON_STORIA")


class TestClientiResellerPermesso(JwtMockedApiTest):
    """Il permesso che il reseller del cliente chiede (senza richiesta HTTP)."""

    def test_reseller_post_chiede_modifica(self):
        from apps.anagrafiche.api.views_clienti import (
            ClientiDetailView,
            ClientiResellerLookupView,
            ClientiResellerView,
        )
        from apps.core.api.permissions import ZeroERPPermission

        self.assertEqual(ClientiResellerView.model_permission, ClientiDetailView.model_permission)
        self.assertEqual(
            ZeroERPPermission.tipo_accesso(ClientiResellerView, method="POST"),
            ZeroERPPermission.tipo_accesso(ClientiDetailView, method="PATCH"),
        )
        self.assertEqual(ZeroERPPermission.tipo_accesso(ClientiResellerView, method="POST"), "change")
        self.assertEqual(ZeroERPPermission.tipo_accesso(ClientiResellerLookupView, method="GET"), "view")
