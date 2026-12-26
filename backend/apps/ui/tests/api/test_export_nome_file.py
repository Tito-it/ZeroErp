# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il nome del file nella coda dell'export (`build_export_response`): lo
#        compone Django (`content_disposition_header`), come le rotte dei PDF.
#        Il helper non sceglie il nome, lo riceve dal renderer: virgolette e
#        caratteri fuori latin-1 devono arrivare leggibili al browser.
# ------------------------------------------------------------

"""Indice test eseguiti:
 1) test_nome_file_nelle_due_forme — ASCII fra virgolette protette, altrimenti `filename*`
"""

from unittest.mock import Mock, patch

from django.test import SimpleTestCase

from apps.ui.api.export_helpers import build_export_response


@patch("apps.ui.api.export_helpers.ListaExportService")
@patch("apps.ui.api.export_helpers.UiRepository", autospec=True)
@patch("apps.ui.api.export_helpers.UiService")
class TestExportNomeFile(SimpleTestCase):

    def test_nome_file_nelle_due_forme(
        self, mock_ui_svc, _ui_repo, mock_render_cls,
    ) -> None:
        mock_ui_svc.return_value.get_lista_config.return_value = {"colonne": []}
        mock_render_cls.select_colonne_visibili_da_config.return_value = []
        richiesta = Mock()
        richiesta.query_params = {}
        casi = (
            ("clienti_1.csv", 'attachment; filename="clienti_1.csv"'),
            ('lista "A".csv', 'attachment; filename="lista \\"A\\".csv"'),
            ("però €.csv", "attachment; filename*=utf-8''per%C3%B2%20%E2%82%AC.csv"),
        )
        for nome, atteso in casi:
            with self.subTest(nome=nome):
                mock_render_cls.return_value.render.return_value = (
                    b"a;b", "text/csv", nome,
                )
                resp = build_export_response(
                    richiesta, lista_codice="anagrafiche.clienti", results=[],
                    total=0, filtri_applicati=None, fmt="csv",
                )
                self.assertEqual(resp["Content-Disposition"], atteso)
