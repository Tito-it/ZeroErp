# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: L'interruttore `uscite_dal_lotto` della lista fatture e del suo export
#        (D-RF-10, brief-db-be-residui-fattura-numerata §2.2): che cosa la view
#        legge, a chi lo passa, e il conteggio nella risposta. La condizione
#        sul database vero la prova `tests/db/test_recupero_numeri_db.py`.
#
# Indice test:
#   1. test_di_norma_nascoste_e_contate: gli stessi filtri a lista e conteggio
#   2. test_acceso_le_mostra_e_non_conta
#   3. test_un_valore_illeggibile_e_un_400
#   4. test_l_export_segue_la_lista_e_lo_dichiara_solo_acceso
# ------------------------------------------------------------
from __future__ import annotations

from typing import Any, cast
from unittest.mock import patch

from django.http import HttpResponse
from django.test import SimpleTestCase
from rest_framework.request import Request
from rest_framework.test import APIRequestFactory

from apps.vendite.api import fatture_views as fv
from apps.vendite.services import vendite_service


# Scopo: una `Request` DRF, come la vede la view.
def _get(query: str = "") -> Request:
    return Request(APIRequestFactory().get(f"/x/{query}"))


class FattureUsciteDalLottoTests(SimpleTestCase):
    def setUp(self) -> None:
        self._sostituisci(fv, "get_scope_user_id", return_value=7)
        self.lista = self._sostituisci(fv, "list_fatture_rows", return_value=([], 0))
        repo = self._sostituisci(vendite_service, "FattureRepository", autospec=True)
        self.conta = repo.return_value.count_uscite_dal_lotto
        self.conta.return_value = 3

    def _sostituisci(self, modulo, nome: str, **opzioni):
        sostituto = patch.object(modulo, nome, **opzioni)
        self.addCleanup(sostituto.stop)
        return sostituto.start()

    def _dati(self, query: str = "") -> dict[str, Any]:
        with patch.object(fv, "success_response", side_effect=lambda dati: dati):
            # `success_response` sostituito: la view rende i dati nudi.
            return cast(dict[str, Any], fv.ApiFattureList().get(_get(query)))

    # 1.
    def test_di_norma_nascoste_e_contate(self) -> None:
        dati = self._dati("?natura_doc_codice=FATTURA&billing_account_id=12&search=rossi")
        self.assertEqual(dati["uscite_dal_lotto_count"], 3)
        self.assertEqual((dati["count"], dati["results"]), (0, []))
        lista = self.lista.call_args.kwargs
        self.assertIs(lista["includi_uscite_dal_lotto"], False)
        pagina = {"limit", "offset", "order_by", "order_dir", "includi_uscite_dal_lotto"}
        self.assertEqual(
            self.conta.call_args.kwargs, {k: v for k, v in lista.items() if k not in pagina})

    # 2.
    def test_acceso_le_mostra_e_non_conta(self) -> None:
        dati = self._dati("?uscite_dal_lotto=true")
        self.assertIs(self.lista.call_args.kwargs["includi_uscite_dal_lotto"], True)
        self.assertEqual(dati["uscite_dal_lotto_count"], 0)
        self.conta.assert_not_called()

    # 3.
    def test_un_valore_illeggibile_e_un_400(self) -> None:
        with self.assertRaises(ValueError):
            self._dati("?uscite_dal_lotto=forse")
        self.lista.assert_not_called()

    # 4.
    def test_l_export_segue_la_lista_e_lo_dichiara_solo_acceso(self) -> None:
        for query, incluse, dichiarato in (
            ("?formato=csv", False, {}),
            ("?formato=csv&uscite_dal_lotto=true", True, {"uscite_dal_lotto": "True"}),
        ):
            with self.subTest(query), patch.object(
                fv, "build_export_response", return_value=HttpResponse(),
            ) as file:
                fv.ApiFattureExportView().get(_get(query))
                self.assertIs(
                    self.lista.call_args.kwargs["includi_uscite_dal_lotto"], incluse)
                self.assertEqual(file.call_args.kwargs["filtri_applicati"], dichiarato)
