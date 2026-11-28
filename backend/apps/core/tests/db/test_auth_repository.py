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
 1) test_vesti_ruoli_vuoti — ruoli_applicativi vuoto: lista vuota senza query
 2) test_vesti_elenco — SQL (utilizzabile dal DB, denominazione, ordine) e righe ritornate
 3) test_vesti_nessuna — nessuna veste: lista vuota
(I test di `crea_auth_user` sono ritirati col metodo, 2026-11-26.
 `find_veste_utilizzabile_per_ruoli`, «la prima», e' diventato l'elenco il
 2026-11-28: B5 di brief-db-accessi-area-clienti §5.5.8.)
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


_COLONNE = ["id", "soggetto_ruolo_id", "ruolo_applicativo", "denominazione"]


class TestAuthRepository(TestCase):
    """Test building block AuthRepository."""

    @patch("apps.core.db.auth_repository.connection")
    def test_vesti_ruoli_vuoti(self, mock_conn):
        """Con ruoli_applicativi vuoto il metodo ritorna [] senza
        toccare il DB (short-circuit per evitare query inutili e per
        non generare `ANY([])` che su enum Postgres e' ambiguo)."""
        from apps.core.db.auth_repository import AuthRepository

        result = AuthRepository().list_vesti_utilizzabili_per_ruoli(auth_user_id=1, ruoli_applicativi=[])

        self.assertEqual(result, [])
        mock_conn.cursor.assert_not_called()

    @patch("apps.core.db.auth_repository.connection")
    def test_vesti_elenco(self, mock_conn):
        """SQL, parametri e righe: tutte le vesti utilizzabili, non la prima."""
        cursore = _cursore(
            [(7, 70, "CLIENTE_PORTALE", "Alfa Srl"), (9, 90, "FORNITORE_PORTALE", "Beta Spa")],
            _COLONNE,
        )
        _collega(mock_conn, cursore)
        from apps.core.db.auth_repository import AuthRepository

        result = AuthRepository().list_vesti_utilizzabili_per_ruoli(
            auth_user_id=42, ruoli_applicativi=("CLIENTE_PORTALE", "FORNITORE_PORTALE")
        )

        self.assertEqual(
            result,
            [
                {"id": 7, "soggetto_ruolo_id": 70, "ruolo_applicativo": "CLIENTE_PORTALE",
                 "denominazione": "Alfa Srl"},
                {"id": 9, "soggetto_ruolo_id": 90, "ruolo_applicativo": "FORNITORE_PORTALE",
                 "denominazione": "Beta Spa"},
            ],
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
        self.assertEqual(params[0], 42)
        self.assertEqual(params[1], ["CLIENTE_PORTALE", "FORNITORE_PORTALE"])

    @patch("apps.core.db.auth_repository.connection")
    def test_vesti_nessuna(self, mock_conn):
        """Nessuna veste per i ruoli richiesti: lista vuota."""
        _collega(mock_conn, _cursore([], _COLONNE))
        from apps.core.db.auth_repository import AuthRepository

        result = AuthRepository().list_vesti_utilizzabili_per_ruoli(
            auth_user_id=42, ruoli_applicativi=("OPERATORE",)
        )

        self.assertEqual(result, [])
