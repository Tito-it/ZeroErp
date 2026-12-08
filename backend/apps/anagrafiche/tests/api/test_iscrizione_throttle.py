# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il throttle del link dell'iscrizione da se' vale per la sola CONFERMA
#        (POST), non per la verifica (GET), come nelle altre pagine dei link.
# Note: statico, nessun DB. La pagina del link ri-verifica il token dopo ogni
#       conferma fallita: un throttle sul GET contava doppio e, a contatore
#       finito, il 429 della ri-verifica diceva «link non valido» su un link
#       buono.
# ------------------------------------------------------------
"""
Indice test eseguiti:
1) test_la_conferma_e_frenata
2) test_la_verifica_non_consuma_il_contatore_delle_conferme
"""
from __future__ import annotations

import unittest

from rest_framework.test import APIRequestFactory

from apps.anagrafiche.api.views_iscrizione import IscrizioneTokenView
from apps.core.api.throttling import ConfermaTokenRateThrottle


def _throttles(metodo: str) -> list[type]:
    view = IscrizioneTokenView()
    view.request = getattr(APIRequestFactory(), metodo)("/api/v1/auth/iscrizione/x/")
    return [type(t) for t in view.get_throttles()]


class IscrizioneTokenThrottleTests(unittest.TestCase):
    def test_la_conferma_e_frenata(self) -> None:
        self.assertIn(ConfermaTokenRateThrottle, _throttles("post"))

    def test_la_verifica_non_consuma_il_contatore_delle_conferme(self) -> None:
        self.assertNotIn(ConfermaTokenRateThrottle, _throttles("get"))
