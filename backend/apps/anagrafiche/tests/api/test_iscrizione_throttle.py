# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il link dell'iscrizione da se' ha due limiti coi contatori separati:
#        la CONFERMA (POST) e la VERIFICA (GET), piu' larga.
# Note: statico, nessun DB. La pagina del link ri-verifica il token dopo ogni
#       conferma fallita: con un contatore solo ogni conferma contava doppio.
# ------------------------------------------------------------
"""
Indice test eseguiti:
1) test_la_conferma_e_frenata
2) test_la_verifica_non_consuma_il_contatore_delle_conferme
3) test_anche_head_e_una_verifica — HEAD esegue il GET: stesso limite
4) test_la_verifica_regge_tutte_le_conferme_ammesse
"""
from __future__ import annotations

import unittest

from rest_framework.test import APIRequestFactory

from apps.anagrafiche.api.views_iscrizione import IscrizioneTokenView
from apps.core.api.throttling import ConfermaTokenRateThrottle, VerificaLinkIscrizioneRateThrottle


def _throttles(metodo: str) -> list[type]:
    view = IscrizioneTokenView()
    view.request = getattr(APIRequestFactory(), metodo)("/api/v1/auth/iscrizione/x/")
    return [type(t) for t in view.get_throttles()]


class IscrizioneTokenThrottleTests(unittest.TestCase):
    def test_la_conferma_e_frenata(self) -> None:
        self.assertIn(ConfermaTokenRateThrottle, _throttles("post"))

    def test_la_verifica_non_consuma_il_contatore_delle_conferme(self) -> None:
        self.assertEqual([VerificaLinkIscrizioneRateThrottle], _throttles("get"))
        self.assertNotEqual(VerificaLinkIscrizioneRateThrottle.scope, ConfermaTokenRateThrottle.scope)

    def test_anche_head_e_una_verifica(self) -> None:
        self.assertEqual([VerificaLinkIscrizioneRateThrottle], _throttles("head"))

    # Scopo: L'apertura piu' una ri-verifica per ogni conferma ammessa devono
    #        stare nel limite, sulla stessa finestra.
    def test_la_verifica_regge_tutte_le_conferme_ammesse(self) -> None:
        verifica, conferma = VerificaLinkIscrizioneRateThrottle(), ConfermaTokenRateThrottle()
        self.assertEqual(verifica.duration, conferma.duration)
        self.assertGreater(verifica.num_requests, conferma.num_requests + 1)
