# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le regole d'ingresso del BB `build_lista_figlia_views` (porta scelta
#        con `base` e padre composto, 2026-12-14, R-C1): cio' che non torna
#        fallisce all'import, non alla prima richiesta.
# ------------------------------------------------------------
"""Indice test.

1. test_porta_di_dominio_vuole_area_e_permesso
2. test_porta_admin_rifiuta_cio_che_vale_solo_sul_dominio
3. test_url_kwarg_vuoto
4. test_porta_admin_costruisce_sulla_base_chiesta
     (l'ordine del padre composto lo prova `test_definizioni_liste_api`)
"""

from __future__ import annotations

from unittest import TestCase
from unittest.mock import Mock

from apps.core.api.base_views import AdminAPIView
from apps.ui.api.lista_figlia_views import build_lista_figlia_views


def _costruisci(**kw):
    base = {
        "schema_prefix": "Prova", "operation_id": "prova_lista",
        "url_kwarg": "padre_id", "pagina_call": Mock(return_value=([], 0)),
        "colonne_ordinabili": ("codice",),
    }
    return build_lista_figlia_views(**{**base, **kw})


class TestListaFigliaViewsRegole(TestCase):

    def test_porta_di_dominio_vuole_area_e_permesso(self) -> None:
        with self.assertRaises(TypeError):
            _costruisci()
        with self.assertRaises(TypeError):
            _costruisci(area_funzionale="CATALOGO")

    def test_porta_admin_rifiuta_cio_che_vale_solo_sul_dominio(self) -> None:
        for extra in (
            {"area_funzionale": "CATALOGO"},
            {"model_permission": ("catalogo", "articolo")},
            {"lista_emittente_param": "emittente_fiscale_id"},
        ):
            with self.subTest(extra=extra), self.assertRaises(TypeError):
                _costruisci(base=AdminAPIView, **extra)

    def test_url_kwarg_vuoto(self) -> None:
        with self.assertRaises(TypeError):
            _costruisci(base=AdminAPIView, url_kwarg=())

    def test_porta_admin_costruisce_sulla_base_chiesta(self) -> None:
        lista, export = _costruisci(base=AdminAPIView, url_kwarg=("a_id", "b_id"))
        self.assertTrue(issubclass(lista, AdminAPIView))
        self.assertTrue(issubclass(export, AdminAPIView))
