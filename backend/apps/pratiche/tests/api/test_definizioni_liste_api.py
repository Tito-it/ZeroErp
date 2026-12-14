# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Smoke test HTTP delle sette liste figlie di un'edizione di workflow
#        (`…/lista/` e `…/lista/export/`, liste 120-126, R-C1 di
#        piano-migrazione-primevue-5, 2026-12-14). Mock del service e della
#        coda d'export: nessun accesso DB (CI-compatible).
# ------------------------------------------------------------

"""⛔ PERCHE' QUESTO FILE ESISTE.

Le cose che una view sbagliata rende silenziose: il padre COMPOSTO preso dal
path nell'ordine giusto (definizione, poi step), il tipo di lista passato al
service, il tetto alzato solo dall'export, `lista_codice` sulla view giusta e
la porta di amministrazione — e NON montato sui percorsi della risorsa, che
servono la creazione.

Indice test:

 1) test_lista_richiede_jwt
 2) test_ogni_percorso_ha_la_sua_lista_sulla_porta_admin
 3) test_lista_per_step_passa_definizione_e_step
 4) test_lista_per_definizione_passa_la_definizione
 5) test_export_alza_il_tetto_e_dice_la_lista
 6) test_i_percorsi_della_risorsa_restano_senza_lista
"""

from unittest.mock import Mock, patch

from django.core.cache import cache
from django.test import Client
from django.urls import resolve

from apps.core.api.base_views import AdminAPIView
from apps.core.tests._helpers.jwt_mock import JwtMockedApiTest
from apps.ui.services.lista_export_service import EXPORT_MAX_ROWS
from apps.ui.tests._coda_export import coda_export_finta

_AUTH = "rest_framework_simplejwt.authentication.JWTAuthentication.authenticate"
_SVC = "apps.pratiche.services.definizioni_service."

_DEF = "/api/v1/pratiche/definizioni/7/"
_STEP = f"{_DEF}steps/42/"

# percorso della lista -> lista a catalogo
_LISTE = {
    f"{_DEF}steps/lista/": "pratiche.definizione_step",
    f"{_STEP}canali/lista/": "pratiche.step_canali",
    f"{_STEP}handler-eventi/lista/": "pratiche.step_handler_eventi",
    f"{_STEP}competenze/lista/": "pratiche.step_competenze",
    f"{_STEP}prerequisiti/lista/": "pratiche.step_prerequisiti",
    f"{_DEF}archi/formule-tempo/lista/": "pratiche.definizione_formule_tempo",
    f"{_DEF}archi/regole-generazione/lista/": "pratiche.definizione_regole_generazione",
}


class TestDefinizioniListeFiglieApi(JwtMockedApiTest):
    come_super_admin = True

    def setUp(self) -> None:
        super().setUp()
        self.client = Client()
        # Le view sono `is_search_endpoint`: la cache del throttle e'
        # condivisa dalla suite (vedi `test_righe_lista_api`).
        cache.clear()

    def test_lista_richiede_jwt(self) -> None:
        self.assertEqual(self.client.get(f"{_STEP}canali/lista/").status_code, 401)

    def test_ogni_percorso_ha_la_sua_lista_sulla_porta_admin(self) -> None:
        for percorso, lista in _LISTE.items():
            for suffisso in ("", "export/"):
                with self.subTest(percorso=percorso + suffisso):
                    view = resolve(percorso + suffisso).func.view_class
                    self.assertTrue(issubclass(view, AdminAPIView))
                    self.assertEqual(view.lista_codice, lista)

    @patch(_AUTH, return_value=(Mock(), None))
    @patch(_SVC + "pagina_figli_step")
    def test_lista_per_step_passa_definizione_e_step(self, pagina, _auth) -> None:
        pagina.return_value = ([{"id": 1}, {"id": 2}], 12)
        resp = self.client.get(
            f"{_STEP}prerequisiti/lista/?search=abc&order_by=prerequisito_codice"
            "&order_dir=desc&limit=10&offset=10",
        )
        self.assertEqual(resp.status_code, 200)
        data = resp.json()["data"]
        self.assertEqual((data["count"], len(data["results"])), (12, 2))
        args, kwargs = pagina.call_args
        self.assertEqual(args, ("prerequisiti", 7, 42))
        self.assertEqual(kwargs, {
            "search": "abc", "order_by": "prerequisito_codice", "order_dir": "desc",
            "limit": 10, "offset": 10,
        })

    @patch(_AUTH, return_value=(Mock(), None))
    @patch(_SVC + "pagina_figli_definizione", return_value=([], 0))
    def test_lista_per_definizione_passa_la_definizione(self, pagina, _auth) -> None:
        resp = self.client.get(f"{_DEF}archi/regole-generazione/lista/")
        self.assertEqual(resp.status_code, 200)
        self.assertEqual(pagina.call_args.args, ("regole_generazione", 7))

    @patch(_AUTH, return_value=(Mock(), None))
    @patch(_SVC + "pagina_figli_step")
    def test_export_alza_il_tetto_e_dice_la_lista(self, pagina, _auth) -> None:
        pagina.return_value = ([{"canale_codice": "MAIL"}], 1)
        with coda_export_finta("canali.csv") as mock_render_cls:
            resp = self.client.get(f"{_STEP}canali/lista/export/?formato=csv")
        self.assertEqual(resp.status_code, 200)
        self.assertEqual(pagina.call_args.args, ("canali", 7, 42))
        kwargs = pagina.call_args.kwargs
        self.assertEqual((kwargs["limit"], kwargs["max_limit"], kwargs["offset"]),
                         (EXPORT_MAX_ROWS + 1, EXPORT_MAX_ROWS + 1, 0))
        render_kw = mock_render_cls.return_value.render.call_args.kwargs
        self.assertEqual(render_kw["lista_codice"], "pratiche.step_canali")

    # ⛔ I percorsi della risorsa servono la creazione (POST) e il dettaglio
    #    annidato dell'editor: la lista configurabile sta su `…/lista/`.
    def test_i_percorsi_della_risorsa_restano_senza_lista(self) -> None:
        for percorso in (f"{_DEF}steps/", f"{_STEP}canali/", f"{_DEF}archi/formule-tempo/"):
            with self.subTest(percorso=percorso):
                view = resolve(percorso).func.view_class
                self.assertIsNone(getattr(view, "lista_codice", None))
