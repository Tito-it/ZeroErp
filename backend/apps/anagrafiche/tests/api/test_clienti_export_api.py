# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Smoke test HTTP endpoint export clienti DEF-1/DEF-8
#        (`GET /api/v1/anagrafiche/clienti/export/`). Mock di service + UI +
#        renderer, nessun accesso DB (CI-compatible). Verifica envelope,
#        auth obbligatoria, validazione formato, overflow cap.
# ------------------------------------------------------------

"""
Indice test eseguiti:
 1) test_export_richiede_jwt — 401 senza Authorization header
 2) test_export_formato_invalido — 400 E_UI_EXPORT_FORMAT_INVALID
 3) test_export_overflow_cap — 422 E_UI_EXPORT_LIMIT_EXCEEDED su >10k righe
 4) test_export_csv_envelope_ok — 200 con Content-Type csv + filename
 5) test_export_render_fallito — 500 E_UI_EXPORT_FAILED nell'envelope
"""

from unittest.mock import Mock, patch

from django.core.cache import cache
from django.test import Client

from apps.core.tests._helpers.jwt_mock import JwtMockedApiTest


_AUTH = "rest_framework_simplejwt.authentication.JWTAuthentication.authenticate"
_SVC = "apps.anagrafiche.api.views_clienti.ClientiService"
_PERM = "apps.anagrafiche.api.views_clienti.PermissionResolver"
# Coda export estratta in apps.ui.api.export_helpers.build_export_response
# (regola del 2, 2026-06-02): i mock UI vanno puntati li', non al modulo view.
_UI_SVC = "apps.ui.api.export_helpers.UiService"
_UI_REPO = "apps.ui.api.export_helpers.UiRepository"
_RENDER = "apps.ui.api.export_helpers.ListaExportService"

_URL = "/api/v1/anagrafiche/clienti/export/"


class TestClientiExportApi(JwtMockedApiTest):
    """Smoke test endpoint export clienti."""
    come_super_admin = True

    def setUp(self) -> None:
        super().setUp()
        self.client = Client()
        # ⚠️ La cache del throttle e' CONDIVISA da tutta la suite: senza
        #    questa riga il budget consumato dai test che girano prima
        #    arriva qui, e le richieste rispondono 429 invece del loro
        #    codice. Il difetto non e' del test che fallisce — e' di quello
        #    che non pulisce, e si vede solo in suite completa.
        cache.clear()

    def test_export_richiede_jwt(self) -> None:
        resp = self.client.get(f"{_URL}?formato=csv")
        self.assertEqual(resp.status_code, 401)

    @patch(_AUTH, return_value=(Mock(), None))
    def test_export_formato_invalido(self, _auth) -> None:
        # `formato=pdf` non e' ammesso: guard prima di toccare il service.
        resp = self.client.get(f"{_URL}?formato=pdf")
        self.assertEqual(resp.status_code, 400)
        self.assertEqual(
            resp.json()["error"]["code"], "E_UI_EXPORT_FORMAT_INVALID",
        )

    @patch(_AUTH, return_value=(Mock(), None))
    @patch(_PERM)
    @patch(_SVC)
    def test_export_overflow_cap(self, mock_svc_cls, mock_perm, _auth) -> None:
        # `total` > EXPORT_MAX_ROWS -> 422 con codice parlante, niente render.
        mock_perm.get_emittenti_sr_ids.return_value = [11]
        mock_svc_cls.return_value.list_clienti.return_value = ([], 50_000)
        resp = self.client.get(f"{_URL}?formato=csv")
        self.assertEqual(resp.status_code, 422)
        self.assertEqual(
            resp.json()["error"]["code"], "E_UI_EXPORT_LIMIT_EXCEEDED",
        )

    @patch(_AUTH, return_value=(Mock(), None))
    @patch(_PERM)
    @patch(_RENDER)
    @patch(_UI_REPO, autospec=True)
    @patch(_UI_SVC)
    @patch(_SVC)
    def test_export_csv_envelope_ok(
        self, mock_svc_cls, mock_ui_svc, mock_ui_repo, mock_render_cls,
        mock_perm, _auth,
    ) -> None:
        # Path felice: 200 con Content-Type CSV e Content-Disposition.
        mock_perm.get_emittenti_sr_ids.return_value = [11]
        mock_svc_cls.return_value.list_clienti.return_value = (
            [{"codice": "C001", "ragione_sociale_completa": "Rossi Mario"}], 1,
        )
        mock_svc_cls.return_value.resolve_filtri_export_label.return_value = {}
        mock_ui_svc.return_value.get_lista_config.return_value = {
            "colonne": [{"codice": "codice", "ordine": 1, "visibile": True}],
            "pagina_dimensione": 50,
        }
        mock_ui_repo.return_value.list_colonne_by_codice.return_value = [
            {"codice": "codice", "etichetta": "Codice", "campo_sorgente": "codice",
             "tipo_colonna": "identificatore", "tipo_dato": "text",
             "esportabile": True, "ordine_default": 10},
        ]
        mock_render_cls.return_value.render.return_value = (
            b"codice\nC001\n",
            "text/csv; charset=utf-8",
            "clienti.csv",
        )
        mock_render_cls.select_colonne_visibili_da_config.return_value = []

        resp = self.client.get(f"{_URL}?formato=csv")

        self.assertEqual(resp.status_code, 200)
        self.assertIn("text/csv", resp["Content-Type"])
        self.assertIn("clienti.csv", resp["Content-Disposition"])
        self.assertEqual(resp.content, b"codice\nC001\n")

    @patch(_AUTH, return_value=(Mock(), None))
    @patch(_PERM)
    @patch(_RENDER)
    @patch(_UI_REPO, autospec=True)
    @patch(_UI_SVC)
    @patch(_SVC)
    def test_export_render_fallito(
        self, mock_svc_cls, mock_ui_svc, _ui_repo, mock_render_cls,
        mock_perm, _auth,
    ) -> None:
        # Un render che si rompe esce col codice dell'export, non col 500
        # generico del middleware (R-C di brief-db-codici-errore-doppioni-e-orfani).
        mock_perm.get_emittenti_sr_ids.return_value = [11]
        mock_svc_cls.return_value.list_clienti.return_value = ([], 0)
        mock_svc_cls.return_value.resolve_filtri_export_label.return_value = {}
        mock_ui_svc.return_value.get_lista_config.return_value = {"colonne": []}
        mock_render_cls.select_colonne_visibili_da_config.return_value = []
        mock_render_cls.return_value.render.side_effect = RuntimeError("guasto")

        resp = self.client.get(f"{_URL}?formato=xlsx")

        self.assertEqual(resp.status_code, 500)
        self.assertEqual(resp.json()["error"]["code"], "E_UI_EXPORT_FAILED")
