# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: il perimetro emittente delle pratiche lato Python — i satelliti
#        leggono prima la testata (404, non lista vuota) e la lista porta lo
#        scope dell'utente oltre al filtro scelto dal client, in tutta la
#        catena (view, service, repository).
# Note: mock di repository/cursore — nessun DB.
# ------------------------------------------------------------
"""Indice test:
 1) SatellitiTestataTests.test_pratica_non_trovata_e_404
 2) SatellitiTestataTests.test_con_testata_delega_al_repo
 3) SatellitiTestataTests.test_get_pratica
 4) ListaScopeRepositoryTests.test_utente_ristretto_su_righe_e_conteggio
 5) ListaScopeRepositoryTests.test_admin_globale_resta_il_solo_filtro
 6) ListaScopeRepositoryTests.test_whitelist_vuota_e_fail_closed
 7) ListaScopeRepositoryTests.test_senza_utente_solleva
 8) ListaScopeCatenaTests.test_service_passa_lo_scope
 9) ListaScopeCatenaTests.test_view_passa_lo_scope_dell_utente
10) ListaScopeCatenaTests.test_view_dichiara_il_parametro_emittente
"""

import unittest
from unittest.mock import MagicMock, Mock, patch

from django.test import SimpleTestCase

from apps.core.services.service_errors import ServiceError
from apps.core.tests._helpers.jwt_mock import ClientApi, JwtMockedApiTest
from apps.pratiche.api.views import ApiPraticheList
from apps.pratiche.db.pratiche_repository import PraticheRepository
from apps.pratiche.services import pratiche_service

_REPO = "apps.pratiche.services.pratiche_service.PraticheRepository"
_CONN = "apps.pratiche.db.pratiche_repository.connection"
_FETCH_SCOPE = "apps.core.db.emittente_scope_helpers.fetch_emittenti_scope_ids"
_AUTH = "rest_framework_simplejwt.authentication.JWTAuthentication.authenticate"
_VIEWS = "apps.pratiche.api.views"
_CLAUSOLA = "p.emittente_fiscale_id = ANY(%s)"

# (funzione del service, metodo del repository che legge le righe)
_SATELLITI = (
    ("get_percorso", "get_percorso_pratica"),
    ("get_giornale", "get_giornale_pratica"),
    ("get_note_pratica", "list_note_pratica"),
    ("get_allegati_pratica", "list_allegati_pratica"),
    ("get_sospensioni", "list_sospensioni"),
    ("get_calcoli_tempo", "list_calcoli_tempo"),
    ("list_flussi_pagina", "list_flussi_pagina"),
)


class SatellitiTestataTests(SimpleTestCase):
    # Scopo: 🔴 pratica fuori perimetro o inesistente → E_PRATICA_NOT_FOUND, e
    #        le righe non si leggono nemmeno.
    def test_pratica_non_trovata_e_404(self):
        for funzione, metodo in _SATELLITI:
            with self.subTest(funzione=funzione), patch(_REPO, autospec=True) as repo_cls:
                repo = repo_cls.return_value
                repo.get_pratica.return_value = None
                with self.assertRaises(ServiceError) as ctx:
                    getattr(pratiche_service, funzione)(99)
                self.assertEqual(ctx.exception.code, "E_PRATICA_NOT_FOUND")
                getattr(repo, metodo).assert_not_called()

    def test_con_testata_delega_al_repo(self):
        for funzione, metodo in _SATELLITI:
            with self.subTest(funzione=funzione), patch(_REPO, autospec=True) as repo_cls:
                repo = repo_cls.return_value
                repo.get_pratica.return_value = {"id": 7}
                atteso = getattr(repo, metodo).return_value
                self.assertIs(getattr(pratiche_service, funzione)(7), atteso)
                self.assertEqual(getattr(repo, metodo).call_args.args, (7,))

    @patch(_REPO, autospec=True)
    def test_get_pratica(self, repo_cls):
        repo = repo_cls.return_value
        repo.get_pratica.return_value = {"id": 7}
        self.assertEqual(pratiche_service.get_pratica(7), {"id": 7})
        repo.get_pratica.return_value = None
        with self.assertRaises(ServiceError) as ctx:
            pratiche_service.get_pratica(7)
        self.assertEqual(ctx.exception.code, "E_PRATICA_NOT_FOUND")


