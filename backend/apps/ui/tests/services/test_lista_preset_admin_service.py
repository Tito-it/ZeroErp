# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test unit ListaPresetAdminService — Blocco F admin CRUD su
#        ui.lista_preset + composizione (lista_preset_colonna).
#        CI senza DB reale (SimpleTestCase + repository mockato).
#
# Indice test (0..N):
#   0. list_preset_lista_inesistente_raises
#   1. get_preset_inesistente_raises
#   2. create_preset_sistema_happy_path
#   3. create_preset_ruolo_richiede_profilo
#   4. create_preset_emittente_richiede_emittente
#   5. create_preset_chiavi_extra_raises
#   6. create_preset_ambito_invalido_raises
#   7. create_preset_lista_inesistente_raises
#   8. update_preset_immutabili_raises
#   9. update_preset_payload_vuoto_raises
#  10. update_preset_happy_path
#  11. delete_preset_inesistente_raises
#  12. delete_preset_happy_path
#  13. replace_preset_colonne_happy_path
#  14. replace_preset_colonne_duplicato_raises
#  15. replace_preset_colonne_payload_non_lista_raises
#  16. replace_preset_colonne_chiavi_extra_riga_raises
#  17. create_preset_is_default_rifiutato (Q26: la chiave e' uscita)
#  18. update_preset_secondo_acceso_nel_posto (BE23, Q30)
#  19. create/update_preset_filtri_default_rifiutato (Q38: i filtri si ritirano)
#  20. perimetro: il preset di un'azienda che non si vede non esiste (B-17)
#  21. perimetro: non si crea un preset per un'azienda che non si vede
#  22. perimetro: elenco e conteggio col filtro, e i preset globali restano
# ------------------------------------------------------------

from __future__ import annotations

from unittest.mock import MagicMock, patch

from django.db import IntegrityError
from django.test import SimpleTestCase

from apps.core.services.service_errors import ServiceError
from apps.ui.db.ui_admin_repository import UiAdminRepository
from apps.ui.services.lista_preset_admin_service import (
    E_LISTA_NOT_FOUND,
    E_PRESET_NOT_FOUND,
    E_PRESET_VALIDATION,
    ListaPresetAdminService,
)


def _repo_with_lista_attiva() -> MagicMock:
    repo = MagicMock()
    repo.get_definizione.return_value = {
        "id": 1,
        "codice": "anagrafiche.clienti",
        "descrizione": "Clienti",
        "schema_dati": "anagrafiche",
        "attivo": True,
    }
    return repo


class ListaPresetAdminReadTests(SimpleTestCase):
    def test_list_preset_lista_inesistente_raises(self) -> None:
        repo = MagicMock()
        repo.get_definizione.return_value = None
        svc = ListaPresetAdminService(repo=repo, emittenti_visibili=None)
        with self.assertRaises(ServiceError) as ctx:
            svc.list_preset(999)
        self.assertEqual(ctx.exception.code, E_LISTA_NOT_FOUND)
        repo.list_preset_by_lista.assert_not_called()

    # Scopo: happy path della lista preset — non esisteva, e la lista era
    #        l'unica delle quattro `ui` senza copertura sulla FORMA della
    #        risposta (`{results, count}`).
    def test_list_preset_happy_path(self) -> None:
        repo = MagicMock()
        repo.get_definizione.return_value = {"id": 1}
        repo.list_preset_by_lista.return_value = [
            {"id": 7, "codice": "default", "ambito": "sistema"}
        ]
        repo.count_preset_by_lista.return_value = 1
        svc = ListaPresetAdminService(repo=repo, emittenti_visibili=None)
        result = svc.list_preset(1)
        self.assertEqual(len(result["results"]), 1)
        self.assertEqual(result["count"], 1)
        self.assertEqual(result["results"][0]["codice"], "default")

    # Scopo: il `count` NON e' `len(results)` — vedi il gemello in
    #        test_lista_colonna_admin_service.
    def test_count_preset_non_e_derivato_dalle_righe(self) -> None:
        repo = MagicMock()
        repo.get_definizione.return_value = {"id": 1}
        repo.list_preset_by_lista.return_value = [{"id": 7, "codice": "default"}]
        repo.count_preset_by_lista.return_value = 5
        svc = ListaPresetAdminService(repo=repo, emittenti_visibili=None)
        result = svc.list_preset(1)
        self.assertEqual(len(result["results"]), 1)
        self.assertEqual(result["count"], 5)

    def test_get_preset_inesistente_raises(self) -> None:
        repo = MagicMock()
        repo.get_preset.return_value = None
        svc = ListaPresetAdminService(repo=repo, emittenti_visibili=None)
        with self.assertRaises(ServiceError) as ctx:
            svc.get_preset(999)
        self.assertEqual(ctx.exception.code, E_PRESET_NOT_FOUND)


