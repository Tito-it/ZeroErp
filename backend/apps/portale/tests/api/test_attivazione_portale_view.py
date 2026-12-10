# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test unitari delle view del portale: il cablaggio delle view di
#        attivazione sulla porta PORTALE (il comportamento e' del BB
#        invito_veste, test_invito_veste). Nessun DB.
#        Compatibile CI.
# ------------------------------------------------------------

"""
Indice test eseguiti:
1)  CablaggioTests.test_view_sulla_porta_portale
"""

from unittest import TestCase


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
