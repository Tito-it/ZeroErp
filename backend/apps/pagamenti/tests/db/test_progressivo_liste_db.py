# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le tre liste degli incassi che mostrano il codice di una distinta lo
#        ordinano per anno e progressivo del registro, non per il testo
#        (brief-db-progressivo-numerico-sui-documenti §5, BB
#        `colonna_progressivo`).
# Note: ⭐ Sul DATABASE VERO, con la lettura del repository: una colonna che la
#        query non porta e' un 500 al primo click sull'intestazione.
#        ⚠️ La distinta col codice scritto a mano (progressivo vuoto, D-PN-3)
#        qui non si costruisce: l'applicazione non ha una strada per farla
#        nascere. Che i vuoti stiano in fondo nei due versi lo provano il BB
#        (`core/tests/db/test_colonna_progressivo.py`) e, coi documenti, il
#        gemello di `vendite`.
# ------------------------------------------------------------
"""Indice test (DB provvisto, `ZEROERP_TEST_DB_E2E=1`).

  1. test_le_distinte_seguono_il_progressivo_nei_due_versi
  2. test_la_coda_e_gli_incassi_da_risolvere_si_ordinano_per_codice
"""

from __future__ import annotations

from unittest import TestCase

from django.db import connection

from apps.core.tests.db_e2e import (
    apri_operatore_con_aree,
    apri_transazione_annullata,
    richiedi_db_provvisto,
)
from apps.pagamenti.db.pagamenti_repository import PagamentiRepository

_VERSI = ("asc", "desc")

# La distinta manuale in bozza, dal verbo dell'operatore: la numera il registro.
# ⚠️ Una data contabile per distinta: con la stessa data le tre chiamate non
#    davano tre distinte numerate (il `setUp` lo controlla).
_SQL_APRI_DISTINTA = """
    SELECT pagamenti.fn_apri_distinta(
        p_centro_riscossione_id => (SELECT c.id FROM pagamenti.centri_riscossione c
                                     WHERE c.attivo IS TRUE AND c.codice_interno = 'BANCA'
                                     ORDER BY c.id LIMIT 1),
        p_data_contabile        => script.fn_data_operativa() - %s::int,
        p_data_registrazione    => script.fn_data_operativa()
    )
"""


class ProgressivoListeIncassiDbTests(TestCase):

    @classmethod
    def setUpClass(cls) -> None:
        super().setUpClass()
        richiedi_db_provvisto()

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        with connection.cursor() as cur:
            apri_operatore_con_aree(cur, aree=("pagamenti",))
            self.distinte: list[int] = []
            for giorni_fa in (3, 2, 1):
                cur.execute(_SQL_APRI_DISTINTA, [giorni_fa])
                self.distinte.append(int(cur.fetchone()[0]))
            cur.execute(
                "SELECT count(*) FROM pagamenti.vendite_contabili "
                "WHERE id = ANY(%s) AND progressivo IS NOT NULL",
                [self.distinte],
            )
            self.assertEqual(len(set(self.distinte)), 3, "il verbo non ha aperto tre distinte")
            self.assertEqual(cur.fetchone()[0], 3, "le distinte del test non hanno il progressivo")

    def test_le_distinte_seguono_il_progressivo_nei_due_versi(self) -> None:
        def in_lista(verso: str) -> list[int]:
            righe, _totale = PagamentiRepository().list_distinte(
                order_by="codice", order_dir=verso, limit=200, offset=0,
            )
            nostre = set(self.distinte)
            return [int(r["id"]) for r in righe if int(r["id"]) in nostre]

        self.assertEqual(in_lista("asc"), self.distinte)
        self.assertEqual(in_lista("desc"), list(reversed(self.distinte)))

    def test_la_coda_e_gli_incassi_da_risolvere_si_ordinano_per_codice(self) -> None:
        repo = PagamentiRepository()
        for verso in _VERSI:
            with self.subTest(lista="coda", order_dir=verso):
                repo.list_righe_coda(
                    stati=("DA_ABBINARE", "SOSPESA"),
                    order_by="contabile_codice", order_dir=verso, limit=5, offset=0,
                )
            with self.subTest(lista="incassi_da_risolvere", order_dir=verso):
                repo.list_incassi_da_risolvere(
                    order_by="contabile_codice", order_dir=verso, limit=5, offset=0,
                )