class ListaPresetAdminCreateTests(SimpleTestCase):
    def test_create_preset_sistema_happy_path(self) -> None:
        repo = _repo_with_lista_attiva()
        repo.create_preset.return_value = 7
        repo.get_preset.return_value = {"id": 7, "ambito": "sistema", "emittente_fiscale_id": None}
        svc = ListaPresetAdminService(repo=repo, emittenti_visibili=None)

        result = svc.create_preset({
            "lista_id": 1,
            "codice": "default",
            "descrizione": "Default sistema",
            "ambito": "sistema",
            "pagina_dimensione": 50,
            "ordinamento_default": [{"col": "id", "dir": "asc"}],
        })

        self.assertEqual(result["id"], 7)
        repo.create_preset.assert_called_once()
        data = repo.create_preset.call_args.args[0]
        self.assertEqual(data["ambito"], "sistema")
        # Refs azzerati per ambito sistema.
        self.assertIsNone(data["profilo_accesso_id"])
        self.assertIsNone(data["emittente_fiscale_id"])
        # ⭐ La bozza nasce spenta (Q26 di brief-db-revisione-ui).
        self.assertIs(data["attivo"], False)
        self.assertNotIn("is_default", data)

    # `is_default` e' uscito dal modello (Q26, giro 1a): ora e' una chiave
    # sconosciuta, e la whitelist la rifiuta.
    def test_create_preset_is_default_rifiutato(self) -> None:
        repo = _repo_with_lista_attiva()
        svc = ListaPresetAdminService(repo=repo, emittenti_visibili=None)
        with self.assertRaises(ServiceError) as ctx:
            svc.create_preset({
                "lista_id": 1,
                "codice": "x",
                "descrizione": "X",
                "ambito": "sistema",
                "is_default": True,
            })
        self.assertEqual(ctx.exception.code, E_PRESET_VALIDATION)
        repo.create_preset.assert_not_called()

    # `filtri_default` non si scrive piu' (Q38 di brief-db-revisione-ui): la
    # colonna la ritira il DB nel giro 2, la whitelist la rifiuta gia' ora.
    def test_create_update_preset_filtri_default_rifiutato(self) -> None:
        repo = _repo_with_lista_attiva()
        svc = ListaPresetAdminService(repo=repo, emittenti_visibili=None)
        with self.assertRaises(ServiceError) as ctx:
            svc.create_preset({
                "lista_id": 1,
                "codice": "x",
                "descrizione": "X",
                "ambito": "sistema",
                "filtri_default": {"attivo": True},
            })
        self.assertEqual(ctx.exception.code, E_PRESET_VALIDATION)
        repo.create_preset.assert_not_called()

        repo.get_preset.return_value = {"id": 7, "ambito": "sistema", "emittente_fiscale_id": None}
        with self.assertRaises(ServiceError) as ctx:
            svc.update_preset(7, {"filtri_default": None})
        self.assertEqual(ctx.exception.code, E_PRESET_VALIDATION)
        repo.update_preset.assert_not_called()

    def test_create_preset_ruolo_richiede_profilo(self) -> None:
        repo = _repo_with_lista_attiva()
        svc = ListaPresetAdminService(repo=repo, emittenti_visibili=None)
        with self.assertRaises(ServiceError) as ctx:
            svc.create_preset({
                "lista_id": 1,
                "codice": "p_ruolo",
                "descrizione": "Ruolo",
                "ambito": "ruolo",
                # profilo_accesso_id mancante
            })
        self.assertEqual(ctx.exception.code, E_PRESET_VALIDATION)
        repo.create_preset.assert_not_called()

    def test_create_preset_emittente_richiede_emittente(self) -> None:
        repo = _repo_with_lista_attiva()
        svc = ListaPresetAdminService(repo=repo, emittenti_visibili=None)
        with self.assertRaises(ServiceError) as ctx:
            svc.create_preset({
                "lista_id": 1,
                "codice": "p_em",
                "descrizione": "Emittente",
                "ambito": "emittente_fiscale",
                # emittente_fiscale_id mancante
            })
        self.assertEqual(ctx.exception.code, E_PRESET_VALIDATION)

    def test_create_preset_chiavi_extra_raises(self) -> None:
        repo = _repo_with_lista_attiva()
        svc = ListaPresetAdminService(repo=repo, emittenti_visibili=None)
        with self.assertRaises(ServiceError) as ctx:
            svc.create_preset({
                "lista_id": 1,
                "codice": "x",
                "descrizione": "X",
                "ambito": "sistema",
                "malicious_field": "drop_table",
            })
        self.assertEqual(ctx.exception.code, E_PRESET_VALIDATION)

    def test_create_preset_ambito_invalido_raises(self) -> None:
        repo = _repo_with_lista_attiva()
        svc = ListaPresetAdminService(repo=repo, emittenti_visibili=None)
        with self.assertRaises(ServiceError) as ctx:
            svc.create_preset({
                "lista_id": 1,
                "codice": "x",
                "descrizione": "X",
                "ambito": "qualcos_altro",
            })
        self.assertEqual(ctx.exception.code, E_PRESET_VALIDATION)

    def test_create_preset_lista_inesistente_raises(self) -> None:
        repo = MagicMock()
        repo.get_definizione.return_value = None
        svc = ListaPresetAdminService(repo=repo, emittenti_visibili=None)
        with self.assertRaises(ServiceError) as ctx:
            svc.create_preset({
                "lista_id": 999,
                "codice": "x",
                "descrizione": "X",
                "ambito": "sistema",
            })
        self.assertEqual(ctx.exception.code, E_LISTA_NOT_FOUND)


