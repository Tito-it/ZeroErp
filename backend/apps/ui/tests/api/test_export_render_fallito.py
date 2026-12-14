# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il render che fallisce, nella coda dell'export (`build_export_response`),
#        esce col codice dell'export: `E_UI_EXPORT_FAILED`, 500 (classe TECNICO).
#
# ⭐ Il difetto che pinna (R-C di brief-db-codici-errore-doppioni-e-orfani,
#    2026-12-14): `api.md` §Export liste prometteva `E_UI_EXPORT_FAILED`, ma
#    nessun punto lo sollevava, e un render rotto usciva col 500 generico del
#    middleware, senza dire che era l'export.
# ⚠️ Un `ServiceError` del renderer (formato, limite) NON si traduce: esce col
#    suo codice, che dice all'operatore che cosa cambiare.
# ------------------------------------------------------------

"""Indice test eseguiti:
 1) test_render_che_fallisce_esce_col_codice_dell_export — codice, 500, causa
 2) test_service_error_del_renderer_passa_col_suo_codice — nessuna traduzione
 3) test_render_che_fallisce_lascia_il_traceback_nel_log — ERROR del middleware, testo non a video
"""

from unittest.mock import Mock, patch

from django.test import SimpleTestCase, override_settings

from apps.core.api.error_responses import exception_to_error_response
from apps.core.services.error_policies import ErrorPolicyRegistry
from apps.core.services.service_errors import ServiceError
from apps.ui.api.export_helpers import build_export_response

_LISTA = "anagrafiche.clienti"


def _request() -> Mock:
    req = Mock()
    req.query_params = {}
    return req


@patch("apps.ui.api.export_helpers.ListaExportService")
@patch("apps.ui.api.export_helpers.UiRepository", autospec=True)
@patch("apps.ui.api.export_helpers.UiService")
class TestExportRenderFallito(SimpleTestCase):

    # Scopo: un'eccezione qualunque del render diventa E_UI_EXPORT_FAILED, con
    #        la causa nel `detail` e nella catena (`__cause__`), e la policy
    #        del codice risponde 500.
    def test_render_che_fallisce_esce_col_codice_dell_export(
        self, mock_ui_svc, _ui_repo, mock_render_cls,
    ) -> None:
        mock_ui_svc.return_value.get_lista_config.return_value = {"colonne": []}
        mock_render_cls.select_colonne_visibili_da_config.return_value = []
        guasto = RuntimeError("cella non serializzabile")
        mock_render_cls.return_value.render.side_effect = guasto

        with self.assertRaises(ServiceError) as ctx:
            build_export_response(
                _request(), lista_codice=_LISTA, results=[], total=0,
                filtri_applicati=None, fmt="xlsx",
            )

        self.assertEqual(ctx.exception.code, "E_UI_EXPORT_FAILED")
        self.assertIn("RuntimeError", ctx.exception.detail or "")
        self.assertIs(ctx.exception.__cause__, guasto)
        self.assertEqual(ErrorPolicyRegistry.resolve("E_UI_EXPORT_FAILED").http_status, 500)

    # Scopo: lo stack del render rotto resta nel log, e il suo testo non arriva
    #        al client. Lo scrive il middleware (`exception_to_error_response`),
    #        perche' E_UI_EXPORT_FAILED e' di classe TECNICO: fino a R-D-3
    #        (2026-12-14) il middleware trattava da tecnici solo tre codici, e
    #        la riga ERROR stava scritta a mano in `build_export_response`.
    #        Con `API_EXPOSE_TECHNICAL_DETAILS` spento, come in produzione.
    @override_settings(API_EXPOSE_TECHNICAL_DETAILS=False)
    def test_render_che_fallisce_lascia_il_traceback_nel_log(
        self, mock_ui_svc, _ui_repo, mock_render_cls,
    ) -> None:
        mock_ui_svc.return_value.get_lista_config.return_value = {"colonne": []}
        mock_render_cls.select_colonne_visibili_da_config.return_value = []
        guasto = RuntimeError("cella non serializzabile")
        mock_render_cls.return_value.render.side_effect = guasto

        with self.assertRaises(ServiceError) as ctx:
            build_export_response(
                _request(), lista_codice=_LISTA, results=[], total=0,
                filtri_applicati=None, fmt="xlsx",
            )
        with self.assertLogs("api.exception", level="WARNING") as log:
            response = exception_to_error_response(ctx.exception)

        (record,) = log.records
        self.assertEqual(record.levelname, "ERROR")
        self.assertIsNotNone(record.exc_info)
        self.assertIs(record.exc_info[1].__cause__, guasto)
        self.assertEqual(response.status_code, 500)
        self.assertNotIn("cella non serializzabile", response.content.decode())

    # Scopo: il rifiuto applicativo del renderer non si copre col 500.
    def test_service_error_del_renderer_passa_col_suo_codice(
        self, mock_ui_svc, _ui_repo, mock_render_cls,
    ) -> None:
        mock_ui_svc.return_value.get_lista_config.return_value = {"colonne": []}
        mock_render_cls.select_colonne_visibili_da_config.return_value = []
        mock_render_cls.return_value.render.side_effect = ServiceError(
            code="E_UI_EXPORT_FORMAT_INVALID", message="Formato export non supportato.",
        )

        with self.assertRaises(ServiceError) as ctx:
            build_export_response(
                _request(), lista_codice=_LISTA, results=[], total=0,
                filtri_applicati=None, fmt="csv",
            )

        self.assertEqual(ctx.exception.code, "E_UI_EXPORT_FORMAT_INVALID")
