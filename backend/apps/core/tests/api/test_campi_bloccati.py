# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il permesso di colonna `BLOCCATO` vale sul dato (D-VS-4 di
#        brief-be-fe-db-verifica-sicurezza-2026-12): la base view registra la
#        lettura e `success_response` toglie il campo dalle righe.
# Note: Senza DB: la lettura e' finta. La query sul DB vero e' in
#       `core/tests/db/test_campi_bloccati_db.py`.
# ------------------------------------------------------------
"""
Indice test eseguiti:
1) test_il_campo_non_parte — nella pagina `{count, results}`
2) test_il_campo_non_parte_dalla_lista_nuda
3) test_le_righe_di_chi_chiama_non_cambiano
4) test_senza_righe_non_si_legge — un dettaglio non paga la query
5) test_una_view_senza_lista_non_registra_niente
6) test_non_si_ordina_per_un_campo_bloccato — l'ordine direbbe il valore (B-30)
7) test_l_ordinamento_ammesso_legge_i_campi_una_volta
"""
from __future__ import annotations

import json
from typing import Any
from unittest.mock import patch

from rest_framework.test import APIRequestFactory, force_authenticate

from apps.core.api.base_views import AdminAPIView
from apps.core.api.success_responses import success_response
from apps.core.services.request_context import set_request_context
from apps.core.tests._helpers.jwt_mock import JwtMockedApiTest
from apps.core.tests._helpers.operatore_di_prova import operatore_di_prova

_RIGA = {"id": 1, "nome": "Rossi", "iban": "IT60X"}


class CampiBloccatiTests(JwtMockedApiTest):

    def setUp(self) -> None:
        super().setUp()
        set_request_context(request_id=None, idempotency_key=None)
        self.addCleanup(set_request_context, request_id=None, idempotency_key=None)
        self.mock_campi_bloccati.return_value = frozenset({"iban"})

    def _chiama(
        self, dati: Any, lista: str | None = "anagrafiche.prova", *, query: str = "",
    ) -> Any:
        class _Vista(AdminAPIView):
            authentication_classes: list[Any] = []
            permission_classes: list[Any] = []
            lista_codice = lista

            def get(self, request):
                return success_response(dati)

        richiesta = APIRequestFactory().get(f"/{query}")
        force_authenticate(richiesta, user=operatore_di_prova())
        with patch(
            "apps.core.services.ordinamento_di_partenza.PermissionResolver.get_emittente_for_user",
            return_value=1,
        ):
            return json.loads(_Vista.as_view()(richiesta).content)["data"]

    def test_il_campo_non_parte(self) -> None:
        self.assertEqual(
            self._chiama({"count": 1, "results": [_RIGA], "stati": []}),
            {"count": 1, "results": [{"id": 1, "nome": "Rossi"}], "stati": []},
        )

    def test_il_campo_non_parte_dalla_lista_nuda(self) -> None:
        self.assertEqual(self._chiama([_RIGA]), [{"id": 1, "nome": "Rossi"}])

    def test_le_righe_di_chi_chiama_non_cambiano(self) -> None:
        righe = [dict(_RIGA)]
        self._chiama({"count": 1, "results": righe})
        self.assertEqual(righe, [_RIGA])

    def test_senza_righe_non_si_legge(self) -> None:
        self.assertEqual(self._chiama(_RIGA), _RIGA)
        self._chiama({"count": 0, "results": []})
        self.mock_campi_bloccati.assert_not_called()

    def test_una_view_senza_lista_non_registra_niente(self) -> None:
        self.assertEqual(self._chiama([_RIGA], lista=None), [_RIGA])

    def test_non_si_ordina_per_un_campo_bloccato(self) -> None:
        with self.assertRaises(ValueError) as ctx:
            self._chiama([_RIGA], query="?order_by=iban&order_dir=desc")
        self.assertEqual(str(ctx.exception), "order_by_invalid")

    def test_l_ordinamento_ammesso_legge_i_campi_una_volta(self) -> None:
        self.assertEqual(self._chiama([_RIGA], query="?order_by=nome"), [{"id": 1, "nome": "Rossi"}])
        self.mock_campi_bloccati.assert_called_once_with("anagrafiche.prova")