class ListaPresetAdminUpdateTests(SimpleTestCase):
    def test_update_preset_immutabili_raises(self) -> None:
        repo = MagicMock()
        repo.get_preset.return_value = {"id": 5, "ambito": "sistema", "emittente_fiscale_id": None}
        svc = ListaPresetAdminService(repo=repo, emittenti_visibili=None)
        with self.assertRaises(ServiceError) as ctx:
            svc.update_preset(5, {
                "lista_id": 99,  # immutabile
                "codice": "rename",
            })
        self.assertEqual(ctx.exception.code, E_PRESET_VALIDATION)
        repo.update_preset.assert_not_called()

    def test_update_preset_payload_vuoto_raises(self) -> None:
        repo = MagicMock()
        repo.get_preset.return_value = {"id": 5, "ambito": "sistema", "emittente_fiscale_id": None}
        svc = ListaPresetAdminService(repo=repo, emittenti_visibili=None)
        with self.assertRaises(ServiceError) as ctx:
            svc.update_preset(5, {})
        self.assertEqual(ctx.exception.code, E_PRESET_VALIDATION)

    def test_update_preset_happy_path(self) -> None:
        repo = MagicMock()
        repo.get_preset.return_value = {"id": 5, "ambito": "sistema", "emittente_fiscale_id": None}
        repo.update_preset.return_value = True
        svc = ListaPresetAdminService(repo=repo, emittenti_visibili=None)

        svc.update_preset(5, {
            "descrizione": "Nuova",
            "attivo": True,
            "pagina_dimensione": 100,
        })

        repo.update_preset.assert_called_once()
        update_data = repo.update_preset.call_args.args[1]
        self.assertEqual(update_data["descrizione"], "Nuova")
        self.assertIs(update_data["attivo"], True)
        self.assertEqual(update_data["pagina_dimensione"], 100)


    # BE23 (Q30): un posto ha al piu' un preset acceso. Accenderne un
    # secondo e' il rifiuto dell'UNIQUE parziale, che il service traduce
    # in un 400 sul campo `attivo`.
    def test_update_preset_secondo_acceso_nel_posto(self) -> None:
        repo = MagicMock()
        repo.get_preset.return_value = {"id": 5, "ambito": "sistema", "emittente_fiscale_id": None}
        repo.update_preset.side_effect = IntegrityError(
            'duplicate key value violates unique constraint "uq_ui_lista_preset_posto"'
        )
        svc = ListaPresetAdminService(repo=repo, emittenti_visibili=None)

        with self.assertRaises(ServiceError) as ctx:
            svc.update_preset(5, {"attivo": True})

        self.assertEqual(ctx.exception.code, E_PRESET_VALIDATION)
        self.assertIn("acceso", ctx.exception.message)
        self.assertEqual(ctx.exception.context.get("field"), "attivo")


