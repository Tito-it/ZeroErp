# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: I tool AI dei soggetti leggono col perimetro di chi chiede, come le
#        rotte gemelle (B-16 di brief-be-fe-db-verifica-sicurezza-2026-12):
#        fino al 2026-12-25 non lo passavano, e il default voleva dire «tutti».
# ------------------------------------------------------------
"""
Indice test eseguiti:
1) test_la_ricerca_passa_il_perimetro
2) test_il_dettaglio_passa_il_perimetro
"""
from __future__ import annotations

import unittest
from unittest.mock import MagicMock, patch

from apps.ai_assistant.tools.anagrafiche_tools import CercaSoggettiTool, DettaglioSoggettoTool
from apps.core.services.permissions_resolver import PermissionResolver

_SR_IDS = [501, 502]


class SoggettiToolScopeTests(unittest.TestCase):

    def setUp(self) -> None:
        perimetro = patch.object(PermissionResolver, "get_emittenti_sr_ids", return_value=_SR_IDS)
        perimetro.start()
        self.addCleanup(perimetro.stop)
        servizio = patch("apps.anagrafiche.services.soggetti_service.SoggettiService", autospec=True)
        self.svc = servizio.start().return_value
        self.addCleanup(servizio.stop)

    def test_la_ricerca_passa_il_perimetro(self) -> None:
        self.svc.list_soggetti.return_value = ([], 0)
        CercaSoggettiTool().execute({"search": "rossi"}, MagicMock())
        self.assertEqual(self.svc.list_soggetti.call_args.kwargs["emittente_ids"], _SR_IDS)

    def test_il_dettaglio_passa_il_perimetro(self) -> None:
        self.svc.get_soggetto.return_value = {}
        with patch("apps.core.api.permissions.oggetti_bloccati", return_value=frozenset()), \
             patch("apps.core.api.permissions.cache_permessi_richiesta"):
            DettaglioSoggettoTool().execute({"soggetto_id": "x"}, MagicMock())
        self.assertEqual(self.svc.get_soggetto.call_args.args, ("x", _SR_IDS))
