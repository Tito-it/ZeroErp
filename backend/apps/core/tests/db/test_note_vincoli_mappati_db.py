# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Ogni CHECK delle partizioni di `vendite.note` e di `catalogo.note`
#        (dal 2026-11-11: le note di catalogo passano dallo stesso service) ha
#        la sua voce nella mappa di `PartitionedNoteService`, e ogni voce nomina
#        un vincolo che esiste (F-7 di
#        analisi-be-difetti-emersi-verifica-doc-api-core). Le FK non hanno voci
#        dal 2026-12-03 (D-BE-1 di brief-db-padre-inesistente-prima-della-fk):
#        la chiave che il padre non ha la dice il DB prima della FK
#        (`E_PADRE_INESISTENTE`, fase `a09`). Il test 3 pretende che ogni FK
#        sia di quelle che la `a09` copre: lo chiede al DB
#        (`dbops.fn_padri_esistenti_fk`, via `fk_non_coperte_dalla_a09`). Una
#        FK di piu' colonne, differibile o verso la propria tabella tornerebbe
#        a rispondere `23503`, e vorrebbe di nuovo una voce.
#
# ⛔ PERCHE' ESISTE. Un vincolo non mappato non da' errore: la violazione cade
#    sul `fallback_code` `E_NOTA_VALIDATION`, 400, col messaggio generico. Fino
#    al 2026-10-07 succedeva per tutti i vincoli locali di offerta, ordine, DDT
#    e fattura — le mappe conoscevano solo preventivo e contratto, e nessun
#    test ne nominava i vincoli. I nomi locali non seguono un prefisso solo
#    (`offnote`, `ordini_note`, `ordnote`), quindi una partizione nuova scritta
#    «per analogia» resterebbe scoperta in silenzio.
#
# ⭐ SI LEGGE LA STRUTTURA, non i dati: `pg_constraint` delle partizioni
#    (`pg_inherits` della madre), cioe' il progetto scritto. Vale anche su un
#    database ricostruito da zero.
#
# ⚠️ RICHIEDE IL DB VERO, opt-in `ZEROERP_TEST_DB_E2E=1` (accesa in CI).
#    Solo letture.
# ------------------------------------------------------------

"""Indice test (opt-in `ZEROERP_TEST_DB_E2E=1`).

0. test_la_madre_ha_partizioni
1. test_ogni_vincolo_delle_partizioni_e_mappato
2. test_ogni_voce_delle_mappe_nomina_un_vincolo_vero
3. test_ogni_fk_delle_partizioni_la_copre_la_a09
"""

from __future__ import annotations

from unittest import TestCase

from django.db import connection

from apps.core.services.partitioned_note_service import _CHECK_CONSTRAINTS
from apps.core.tests.db_e2e import fk_non_coperte_dalla_a09, richiedi_db_provvisto

_SQL_VINCOLI = """
    SELECT DISTINCT c.conname
      FROM pg_inherits i
      JOIN pg_constraint c ON c.conrelid = i.inhrelid
     WHERE i.inhparent IN ('vendite.note'::regclass, 'catalogo.note'::regclass)
       AND c.contype = 'c'
"""

# Le partizioni delle due madri: le FK si chiedono partizione per partizione,
# perche' e' sulla partizione che vive il trigger clonato dalla madre.
_SQL_PARTIZIONI = """
    SELECT i.inhrelid::regclass::text
      FROM pg_inherits i
     WHERE i.inhparent IN ('vendite.note'::regclass, 'catalogo.note'::regclass)
"""


# Scopo: i nomi dei CHECK di tutte le partizioni delle due madri.
def _vincoli_partizioni() -> set[str]:
    with connection.cursor() as cur:
        cur.execute(_SQL_VINCOLI)
        return {r[0] for r in cur.fetchall()}


class NoteVincoliMappatiTests(TestCase):

    @classmethod
    def setUpClass(cls) -> None:
        super().setUpClass()
        richiedi_db_provvisto()

    # 0) Senza partizioni i due test sotto sarebbero verdi per sottrazione.
    def test_la_madre_ha_partizioni(self) -> None:
        self.assertTrue(_vincoli_partizioni(), "vendite.note e catalogo.note senza partizioni")

    # 1) Un CHECK senza voce esce `E_NOTA_VALIDATION` col messaggio generico.
    def test_ogni_vincolo_delle_partizioni_e_mappato(self) -> None:
        self.assertEqual(sorted(_vincoli_partizioni() - set(_CHECK_CONSTRAINTS)), [])

    # 2) Una voce che non nomina niente e' un nome sbagliato: il vincolo vero
    #    resta scoperto (e' il difetto di `fk_listini_utility`, catalogo BB).
    def test_ogni_voce_delle_mappe_nomina_un_vincolo_vero(self) -> None:
        self.assertEqual(sorted(set(_CHECK_CONSTRAINTS) - _vincoli_partizioni()), [])

    # 3) Una FK che la `a09` non copre risponde `23503` senza campo: o torna
    #    una voce nella mappa, o la FK cambia forma.
    #    Il motivo accanto al vincolo dice quale delle due.
    def test_ogni_fk_delle_partizioni_la_copre_la_a09(self) -> None:
        with connection.cursor() as cur:
            cur.execute(_SQL_PARTIZIONI)
            partizioni = [r[0] for r in cur.fetchall()]
        self.assertTrue(partizioni, "vendite.note e catalogo.note senza partizioni")
        # chiave per partizione: lo stesso nome torna su piu' partizioni (i
        # cloni dalla madre), e un dict unico ne terrebbe una sola, col motivo
        # dell'ultima
        scoperte = {
            f"{partizione}.{vincolo}": motivo
            for partizione in partizioni
            for vincolo, motivo in fk_non_coperte_dalla_a09(partizione).items()
        }
        self.assertEqual(scoperte, {})
