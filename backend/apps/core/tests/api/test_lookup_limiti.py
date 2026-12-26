# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: I limiti degli autocomplete geografici (comuni, stradario) sono UN
#        contratto, letto dalle ricerche dell'operatore e da quelle del modulo
#        anonimo d'iscrizione (`LOOKUP_*_LIMIT` di `apps.core.api.constants`):
#        oltre il tetto e' un 400 per tutte (api.md §Paginazione), il default
#        e' quello della costante.
# Note: statico, nessun DB: il repository e il service si fingono. Fino al
#       2026-12-08 lo stradario dell'operatore riportava un `limit` troppo alto
#       al tetto in silenzio, quello dell'iscrizione rispondeva 400.
# ------------------------------------------------------------
"""
Indice test eseguiti:
1) test_oltre_il_tetto_e_un_400_per_tutte
2) test_il_default_e_la_costante
"""
from __future__ import annotations

import unittest
from unittest import mock

from rest_framework.request import Request
from rest_framework.test import APIRequestFactory

from apps.anagrafiche.api import views_iscrizione
from apps.core.api import views_lookup
from apps.core.api.constants import LOOKUP_COMUNI_LIMIT, LOOKUP_MAX_LIMIT, LOOKUP_STRADARIO_LIMIT
from apps.core.services.request_context import imposta_misura_di_partenza

# (view, modulo da fingere, nome della classe finta, default atteso)
_VIEW = (
    (views_lookup.LookupComuniView, views_lookup, "LookupRepository", LOOKUP_COMUNI_LIMIT),
    (views_lookup.SearchStradarioView, views_lookup, "LookupRepository", LOOKUP_STRADARIO_LIMIT),
    (views_lookup.SearchStradarioGeneraleView, views_lookup, "LookupRepository", LOOKUP_STRADARIO_LIMIT),
    (views_iscrizione.IscrizioneComuniView, views_iscrizione, "IscrizioneService", LOOKUP_COMUNI_LIMIT),
    (views_iscrizione.IscrizioneStradarioView, views_iscrizione, "IscrizioneService", LOOKUP_STRADARIO_LIMIT),
    (views_iscrizione.IscrizioneStradarioGeneraleView, views_iscrizione, "IscrizioneService", LOOKUP_STRADARIO_LIMIT),
)


def _chiama(view_cls, modulo, finta: str, query: dict[str, str]) -> mock.MagicMock:
    request = Request(APIRequestFactory().get("/x/", {"search": "rom", **query}))
    with mock.patch.object(modulo, finta) as cls, \
            mock.patch.object(views_iscrizione, "indirizzo_della_richiesta", return_value="porta"), \
            mock.patch.object(views_lookup, "pagina_con_totale", return_value={}), \
            mock.patch.object(views_iscrizione, "pagina_con_totale", return_value={}):
        istanza = cls.return_value
        for metodo in ("search_comuni", "comuni"):
            getattr(istanza, metodo).return_value = ([], 0)
        for metodo in ("search_stradario", "search_stradario_generale", "stradario", "stradario_generale"):
            getattr(istanza, metodo).return_value = []
        view_cls().get(request)
        return istanza


class LookupLimitiTests(unittest.TestCase):
    # La misura della lista vince sul default, e sta in una ContextVar che nei
    # test nessun middleware azzera: senza questa riga decide il test di prima.
    def setUp(self) -> None:
        imposta_misura_di_partenza(None)

    def test_oltre_il_tetto_e_un_400_per_tutte(self) -> None:
        for view_cls, modulo, finta, _default in _VIEW:
            with self.subTest(view=view_cls.__name__), self.assertRaises(ValueError) as ctx:
                _chiama(view_cls, modulo, finta, {"limit": str(LOOKUP_MAX_LIMIT + 1)})
            self.assertIn("limit_fuori_limiti", str(ctx.exception))

    def test_il_default_e_la_costante(self) -> None:
        for view_cls, modulo, finta, default in _VIEW:
            with self.subTest(view=view_cls.__name__):
                istanza = _chiama(view_cls, modulo, finta, {})
                chiamate = [c for c in istanza.method_calls if "limit" in c.kwargs]
                self.assertEqual([c.kwargs["limit"] for c in chiamate], [default])
