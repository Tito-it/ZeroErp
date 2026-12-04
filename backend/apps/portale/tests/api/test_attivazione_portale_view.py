# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test unitari delle view del portale: il cablaggio delle view di
#        attivazione sulla porta PORTALE (il comportamento e' del BB
#        invito_veste, test_invito_veste) e ProfileActivateShopView, spenta.
#        Mock DB.
#        Compatibile CI.
# ------------------------------------------------------------

"""
Indice test eseguiti:
1)  CablaggioTests.test_view_sulla_porta_portale
2)  ProfileActivateShopTests.test_risponde_registrazione_chiusa — 501, nessuna lettura del DB
"""

import json
from unittest import TestCase
from unittest.mock import patch

from django.contrib.auth.models import User
from django.test import RequestFactory


class CablaggioTests(TestCase):

    # Scopo: Le view pubbliche del portale sono il BB sulla porta PORTALE: il
    # comportamento (forma, conferma, veste accesa) si prova una volta in
    # apps/core/tests/services/test_invito_veste.py.
    def test_view_sulla_porta_portale(self):
        from apps.core.services.invito_veste import PORTA_PORTALE
        from apps.portale.api.views import (
            AttivazionePortaleValidateView,
            AttivazionePortaleView,
        )

        self.assertIs(AttivazionePortaleValidateView.porta, PORTA_PORTALE)
        self.assertIs(AttivazionePortaleView.porta, PORTA_PORTALE)


class ProfileActivateShopTests(TestCase):
    """activate-shop e' SPENTO dal 2026-12-04 (brief-db-accessi-area-clienti
    §5.10.5 punto 7, D-VC-7 b): creava una veste SHOP_CUSTOMER, tipo ritirato.
    Risponde «registrazione chiusa» a chiunque, senza leggere il DB."""

    # Scopo: 501 `E_SHOP_NON_DISPONIBILE`, per ogni utente e senza toccare il
    #        DB (nessuna veste nasce o si riaccende).
    @patch("django.db.connection.cursor")
    def test_risponde_registrazione_chiusa(self, mock_cursor):
        from apps.portale.api.views import ProfileActivateShopView
        request = RequestFactory().post(
            "/api/v1/portale/profile/activate-shop/",
            data=b"{}",
            content_type="application/json",
        )
        request.user = User(id=42)
        response = ProfileActivateShopView().post(request)
        self.assertEqual(response.status_code, 501)
        body = json.loads(response.content)
        self.assertEqual(body["error"]["code"], "E_SHOP_NON_DISPONIBILE")
        mock_cursor.assert_not_called()