class ListaPresetAdminDeleteTests(SimpleTestCase):
    def test_delete_preset_inesistente_raises(self) -> None:
        repo = MagicMock()
        repo.get_preset.return_value = None
        svc = ListaPresetAdminService(repo=repo, emittenti_visibili=None)
        with self.assertRaises(ServiceError) as ctx:
            svc.delete_preset(404)
        self.assertEqual(ctx.exception.code, E_PRESET_NOT_FOUND)

    def test_delete_preset_happy_path(self) -> None:
        repo = MagicMock()
        repo.get_preset.return_value = {"id": 7, "ambito": "sistema", "emittente_fiscale_id": None}
        repo.delete_preset.return_value = True
        svc = ListaPresetAdminService(repo=repo, emittenti_visibili=None)
        result = svc.delete_preset(7)
        self.assertEqual(result, {"deleted": True, "id": 7})


class ListaPresetAdminColonneTests(SimpleTestCase):
    def test_replace_preset_colonne_happy_path(self) -> None:
        repo = MagicMock()
        repo.get_preset.return_value = {"id": 5, "ambito": "sistema", "emittente_fiscale_id": None}
        repo.replace_preset_colonne.return_value = 2
        svc = ListaPresetAdminService(repo=repo, emittenti_visibili=None)

        result = svc.replace_preset_colonne(5, {
            "colonne": [
                {"colonna_id": 1, "ordine": 1, "visibile": True},
                {"colonna_id": 2, "ordine": 2, "larghezza": 100},
            ],
        })
        self.assertEqual(result, {"preset_id": 5, "inserted": 2})

    def test_replace_preset_colonne_duplicato_raises(self) -> None:
        repo = MagicMock()
        repo.get_preset.return_value = {"id": 5, "ambito": "sistema", "emittente_fiscale_id": None}
        svc = ListaPresetAdminService(repo=repo, emittenti_visibili=None)
        with self.assertRaises(ServiceError) as ctx:
            svc.replace_preset_colonne(5, {
                "colonne": [
                    {"colonna_id": 1, "ordine": 1},
                    {"colonna_id": 1, "ordine": 2},  # duplicato
                ],
            })
        self.assertEqual(ctx.exception.code, E_PRESET_VALIDATION)
        repo.replace_preset_colonne.assert_not_called()

    def test_replace_preset_colonne_payload_non_lista_raises(self) -> None:
        repo = MagicMock()
        repo.get_preset.return_value = {"id": 5, "ambito": "sistema", "emittente_fiscale_id": None}
        svc = ListaPresetAdminService(repo=repo, emittenti_visibili=None)
        with self.assertRaises(ServiceError) as ctx:
            svc.replace_preset_colonne(5, {"colonne": "non-una-lista"})
        self.assertEqual(ctx.exception.code, E_PRESET_VALIDATION)

    def test_replace_preset_colonne_chiavi_extra_riga_raises(self) -> None:
        repo = MagicMock()
        repo.get_preset.return_value = {"id": 5, "ambito": "sistema", "emittente_fiscale_id": None}
        svc = ListaPresetAdminService(repo=repo, emittenti_visibili=None)
        with self.assertRaises(ServiceError) as ctx:
            svc.replace_preset_colonne(5, {
                "colonne": [
                    {"colonna_id": 1, "ordine": 1, "rogue": "x"},
                ],
            })
        self.assertEqual(ctx.exception.code, E_PRESET_VALIDATION)


