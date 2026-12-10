# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le note del reso sul DATABASE PROVVISTO (riga 5-bis di
#        brief-db-righe-documento-posizione-descrizione-note §7):
#        1. la riga di reso nata da una riga di bolla ne prende le note di
#           riga, col flag di stampa, la posizione e l'ordine; le note di
#           testata della bolla restano sulla bolla (D-RD-4);
#        2. le note del reso si leggono dal suo repository
#           (`NOTE_REPO_RESO`, partizione `vendite.note_resi`, D-RD-8).
# Note: ⭐ PERCHE' SUL DB. La copia e' il BB del DB `script.fn_note_righe_copia`
#       chiamato da `ResiRepository.create_riga`: firma, tipi delle partizioni e
#       policy li vede solo una chiamata vera. Fuori bozza la bolla accetta solo
#       note interne (`in_stampa = false`, D-RD-16): il test le scrive li', e il
#       flag viaggia com'e'. Transazione SEMPRE annullata; il mondo lo costruisce
#       `crea_ddt_consegnato`.
# ------------------------------------------------------------
"""
Indice test eseguiti:
1) ResoNoteDiRigaDbTests.test_la_riga_di_reso_prende_le_note_della_riga_di_bolla
"""
from __future__ import annotations

import unittest

from django.db import connection, transaction

from apps.core.tests.db_e2e import richiedi_db_provvisto
from apps.vendite.db.note_repositories import NOTE_REPO_RESO
from apps.vendite.services import resi_service
from apps.vendite.tests.db._ddt_consegnato import crea_ddt_consegnato


class ResoNoteDiRigaDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto()

    def test_la_riga_di_reso_prende_le_note_della_riga_di_bolla(self):
        with transaction.atomic():
            try:
                with connection.cursor() as cur:
                    ddt = crea_ddt_consegnato(cur, etichetta="note reso db")
                    self.assertEqual(ddt["stato"], "CONSEGNATO")
                    cur.execute(
                        "SELECT id FROM vendite.ddt_righe WHERE ddt_id = %s ORDER BY riga_nr LIMIT 1",
                        [ddt["id"]],
                    )
                    riga_ddt = int(cur.fetchone()[0])
                    cur.execute("SELECT id FROM config.note_stili WHERE attivo ORDER BY id LIMIT 1")
                    stile = cur.fetchone()[0]
                    # Due note di riga (seq invertito rispetto all'id) e una di
                    # testata, tutte interne: fuori bozza sono le sole ammesse.
                    cur.execute(
                        """
                        INSERT INTO vendite.note (target_tipo, target_id, target_riga_id,
                                                  anchor_tipo, posizione, seq, testo,
                                                  in_stampa, id_stile)
                        VALUES ('DDT_VENDITA', %(d)s, %(r)s, 'RIGA', 'AFTER', 20, 'SECONDA', false, %(s)s),
                               ('DDT_VENDITA', %(d)s, %(r)s, 'RIGA', 'AFTER', 10, 'PRIMA',   false, %(s)s),
                               ('DDT_VENDITA', %(d)s, NULL,  'DOCUMENTO', 'HEADER', 10, 'TESTATA', false, %(s)s)
                        """,
                        {"d": ddt["id"], "r": riga_ddt, "s": stile},
                    )
                    cur.execute("SELECT id FROM config.tipi_reso WHERE codice_interno = 'RESO_A_CREDITO'")
                    tipo_reso_id = int(cur.fetchone()[0])

                creato = resi_service.crea_reso({
                    "ddt_id": ddt["id"],
                    "righe": [{"ddt_riga_id": riga_ddt, "tipo_reso_id": tipo_reso_id,
                               "qta_operativa": "1"}],
                })
                reso_id = int(creato["id"])
                with connection.cursor() as cur:
                    cur.execute("SELECT id FROM vendite.resi_righe WHERE reso_id = %s", [reso_id])
                    (riga_reso,), = cur.fetchall()
                    cur.execute(
                        """
                        SELECT anchor_tipo, target_riga_id, posizione, testo, in_stampa
                          FROM vendite.note_resi
                         WHERE target_id = %s
                         ORDER BY posizione, seq, id
                        """,
                        [reso_id],
                    )
                    self.assertEqual(
                        cur.fetchall(),
                        [("RIGA", riga_reso, "AFTER", "PRIMA", False),
                         ("RIGA", riga_reso, "AFTER", "SECONDA", False)],
                    )

                # Le stesse note dal repository del reso (quello delle rotte).
                note, totale = NOTE_REPO_RESO.list(reso_id, target_riga_id=riga_reso)
                self.assertEqual(totale, 2)
                self.assertEqual(sorted(n["testo"] for n in note), ["PRIMA", "SECONDA"])
            finally:
                transaction.set_rollback(True)
