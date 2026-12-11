# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il nome e le note del kit fino alla testa del kit in fattura, sul
#        DATABASE PROVVISTO (D-KT-1 e D-KT-2 di brief-db-righe-documento-
#        posizione-descrizione-note §15): la lettura delle attivita' porta
#        `kit_descrizione`, la scrittura la congela in `kit_descrizione_padre`,
#        e le note con l'ancora `KIT` che il DB copia sulla fattura si
#        agganciano alla testa per `kit_key`, a video e nella stampa.
# Note: ⭐ PERCHE' SUL DB. I test del service, del mixin e della stampa hanno
#       repository finti: i nomi delle colonne (`kit_descrizione`,
#       `nota_target_kit_key`, `target_kit_key`, `kit_key`), l'ordine dei
#       parametri dell'`unnest` e la copia del trigger li vede solo questo.
#       Due pezzi su due periodi: la testa si ripete con la stessa `kit_key`, e
#       le note stanno una volta sola su ognuna. Transazione SEMPRE annullata.
#       Opt-in `ZEROERP_TEST_DB_E2E=1` (acceso in CI).
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) TestaKitInFatturaDbTests.test_nome_e_note_del_kit_sulla_testa
"""
from __future__ import annotations

import unittest
from datetime import date
from decimal import Decimal

from django.db import connection

from apps.core.tests.db_e2e import apri_transazione_annullata, richiedi_db_provvisto
from apps.vendite.db.fatture_repository import FattureRepository
from apps.vendite.db.pipeline_repository import VenditePipelineRepository
from apps.vendite.services._note_di_stampa import leggi_note_di_stampa

_NOME_KIT = "Kit ufficio — allestimento sala riunioni"
_KIT_KEY = "ORDINE_VENDITA:be-testa-kit:R:1"


class TestaKitInFatturaDbTests(unittest.TestCase):

    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto("dbops.fn_pgtap_crea_lotto(text, character varying, bigint,"
                              " bigint, date, text, boolean)")

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        self.repo = VenditePipelineRepository()
        with connection.cursor() as cur:
            cur.execute("CREATE TEMP TABLE _c AS SELECT * FROM dbops.fn_pgtap_crea_commessa('BE-KIT')")
            cur.execute("CREATE TEMP TABLE _a AS SELECT a.* FROM _c,"
                        " dbops.fn_pgtap_crea_commessa_attivita(_c.commessa_id) a")
            cur.execute("INSERT INTO _a SELECT a.* FROM _c,"
                        " dbops.fn_pgtap_crea_commessa_attivita(_c.commessa_id) a")
            cur.execute("SELECT lotto_id, lock_batch_id FROM dbops.fn_pgtap_crea_lotto("
                        "'BE-KIT', 'DRAFT', (SELECT billing_account_id FROM _c))")
            self.lotto_id, lock_batch_id = cur.fetchone()
            # Due pezzi dello stesso kit, col nome che il DB gli ha dato.
            cur.execute(
                """
                INSERT INTO vendite.attivita_fatturabili (
                    articolo_id, istanza_utility_id, billing_account_id, data_attivita,
                    competenza_mese, competenza_dal, competenza_al, quantita,
                    commessa_id, commessa_attivita_id, uom_id, prezzo_unitario,
                    kit_descrizione, lock_in_fatturazione, lock_batch_id)
                SELECT _a.articolo_id, _c.istanza_utility_id, _c.billing_account_id,
                       _a.competenza_dal, script.fn_mese_di(_a.competenza_dal),
                       _a.competenza_dal, _a.competenza_al, 1,
                       _c.commessa_id, _a.attivita_id, _a.uom_id, 10, %s, true, %s
                  FROM _c, _a
                 ORDER BY _a.attivita_id
                RETURNING id
                """,
                [_NOME_KIT, lock_batch_id],
            )
            att_ids = [r[0] for r in cur.fetchall()]
            cur.execute("SELECT id FROM config.note_stili WHERE attivo ORDER BY id LIMIT 1")
            stile = cur.fetchone()[0]
            # Le note della riga del kit, come le scrive l'emissione: su tutti i
            # pezzi, con l'ancora KIT.
            for att_id in att_ids:
                cur.execute(
                    """
                    INSERT INTO vendite.note (target_tipo, target_id, anchor_tipo,
                                              posizione, testo, in_stampa, id_stile)
                    VALUES ('ATTIVITA', %(a)s, 'KIT', 'BEFORE', 'SOPRA IL KIT', true,  %(s)s),
                           ('ATTIVITA', %(a)s, 'KIT', 'AFTER',  'INTERNA',      false, %(s)s)
                    """,
                    {"a": att_id, "s": stile},
                )
            cur.execute("SELECT fattura_id FROM dbops.fn_pgtap_crea_fattura("
                        "'BE-KIT', p_billing_account_id => (SELECT billing_account_id FROM _c))")
            self.fattura_id = cur.fetchone()[0]
            cur.execute("SELECT billing_account_id FROM _c")
            self.ba_id = cur.fetchone()[0]
            cur.execute("SELECT dbops.fn_pgtap_crea_articolo('BE-KIT-PADRE')")
            self.kit_id = str(cur.fetchone()[0])
            cur.execute("SELECT id FROM config.iva WHERE attivo ORDER BY id LIMIT 1")
            self.iva_id = cur.fetchone()[0]

    # 1. ⭐ Dalla lettura delle attivita' alla testa del kit, a video e in stampa.
    def test_nome_e_note_del_kit_sulla_testa(self):
        attivita = self.repo.list_attivita_da_fatturare(self.lotto_id)
        self.assertEqual([a.kit_descrizione for a in attivita], [_NOME_KIT, _NOME_KIT])

        due = [None, None]
        self.repo.batch_insert_righe_and_mark(
            righe_fattura_ids=[self.fattura_id] * 2,
            righe_articolo_ids=[a.articolo_id for a in attivita],
            righe_descrizioni=[a.descrizione for a in attivita],
            righe_uom_ids=[a.uom_id for a in attivita],
            righe_qtas=[Decimal("1")] * 2,
            righe_prezzi_unitari=[Decimal("10")] * 2,
            righe_iva_ids=[self.iva_id] * 2,
            righe_dest_billing_account_ids=[self.ba_id] * 2,
            righe_kit_keys=[_KIT_KEY] * 2,
            righe_kit_esposizioni=["NASCOSTO"] * 2,
            righe_kit_articolo_padre_ids=[self.kit_id] * 2,
            righe_kit_descrizioni=[a.kit_descrizione for a in attivita],
            righe_kit_qtas=[Decimal("1")] * 2,
            righe_kit_uom_ids=[a.uom_id for a in attivita],
            # Due periodi: due teste con la stessa kit_key.
            righe_competenze_dal=[date(2026, 10, 1), date(2026, 11, 1)],
            righe_competenze_al=[date(2026, 10, 31), date(2026, 11, 30)],
            righe_sconti=due, righe_rettificate=due,
            righe_metas=["{}", "{}"],
            att_ids=[a.id for a in attivita],
            att_righe_ord=[1, 2],
        )

        righe, totale = FattureRepository().list_righe_pagina(self.fattura_id, limit=50)
        self.assertEqual(totale, 2)
        for r in righe:
            self.assertEqual((r["tipo_riga"], r["kit_key"]), ("KIT_PADRE", _KIT_KEY))
            # Il nome della riga del documento, non quello dell'articolo kit.
            self.assertEqual(r["descrizione"], _NOME_KIT)
            # A video tutte, anche l'interna; una volta sola per due pezzi.
            self.assertEqual([n["testo"] for n in r["note_prima"]], ["SOPRA IL KIT"])
            self.assertEqual([n["testo"] for n in r["note_dopo"]], ["INTERNA"])

        note = leggi_note_di_stampa("FATTURA", self.fattura_id)
        stampate = note.sulle_righe(
            FattureRepository().list_righe(self.fattura_id),
            chiave="fatture_righe_id", chiave_kit="kit_key",
        )
        self.assertEqual(len(stampate), 2)
        for r in stampate:
            self.assertEqual([n["testo"] for n in r["note_prima"]], ["SOPRA IL KIT"])
            self.assertEqual(r["note_dopo"], [])
