# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: `GET /api/v1/core/porta/` — la base della pagina dalla porta della
#        richiesta (P-PERCORSO-2, brief-db-accessi-area-clienti §5.14.6 punto
#        5), e il BB `porta_della_richiesta` che la legge. Senza DB: la porta
#        la confronta `script.fn_porta_dell_indirizzo`, qui si finge.
# Note: ⭐ La base porta la barra finale: `createWebHistory` la vuole cosi', e
#       una porta senza percorso (o nessuna porta: l'operatore) e' `/`, non
#       un errore.
# ------------------------------------------------------------

"""
Indice test eseguiti:
1) BaseDellaPortaTests.test_percorso_con_e_senza_barra
2) BaseDellaPortaTests.test_nessuna_porta_o_solo_host_e_la_radice
3) PortaDellaRichiestaTests.test_chiede_al_db_host_e_percorso_della_pagina
4) PortaDellaRichiestaTests.test_percorso_senza_barra_e_400_senza_chiedere_al_db
5) PortaDellaPaginaViewTests.test_anonima_risponde_la_base
6) PortaDellaPaginaViewTests.test_senza_porta_la_radice
7) PortaDellaPaginaViewTests.test_throttle_proprio
"""

from __future__ import annotations

import json
from unittest.mock import MagicMock, patch

from django.test import RequestFactory, SimpleTestCase, override_settings
from rest_framework.test import APIRequestFactory

from apps.core.api.porta_views import PortaDellaPaginaView, base_della_porta
from apps.core.api.throttling import PortaRateThrottle
from apps.core.services.porta_della_richiesta import porta_della_richiesta
from apps.core.services.service_errors import ServiceError

_PORTA = "apps.core.api.porta_views.porta_della_richiesta"


class BaseDellaPortaTests(SimpleTestCase):

    # La grafia e' quella dell'url pubblico (`/Rossi`, V-PO-2): non si
    # abbassa, e la barra finale c'e' una volta sola.
    def test_percorso_con_e_senza_barra(self):
        self.assertEqual(base_della_porta({"percorso": "/Rossi"}), "/Rossi/")
        self.assertEqual(base_della_porta({"percorso": "/Rossi/"}), "/Rossi/")
        self.assertEqual(base_della_porta({"percorso": "/clienti/rossi"}), "/clienti/rossi/")

    def test_nessuna_porta_o_solo_host_e_la_radice(self):
        for porta in (None, {}, {"percorso": None}, {"percorso": ""}):
            with self.subTest(porta=porta):
                self.assertEqual(base_della_porta(porta), "/")


@override_settings(ALLOWED_HOSTS=["portale.test"])
class PortaDellaRichiestaTests(SimpleTestCase):

    # L'indirizzo che va al DB: l'host validato da Django piu' il percorso
    # della pagina (header `X-Pagina-Percorso`).
    def test_chiede_al_db_host_e_percorso_della_pagina(self):
        repo = MagicMock()
        repo.porta_dell_indirizzo.return_value = {"percorso": "/rossi"}
        richiesta = RequestFactory().get(
            "/api/v1/core/porta/", HTTP_HOST="portale.test", HTTP_X_PAGINA_PERCORSO="/rossi/login",
        )
        self.assertEqual(porta_della_richiesta(richiesta, repository=repo), {"percorso": "/rossi"})
        repo.porta_dell_indirizzo.assert_called_once_with("portale.test/rossi/login")

    # ⛔ Un percorso senza «/» cambierebbe l'host concatenato: 400 prima del DB.
    def test_percorso_senza_barra_e_400_senza_chiedere_al_db(self):
        repo = MagicMock()
        richiesta = RequestFactory().get(
            "/api/v1/core/porta/", HTTP_HOST="portale.test", HTTP_X_PAGINA_PERCORSO=".altro.it/",
        )
        with self.assertRaises(ServiceError) as ctx:
            porta_della_richiesta(richiesta, repository=repo)
        self.assertEqual(ctx.exception.code, "E_AUTH_CHIAMATA_NON_VALIDA")
        repo.porta_dell_indirizzo.assert_not_called()


class PortaDellaPaginaViewTests(SimpleTestCase):

    def setUp(self) -> None:
        patcher = patch.object(PortaRateThrottle, "allow_request", return_value=True)
        patcher.start()
        self.addCleanup(patcher.stop)

    def _get(self):
        richiesta = APIRequestFactory().get("/api/v1/core/porta/")
        return PortaDellaPaginaView.as_view()(richiesta)

    # Anonima: nessun token, la risposta e' la base.
    @patch(_PORTA, return_value={"percorso": "/Rossi"})
    def test_anonima_risponde_la_base(self, _porta):
        risposta = self._get()
        self.assertEqual(risposta.status_code, 200)
        self.assertEqual(json.loads(risposta.content)["data"], {"base": "/Rossi/"})

    @patch(_PORTA, return_value=None)
    def test_senza_porta_la_radice(self, _porta):
        risposta = self._get()
        self.assertEqual(json.loads(risposta.content)["data"], {"base": "/"})

    # Un contatore suo: non consuma i tentativi del login.
    def test_throttle_proprio(self):
        self.assertEqual(PortaDellaPaginaView.throttle_classes, [PortaRateThrottle])
        self.assertEqual(PortaDellaPaginaView.authentication_classes, [])
        self.assertEqual(PortaRateThrottle.scope, "porta")
