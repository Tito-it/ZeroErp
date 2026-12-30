# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il filtro per canale della lista ordini sul DATABASE VERO: i valori
#        ammessi sono quelli dell'ENUM, e ogni valore si esegue.
# ------------------------------------------------------------
"""Indice test (DB provvisto, `ZEROERP_TEST_DB_E2E=1`).

  1. test_i_canali_sono_quelli_del_db
  2. test_il_filtro_separa_il_negozio_dall_operatore
"""

from __future__ import annotations

from unittest import TestCase

from django.db import connection

from apps.core.tests.db_e2e import (
    apri_operatore_costruito,
    apri_transazione_annullata,
    richiedi_db_provvisto,
)
from apps.vendite.db.ordini_repository import OrdiniRepository
from apps.vendite.services.ordini_service import CANALI_ORIGINE

# Un ordine come quello di partenza, scritto dal negozio.
_SQL_ORDINE_DEL_NEGOZIO = """
    INSERT INTO vendite.ordini
           (soggetto_ruolo_id, billing_account_id, utility_id, valuta_id, emittente_fiscale_id, canale_origine)
    SELECT o.soggetto_ruolo_id, o.billing_account_id, o.utility_id, o.valuta_id,
           o.emittente_fiscale_id, 'SHOP'
      FROM vendite.ordini o WHERE o.id = %s
    RETURNING id
"""


class OrdiniCanaleDbTests(TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        super().setUpClass()
        richiedi_db_provvisto()

    def setUp(self) -> None:
        apri_transazione_annullata(self)

    def test_i_canali_sono_quelli_del_db(self) -> None:
        with connection.cursor() as cur:
            cur.execute("SELECT enum_range(NULL::config.canale_origine)::text[]")
            self.assertEqual(sorted(cur.fetchone()[0]), sorted(CANALI_ORIGINE))

    def test_il_filtro_separa_il_negozio_dall_operatore(self) -> None:
        with connection.cursor() as cur:
            utente = apri_operatore_costruito(cur)
            cur.execute("SELECT billing_account_id FROM dbops.fn_pgtap_crea_mondo_cliente('canale ordini be')")
            conto = cur.fetchone()[0]
            cur.execute("SELECT ordine_id FROM dbops.fn_pgtap_crea_ordine(%s, 'DRAFT', %s)", ["canale be", conto])
            operatore = int(cur.fetchone()[0])
            cur.execute(_SQL_ORDINE_DEL_NEGOZIO, [operatore])
            negozio = int(cur.fetchone()[0])

        attesi = {None: {operatore, negozio}, "ADMIN": {operatore}, "SHOP": {negozio}, "PORTALE": set()}
        for canale, ordini in attesi.items():
            with self.subTest(canale=canale):
                righe, totale = OrdiniRepository().list_ordini(
                    billing_account_id=conto, canale_origine=canale, auth_user_id=utente, limit=50, offset=0,
                )
                self.assertEqual(({int(r["id"]) for r in righe}, totale), (ordini, len(ordini)))
