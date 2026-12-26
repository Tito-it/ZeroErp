# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: `fetch_campi_bloccati` sul DATABASE VERO (D-VS-4 di
#        brief-be-fe-db-verifica-sicurezza-2026-12): una colonna `BLOCCATO` per
#        l'utente della sessione da' il suo campo, quella permessa no, `id` mai.
# Note: Operatore, profilo e permesso di colonna si COSTRUISCONO, in transazione
#       ANNULLATA. Opt-in `ZEROERP_TEST_DB_E2E=1`.
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) test_la_colonna_bloccata_da_il_suo_campo
2) test_id_non_esce_mai
3) test_il_permesso_di_un_altro_non_conta
"""
from __future__ import annotations

import unittest

from django.db import connection

from apps.core.db.lista_catalogo_repository import fetch_campi_bloccati
from apps.core.tests.db_e2e import (
    ContestoSu,
    apri_transazione_annullata,
    esegui_fixture,
    richiedi_db_provvisto,
)
from apps.ui.db.ui_admin_repository import UiAdminRepository

_LISTA = "vendite.preventivi"

_FIXTURE: tuple[str | ContestoSu, ...] = (
    "CREATE TEMP TABLE _mondo AS SELECT m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m",
    """
    CREATE TEMP TABLE _profilo AS
    SELECT dbops.fn_pgtap_scrivi_profilo_accesso(
        'AD_HOC'::config.tipo_profilo_accesso, 'TEST_CAMPI_BLOCCATI',
        'Profilo del test dei campi bloccati', NULL, NULL, '{}'::jsonb) AS id
    """,
    ContestoSu("_mondo"),
)


class CampiBloccatiDbTests(unittest.TestCase):

    def setUp(self) -> None:
        richiedi_db_provvisto()
        apri_transazione_annullata(self)
        with connection.cursor() as cur:
            esegui_fixture(cur, _FIXTURE)
            cur.execute("SELECT id FROM _profilo")
            self.profilo = int(cur.fetchone()[0])

    # Scopo: `BLOCCATO` sulla colonna, per il profilo del test; con `mio`,
    #        il profilo e' dell'operatore della sessione.
    def _blocca(self, campo: str, *, lista: str = _LISTA, mio: bool = True) -> None:
        with connection.cursor() as cur:
            if mio:
                cur.execute(
                    "SELECT dbops.fn_pgtap_lega_profilo_identita(%s, identita_id) FROM _mondo",
                    [self.profilo],
                )
            cur.execute(
                "SELECT lc.id FROM ui.lista_colonna lc "
                "  JOIN ui.lista_definizione ld ON ld.id = lc.lista_id "
                " WHERE ld.codice = %s AND lc.campo_sorgente = %s AND lc.attivo",
                [lista, campo],
            )
            colonna_id = int(cur.fetchone()[0])
        UiAdminRepository().upsert_permesso(
            colonna_id=colonna_id, profilo_accesso_id=self.profilo, livello_accesso="BLOCCATO",
        )

    def test_la_colonna_bloccata_da_il_suo_campo(self) -> None:
        self.assertNotIn("ba_codice", fetch_campi_bloccati(_LISTA))
        self._blocca("ba_codice")
        bloccati = fetch_campi_bloccati(_LISTA)
        self.assertIn("ba_codice", bloccati)
        self.assertNotIn("numero", bloccati)

    def test_id_non_esce_mai(self) -> None:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT ld.codice FROM ui.lista_colonna lc "
                "  JOIN ui.lista_definizione ld ON ld.id = lc.lista_id "
                " WHERE lc.campo_sorgente = 'id' AND lc.attivo AND ld.attivo LIMIT 1"
            )
            riga = cur.fetchone()
        assert riga is not None, "nessuna lista a catalogo con la colonna id"
        lista = str(riga[0])
        self._blocca("id", lista=lista)
        self.assertNotIn("id", fetch_campi_bloccati(lista))

    def test_il_permesso_di_un_altro_non_conta(self) -> None:
        self._blocca("ba_codice", mio=False)
        self.assertNotIn("ba_codice", fetch_campi_bloccati(_LISTA))


if __name__ == "__main__":
    unittest.main()
