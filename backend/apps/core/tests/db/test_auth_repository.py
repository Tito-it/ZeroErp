# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test unitari per AuthRepository (building block auth_user).
# Tutti i test usano mock — nessuna dipendenza da DB reale (CI-compatible).
# L'elenco delle vesti sul DB vero (due clienti per la stessa persona) e' in
# `test_login_credenziale_db`.
# ------------------------------------------------------------

"""
Indice test eseguiti:
 1) test_vesti_porta_shop_vuota — porta senza ruoli (shop, D2): lista vuota senza query
 2) test_vesti_porta_admin — SQL sulla tabella (utilizzabile dal DB, denominazione, ordine)
 3) test_vesti_porta_portale — le decide il DB dall'indirizzo (`script.fn_vesti_della_porta`)
 4) test_vesti_nessuna — nessuna veste: lista vuota
(I test di `crea_auth_user` sono ritirati col metodo, 2026-11-26.
 `find_veste_utilizzabile_per_ruoli`, «la prima», e' diventato l'elenco il
 2026-11-28: B5 di brief-db-accessi-area-clienti §5.5.8; l'elenco per ruoli
 e' diventato l'elenco per porta il 2026-12-04, §5.10.5 punto 4.)
"""

from types import SimpleNamespace
from unittest import TestCase
from unittest.mock import MagicMock, patch


def _cursore(righe: list[tuple], colonne: list[str]) -> MagicMock:
    cursore = MagicMock()
    cursore.fetchall.return_value = righe
    # psycopg.cursor.description espone oggetti con attr `.name`.
    # SimpleNamespace e' il modo piu' pulito: MagicMock(name=...) usa
    # il kwarg `name` solo come display, non setta l'attributo.
    cursore.description = [SimpleNamespace(name=c) for c in colonne]
    return cursore


def _collega(mock_conn: MagicMock, cursore: MagicMock) -> None:
    mock_conn.cursor.return_value.__enter__ = MagicMock(return_value=cursore)
    mock_conn.cursor.return_value.__exit__ = MagicMock(return_value=False)


_COLONNE = ["id", "soggetto_ruolo_id", "ruolo_applicativo", "emittente_soggetto_ruolo_id", "denominazione"]


class TestAuthRepository(TestCase):
    """Test building block AuthRepository."""

    @patch("apps.core.db.auth_repository.connection")
    def test_vesti_porta_shop_vuota(self, mock_conn):
        """La porta shop non apre a nessuna veste (D2, `RUOLI_SHOP` vuoto): []
        senza toccare il DB (niente `ANY([])`, ambiguo su enum Postgres)."""
        from apps.core.db.auth_repository import AuthRepository

        result = AuthRepository().list_vesti_della_porta(1, "shop", "shop.example.it/")

        self.assertEqual(result, [])
        mock_conn.cursor.assert_not_called()

    @patch("apps.core.db.auth_repository.connection")
    def test_vesti_porta_admin(self, mock_conn):
        """Admin: SQL sulla tabella per i ruoli della porta, tutte le vesti
        utilizzabili, non la prima."""
        cursore = _cursore([(7, 70, "OPERATORE", None, "Alfa Srl")], _COLONNE)
        _collega(mock_conn, cursore)
        from apps.core.db.auth_repository import AuthRepository

        result = AuthRepository().list_vesti_della_porta(42, "admin", "erp.example.it/")

        self.assertEqual(
            result,
            [{"id": 7, "soggetto_ruolo_id": 70, "ruolo_applicativo": "OPERATORE",
              "emittente_soggetto_ruolo_id": None, "denominazione": "Alfa Srl"}],
        )
        sql, params = cursore.execute.call_args[0]
        self.assertIn("anagrafiche.identita_digitali", sql)
        # La regola «utilizzabile» la decide il DB: il Python non la riscrive.
        self.assertIn("script.fn_veste_utilizzabile(idg.id)", sql)
        self.assertNotIn("attivo = true", sql)
        self.assertIn("ruolo_applicativo::text = ANY", sql)
        # Un elenco: niente «la prima».
        self.assertNotIn("LIMIT", sql)
        self.assertIn("ORDER BY denominazione, idg.id", sql)
        self.assertEqual(params, [42, ["OPERATORE"]])

    @patch("apps.core.db.auth_repository.connection")
    def test_vesti_porta_portale(self, mock_conn):
        """Portale: le vesti le decide il DB dall'indirizzo della richiesta; il
        Python non filtra per tipo ne' legge la tabella (sotto RLS al login)."""
        cursore = _cursore(
            [(7, 70, "CLIENTE", 500, "Alfa Srl"), (9, 90, "FORNITORE_PORTALE", None, "Beta Spa")],
            _COLONNE,
        )
        _collega(mock_conn, cursore)
        from apps.core.db.auth_repository import AuthRepository

        result = AuthRepository().list_vesti_della_porta(42, "portale", "clienti.alfa.it/")

        self.assertEqual([v["id"] for v in result], [7, 9])
        self.assertEqual(result[0]["emittente_soggetto_ruolo_id"], 500)
        sql, params = cursore.execute.call_args[0]
        self.assertIn("script.fn_vesti_della_porta(%s, %s)", sql)
        self.assertNotIn("anagrafiche.identita_digitali", sql)
        self.assertNotIn("ANY", sql)
        self.assertNotIn("LIMIT", sql)
        self.assertEqual(params, [42, "clienti.alfa.it/"])

    @patch("apps.core.db.auth_repository.connection")
    def test_vesti_nessuna(self, mock_conn):
        """Nessuna veste per la porta: lista vuota."""
        _collega(mock_conn, _cursore([], _COLONNE))
        from apps.core.db.auth_repository import AuthRepository

        result = AuthRepository().list_vesti_della_porta(42, "admin", "erp.example.it/")

        self.assertEqual(result, [])
