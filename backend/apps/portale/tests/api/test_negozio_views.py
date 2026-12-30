# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le rotte del negozio senza DB: la porta, i parametri, e cio' che
#        arriva al repository. Le funzioni vere le prova
#        `tests/db/test_negozio_db.py`.
# ------------------------------------------------------------

"""Indice test:

1. test_l_operatore_non_entra — 403 con la veste OPERATORE
2. test_il_catalogo_passa_finestra_e_filtri — search, categoria, limit/offset
3. test_un_parametro_sbagliato_e_un_400 — senza chiamare il repository
4. test_mettere_un_articolo_passa_i_valori_letti — quantita' decimale, unita' facoltativa
5. test_il_corpo_sbagliato_e_un_400_col_campo — metti, consegna, conferma
6. test_la_conferma_passa_versione_e_totale_visti
7. test_le_post_vogliono_la_key — conferma e richiesta del prezzo
"""

from __future__ import annotations

from decimal import Decimal
from typing import Any
from unittest.mock import Mock, patch
from uuid import uuid4

from django.test import Client, override_settings

from apps.core.tests._helpers.jwt_mock import JwtMockedApiTest

_AUTH = "rest_framework_simplejwt.authentication.JWTAuthentication.authenticate"
_RUOLO = "apps.core.api.permissions.PermissionResolver.get_ruolo_applicativo"
_BASE = "/api/v1/portale/negozio"
_CLIENTE = f"{_BASE}/clienti/7"


class NegozioViewsTests(JwtMockedApiTest):
    def setUp(self) -> None:
        super().setUp()
        self.ruolo = self._patch(_RUOLO, return_value="CLIENTE")
        self._patch(_AUTH, return_value=(Mock(id=5, is_authenticated=True), None))
        repo = patch("apps.portale.services.negozio_service.NegozioRepository", autospec=True)
        self.repo = repo.start().return_value
        self.addCleanup(repo.stop)

    def _patch(self, dove: str, **kw: Any) -> Any:
        p = patch(dove, **kw)
        self.addCleanup(p.stop)
        return p.start()

    def _put(self, url: str, corpo: dict[str, Any]) -> Any:
        return self.client.put(url, corpo, content_type="application/json")

    def _post(self, url: str, corpo: dict[str, Any]) -> Any:
        return self.client.post(url, corpo, content_type="application/json")

    def test_l_operatore_non_entra(self) -> None:
        self.ruolo.return_value = "OPERATORE"
        risposta = self.client.get(f"{_BASE}/clienti/")
        self.assertEqual(risposta.status_code, 403)
        self.repo.list_clienti.assert_not_called()

    def test_il_catalogo_passa_finestra_e_filtri(self) -> None:
        self.repo.list_catalogo.return_value = ([{"codice": "A"}], 41)
        risposta = self.client.get(f"{_CLIENTE}/articoli/?search= vite &categoria_id=3&limit=10&offset=20")
        self.assertEqual(risposta.json()["data"], {"count": 41, "results": [{"codice": "A"}]})
        self.repo.list_catalogo.assert_called_once_with(7, ricerca="vite", categoria_id=3, limit=10, offset=20)

    def test_un_parametro_sbagliato_e_un_400(self) -> None:
        for query in ("categoria_id=abc", "limit=0", "page=2"):
            with self.subTest(query=query):
                self.assertEqual(self.client.get(f"{_CLIENTE}/articoli/?{query}").status_code, 400)
        self.repo.list_catalogo.assert_not_called()

    def test_mettere_un_articolo_passa_i_valori_letti(self) -> None:
        self.repo.carrello_metti.return_value = {"righe": []}
        articolo = str(uuid4())
        self.assertEqual(self._put(f"{_CLIENTE}/carrello/articoli/{articolo}/", {"quantita": 2.5}).status_code, 200)
        self.repo.carrello_metti.assert_called_once_with(7, articolo, uom_id=None, quantita=Decimal("2.5"))

    def test_il_corpo_sbagliato_e_un_400_col_campo(self) -> None:
        metti = f"{_CLIENTE}/carrello/articoli/{uuid4()}/"
        consegna = f"{_CLIENTE}/carrello/consegna/"
        for url, corpo, campo in (
            (metti, {}, "quantita"),
            (metti, {"quantita": "molti"}, "quantita"),
            (metti, {"quantita": 1, "uom_id": 0}, "uom_id"),
            (consegna, {"origine": "ALTRO", "indirizzo_id": 1}, "origine"),
            (consegna, {"origine": "RUOLO"}, "indirizzo_id"),
        ):
            with self.subTest(corpo=corpo):
                risposta = self._put(url, corpo)
                self.assertEqual(risposta.status_code, 400, risposta.content)
                self.assertEqual(risposta.json()["error"]["fields"], [campo])
        risposta = self._post(
            f"{_CLIENTE}/carrello/conferma/", {"carrello_id": 1, "versione": 3_000_000_000, "totale_visto": 1},
        )
        self.assertEqual(risposta.json()["error"]["fields"], ["versione"])
        self.repo.carrello_metti.assert_not_called()
        self.repo.carrello_consegna.assert_not_called()
        self.repo.carrello_conferma.assert_not_called()

    def test_la_conferma_passa_versione_e_totale_visti(self) -> None:
        self.repo.carrello_conferma.return_value = {"ordine_id": 9}
        # La prenotazione della key scrive sul DB, e ha i suoi test.
        with override_settings(API_STRONG_IDEMPOTENCY_ENABLED=False):
            risposta = self._post(
                f"{_CLIENTE}/carrello/conferma/", {"carrello_id": 1, "versione": 4, "totale_visto": 346.5},
            )
        self.assertEqual(risposta.status_code, 200, risposta.content)
        self.repo.carrello_conferma.assert_called_once_with(
            7, carrello_id=1, versione=4, totale=Decimal("346.5"),
        )

    def test_le_post_vogliono_la_key(self) -> None:
        senza_key = Client()
        for url in (f"{_CLIENTE}/carrello/conferma/", f"{_CLIENTE}/carrello/righe/3/chiedi-prezzo/"):
            with self.subTest(url=url):
                risposta = senza_key.post(url, {}, content_type="application/json")
                self.assertEqual(risposta.json()["error"]["code"], "E_IDEMPOTENCY_KEY_REQUIRED")
        self.repo.carrello_chiedi_prezzo.assert_not_called()