# Scopo: le due query della lista (conteggio, righe) con lo scope risolto a
#        `scope_ids`, come coppie (sql, params).
def _query_lista(scope_ids):
    cursor = MagicMock()
    cursor.fetchone.return_value = (0,)
    cursor.fetchall.return_value = []
    cursor.description = []
    with patch(_FETCH_SCOPE, return_value=scope_ids), patch(_CONN) as conn:
        conn.cursor.return_value.__enter__.return_value = cursor
        PraticheRepository().list_pratiche(
            emittente_fiscale_id=3, auth_user_id=7, limit=5, offset=0,
        )
    return [c.args for c in cursor.execute.call_args_list]


class ListaScopeRepositoryTests(unittest.TestCase):
    # Scopo: lo scope si SOMMA al filtro del client, su righe e conteggio.
    def test_utente_ristretto_su_righe_e_conteggio(self):
        query = _query_lista([3, 5])
        self.assertEqual(len(query), 2)
        for sql, params in query:
            self.assertIn("p.emittente_fiscale_id = %s", sql)
            self.assertIn(_CLAUSOLA, sql)
            self.assertEqual(params[:2], [3, [3, 5]])

    # Scopo: `None` deciso dal DB (admin globale): nessuna clausola di scope,
    #        l'emittente scelto resta.
    def test_admin_globale_resta_il_solo_filtro(self):
        for sql, params in _query_lista(None):
            self.assertNotIn(_CLAUSOLA, sql)
            self.assertIn("p.emittente_fiscale_id = %s", sql)
            self.assertEqual(params[0], 3)

    def test_whitelist_vuota_e_fail_closed(self):
        for sql, params in _query_lista([]):
            self.assertIn(_CLAUSOLA, sql)
            self.assertEqual(params[:2], [3, []])

    # Scopo: il rifiuto sta nel BB: qui il risolutore NON si patcha.
    def test_senza_utente_solleva(self):
        with patch(_CONN) as conn, self.assertRaises(ServiceError) as ctx:
            PraticheRepository().list_pratiche(
                emittente_fiscale_id=3, auth_user_id=None, limit=5, offset=0,
            )
        self.assertEqual(ctx.exception.code, "E_SCOPE_SENZA_UTENTE")
        conn.cursor.assert_not_called()


class ListaScopeCatenaTests(JwtMockedApiTest):
    come_super_admin = True

    @patch(_REPO, autospec=True)
    def test_service_passa_lo_scope(self, repo_cls):
        repo_cls.return_value.list_pratiche.return_value = ([], 0)
        pratiche_service.cerca_pratiche(emittente_fiscale_id=3, auth_user_id=42)
        kwargs = repo_cls.return_value.list_pratiche.call_args.kwargs
        self.assertEqual((kwargs["emittente_fiscale_id"], kwargs["auth_user_id"]), (3, 42))

    @patch(_AUTH, return_value=(Mock(), None))
    @patch(f"{_VIEWS}.get_scope_user_id", return_value=42)
    @patch(f"{_VIEWS}.pratiche_service.cerca_pratiche", return_value=([], 0))
    def test_view_passa_lo_scope_dell_utente(self, cerca, _scope, _auth):
        resp = ClientApi().get("/api/v1/pratiche/?emittente_fiscale_id=3")
        self.assertEqual(resp.status_code, 200)
        self.assertEqual(cerca.call_args.kwargs["auth_user_id"], 42)

    # Scopo: il cancello di perimetro sa che l'emittente e' gia' fissato.
    def test_view_dichiara_il_parametro_emittente(self):
        self.assertEqual(ApiPraticheList.lista_codice, "pratiche.pratiche")
        self.assertEqual(ApiPraticheList.lista_emittente_param, "emittente_fiscale_id")
