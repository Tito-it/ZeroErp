# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La lettura con cui la fatturazione prende le attivita' del lotto
#        (`VenditePipelineRepository.list_attivita_da_fatturare`), eseguita sul
#        DATABASE PROVVISTO: la descrizione e' quella dell'ATTIVITA' (non
#        dell'articolo) e le note di riga dell'attivita' arrivano, nell'ordine
#        in cui il DB le copia sulla riga di fattura. Riga 5 di
#        brief-db-righe-documento-posizione-descrizione-note §7 (D-RD-3,
#        D-RD-10, D-RD-15).
# Note: ⭐ PERCHE' SUL DB. Il raggruppamento lo provano i test del service
#       con un repository finto, che inietta descrizione e note gia' pronte:
#       la SQL che le legge (la colonna giusta, la partizione, il filtro
#       dell'ancora, l'ordine) la vede solo questo test.
#       Il mondo lo costruiscono le fixture `dbops.fn_pgtap_*`; transazione
#       SEMPRE annullata. Opt-in `ZEROERP_TEST_DB_E2E=1` (acceso in CI).
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) AttivitaDaFatturareDbTests.test_descrizione_e_note_dell_attivita
2) AttivitaDaFatturareDbTests.test_senza_note_elenco_vuoto
"""
from __future__ import annotations

import unittest

from django.db import connection

from apps.core.tests.db_e2e import apri_transazione_annullata, richiedi_db_provvisto
from apps.vendite.db.pipeline_repository import (
    NotaDiRigaAttivita,
    VenditePipelineRepository,
)


class AttivitaDaFatturareDbTests(unittest.TestCase):

    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto("dbops.fn_pgtap_crea_lotto(text, character varying, bigint,"
                              " bigint, date, text, boolean)")

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        self.repo = VenditePipelineRepository()
        with connection.cursor() as cur:
            cur.execute("CREATE TEMP TABLE _c AS SELECT * FROM dbops.fn_pgtap_crea_commessa('BE-R5')")
            cur.execute(
                "CREATE TEMP TABLE _a AS SELECT a.* FROM _c,"
                " dbops.fn_pgtap_crea_commessa_attivita(_c.commessa_id) a"
            )
            cur.execute(
                "INSERT INTO _a SELECT a.* FROM _c,"
                " dbops.fn_pgtap_crea_commessa_attivita(_c.commessa_id) a"
            )
            cur.execute(
                "SELECT lotto_id, lock_batch_id FROM dbops.fn_pgtap_crea_lotto("
                "'BE-R5', 'DRAFT', (SELECT billing_account_id FROM _c))"
            )
            self.lotto_id, lock_batch_id = cur.fetchone()
            # Due attivita' gia' nel lotto: la prima con una descrizione sua,
            # la seconda con quella che le da' il default (dell'articolo).
            cur.execute(
                """
                INSERT INTO vendite.attivita_fatturabili (
                    articolo_id, istanza_utility_id, billing_account_id, data_attivita,
                    competenza_mese, competenza_dal, competenza_al, quantita,
                    commessa_id, commessa_attivita_id, uom_id, prezzo_unitario,
                    descrizione, lock_in_fatturazione, lock_batch_id)
                SELECT _a.articolo_id, _c.istanza_utility_id, _c.billing_account_id,
                       _a.competenza_dal, script.fn_mese_di(_a.competenza_dal),
                       _a.competenza_dal, _a.competenza_al, 1,
                       _c.commessa_id, _a.attivita_id, _a.uom_id, 10,
                       CASE WHEN row_number() OVER (ORDER BY _a.attivita_id) = 1
                            THEN 'SCRITTA SUL DOCUMENTO' END,
                       true, %s
                  FROM _c, _a
                 ORDER BY _a.attivita_id
                RETURNING id
                """,
                [lock_batch_id],
            )
            self.con_note, self.senza_note = (r[0] for r in cur.fetchall())
            cur.execute("SELECT id FROM config.note_stili WHERE attivo ORDER BY id LIMIT 1")
            self.stile_id = cur.fetchone()[0]

    # Scopo: le note di riga di un'attivita', scritte come le scrive l'emissione
    #        (testata = riga = attivita'), in ordine di `seq` diverso da quello
    #        dell'id: la lettura deve seguire posizione e `seq`.
    def _scrivi_note(self, attivita_id: int) -> None:
        with connection.cursor() as cur:
            cur.execute(
                """
                INSERT INTO vendite.note (target_tipo, target_id, target_riga_id,
                                          anchor_tipo, posizione, seq, testo, testo_md,
                                          in_stampa, id_stile)
                VALUES ('ATTIVITA', %(a)s, %(a)s, 'RIGA', 'AFTER',  20, 'DOPO 2', NULL,  true,  %(s)s),
                       ('ATTIVITA', %(a)s, %(a)s, 'RIGA', 'AFTER',  10, 'DOPO 1', NULL,  false, %(s)s),
                       ('ATTIVITA', %(a)s, %(a)s, 'RIGA', 'BEFORE', 10, NULL,     '**md**', true, %(s)s)
                """,
                {"a": attivita_id, "s": self.stile_id},
            )

    # 1. ⭐ La descrizione dell'attivita' e le sue note, nell'ordine della copia.
    def test_descrizione_e_note_dell_attivita(self):
        self._scrivi_note(self.con_note)
        lette = {a.id: a for a in self.repo.list_attivita_da_fatturare(self.lotto_id)}
        self.assertEqual(set(lette), {self.con_note, self.senza_note})
        att = lette[self.con_note]
        self.assertEqual(att.descrizione, "SCRITTA SUL DOCUMENTO")
        self.assertEqual(
            att.note_di_riga,
            (
                NotaDiRigaAttivita("AFTER", "DOPO 1", None, False, self.stile_id, None),
                NotaDiRigaAttivita("AFTER", "DOPO 2", None, True, self.stile_id, None),
                NotaDiRigaAttivita("BEFORE", None, "**md**", True, self.stile_id, None),
            ),
        )

    # 2. L'attivita' senza note: l'elenco e' vuoto, non `None`; e la
    #    descrizione c'e' sempre (`NOT NULL`, il default dell'articolo).
    def test_senza_note_elenco_vuoto(self):
        att = {a.id: a for a in self.repo.list_attivita_da_fatturare(self.lotto_id)}[
            self.senza_note
        ]
        self.assertEqual(att.note_di_riga, ())
        self.assertTrue(att.descrizione)
