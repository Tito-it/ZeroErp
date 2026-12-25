# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il link dell'iscrizione da se' ha due limiti coi contatori separati:
#        la CONFERMA e la VERIFICA, piu' larga. E il token non sta nel percorso.
# Note: statico, nessun DB. La pagina del link ri-verifica il token dopo ogni
#       conferma fallita: con un contatore solo ogni conferma contava doppio.
# ------------------------------------------------------------
"""
Indice test eseguiti:
1) test_la_conferma_e_frenata
2) test_la_verifica_non_consuma_il_contatore_delle_conferme
3) test_la_verifica_regge_tutte_le_conferme_ammesse
4) test_nessuna_rotta_anonima_porta_un_token_nel_percorso
"""
from __future__ import annotations

import unittest

from django.urls import get_resolver

from apps.anagrafiche.api.views_iscrizione import IscrizioneConfermaView, IscrizioneLinkView
from apps.core.api.throttling import ConfermaTokenRateThrottle, VerificaLinkIscrizioneRateThrottle


# Scopo: I percorsi di tutte le rotte, annidate comprese.
def _percorsi(resolver, prefisso: str = "") -> list[str]:
    out: list[str] = []
    for p in resolver.url_patterns:
        percorso = prefisso + str(p.pattern)
        out.extend(_percorsi(p, percorso) if hasattr(p, "url_patterns") else [percorso])
    return out


class IscrizioneTokenThrottleTests(unittest.TestCase):
    def test_la_conferma_e_frenata(self) -> None:
        self.assertEqual([ConfermaTokenRateThrottle], IscrizioneConfermaView.throttle_classes)

    def test_la_verifica_non_consuma_il_contatore_delle_conferme(self) -> None:
        self.assertEqual([VerificaLinkIscrizioneRateThrottle], IscrizioneLinkView.throttle_classes)
        self.assertNotEqual(VerificaLinkIscrizioneRateThrottle.scope, ConfermaTokenRateThrottle.scope)

    # Scopo: L'apertura piu' una ri-verifica per ogni conferma ammessa devono
    #        stare nel limite, sulla stessa finestra.
    def test_la_verifica_regge_tutte_le_conferme_ammesse(self) -> None:
        verifica, conferma = VerificaLinkIscrizioneRateThrottle(), ConfermaTokenRateThrottle()
        self.assertEqual(verifica.duration, conferma.duration)
        self.assertGreater(verifica.num_requests, conferma.num_requests + 1)

    # ⛔ Il percorso finisce nei log (applicazione, `dbops.request_log`, server
    #    web): un token li' resta leggibile finche' il link vale (B-9).
    def test_nessuna_rotta_anonima_porta_un_token_nel_percorso(self) -> None:
        percorsi = _percorsi(get_resolver())
        self.assertGreater(len(percorsi), 100)
        self.assertEqual([p for p in percorsi if "token>" in p], [])