# Scopo: presidia l'SQL di `update_preset` / `update_definizione` dopo il
#        passaggio al BB `execute_dynamic_update` (2026-09-26): NESSUNA
#        colonna di audit (dal 2026-11-08 la scrive il trigger del DB, BE11
#        di brief-db-revisione-dbops), JSONB a
#        `::jsonb` con json.dumps, None che azzera, chiavi fuori whitelist
#        RIFIUTATE (RuntimeError, dal 2026-09-26: prima scartate in silenzio),
#        payload vuoto senza query.
# Scopo: B-17 — il preset di un'azienda e' di chi vede quell'azienda.
class ListaPresetAdminPerimetroTests(SimpleTestCase):
    def test_il_preset_di_un_altra_azienda_non_esiste(self) -> None:
        repo = MagicMock()
        repo.get_preset.return_value = {"id": 5, "ambito": "emittente_fiscale", "emittente_fiscale_id": 9}
        for visibili in ([], [3]):
            svc = ListaPresetAdminService(repo=repo, emittenti_visibili=visibili)
            for nome, gesto in {
                "dettaglio": lambda s: s.get_preset(5),
                "modifica": lambda s: s.update_preset(5, {"codice": "x"}),
                "cancella": lambda s: s.delete_preset(5),
                "composizione": lambda s: s.list_preset_colonne(5),
                "sostituisci": lambda s: s.replace_preset_colonne(5, {"colonne": []}),
            }.items():
                with self.subTest(gesto=nome, visibili=visibili), self.assertRaises(ServiceError) as ctx:
                    gesto(svc)
                self.assertEqual(ctx.exception.code, E_PRESET_NOT_FOUND)
        repo.update_preset.assert_not_called()
        repo.delete_preset.assert_not_called()
        repo.replace_preset_colonne.assert_not_called()
        for visibili in (None, [9]):
            self.assertEqual(
                ListaPresetAdminService(repo=repo, emittenti_visibili=visibili).get_preset(5)["id"], 5,
            )

    def test_non_si_crea_per_un_azienda_che_non_si_vede(self) -> None:
        repo = _repo_with_lista_attiva()
        with self.assertRaises(ServiceError) as ctx:
            ListaPresetAdminService(repo=repo, emittenti_visibili=[3]).create_preset({
                "lista_id": 1, "codice": "c", "descrizione": "d",
                "ambito": "emittente_fiscale", "emittente_fiscale_id": 9,
            })
        self.assertEqual(ctx.exception.code, E_PRESET_VALIDATION)
        repo.create_preset.assert_not_called()

    def test_elenco_e_conteggio_col_perimetro(self) -> None:
        repo = _repo_with_lista_attiva()
        ListaPresetAdminService(repo=repo, emittenti_visibili=[3]).list_preset(1)
        repo.list_preset_by_lista.assert_called_once_with(1, emittente_ids=[3])
        repo.count_preset_by_lista.assert_called_once_with(1, emittente_ids=[3])
        dove, params = UiAdminRepository._dove_preset(1, [])
        self.assertIn("p.emittente_fiscale_id IS NULL OR", dove)
        self.assertEqual(params, [1, []])
        self.assertEqual(UiAdminRepository._dove_preset(1, None), ("p.lista_id = %s", [1]))


class UiAdminRepositoryUpdateSqlTests(SimpleTestCase):
    def _esegui(self, azione):
        with patch("apps.core.db.sql_write_helpers.connection") as mock_conn:
            cursor = MagicMock()
            cursor.rowcount = 1
            mock_conn.cursor.return_value.__enter__ = MagicMock(return_value=cursor)
            mock_conn.cursor.return_value.__exit__ = MagicMock(return_value=False)
            esito = azione(UiAdminRepository())
            return esito, cursor

    def test_update_preset_jsonb_audit_e_whitelist(self) -> None:
        esito, cursor = self._esegui(lambda r: r.update_preset(
            5,
            {
                "descrizione": "Base",
                "ordinamento_default": [{"campo": "codice", "dir": "asc"}],
                "attivo": True,
            },
        ))
        self.assertTrue(esito)
        sql, params = cursor.execute.call_args.args
        self.assertTrue(sql.startswith("UPDATE ui.lista_preset SET "))
        self.assertIn("ordinamento_default = %s::jsonb", sql)
        self.assertIn("attivo = %s", sql)
        self.assertNotIn("user_update", sql)
        self.assertNotIn("data_update", sql)
        self.assertTrue(sql.endswith("WHERE id = %s"))
        self.assertEqual(
            params,
            ["Base", '[{"campo": "codice", "dir": "asc"}]', True, 5],
        )

    # ⛔ Un immutabile (`ambito`) che arrivasse fin qui e' un errore di
    #    programmazione — il service lo rifiuta prima con un 400 — e non uno
    #    scarto silenzioso: nessuna query parte.
    def test_update_preset_chiave_fuori_whitelist_rifiutata(self) -> None:
        with self.assertRaises(RuntimeError) as ctx:
            self._esegui(lambda r: r.update_preset(
                5, {"descrizione": "Base", "ambito": "globale"},
            ))
        self.assertIn("ambito", str(ctx.exception))

    def test_update_preset_payload_vuoto_nessuna_query(self) -> None:
        esito, cursor = self._esegui(
            lambda r: r.update_preset(5, {})
        )
        self.assertFalse(esito)
        cursor.execute.assert_not_called()

    def test_update_definizione_audit(self) -> None:
        esito, cursor = self._esegui(lambda r: r.update_definizione(
            7, {"note": None, "attivo": False},
        ))
        self.assertTrue(esito)
        sql, params = cursor.execute.call_args.args
        self.assertEqual(
            sql,
            "UPDATE ui.lista_definizione SET note = %s, attivo = %s WHERE id = %s",
        )
        self.assertEqual(params, [None, False, 7])
