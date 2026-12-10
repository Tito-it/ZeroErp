# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le note di riga sulla PAGINA delle righe, sul DATABASE PROVVISTO (§7
#        riga 3 di brief-db-righe-documento-posizione-descrizione-note): la
#        riga della bolla porta `note_prima` / `note_dopo` nell'ordine
#        `seq`, col flag di stampa; le note di testata non stanno su nessuna
#        riga; una riga senza note ha due elenchi vuoti.
# Note: ⭐ PERCHE' SUL DB. La lettura passa dalla vista `vendite.vw_note`
#       (`PartitionedNoteRepository.list_note_di_righe`), con `ANY(%s)` su un
#       elenco di id: tipi e policy li vede solo una chiamata vera. Fuori
#       bozza la bolla accetta solo note interne (D-RD-16): il test scrive
#       quelle. Transazione SEMPRE annullata; il mondo lo costruisce
#       `crea_ddt_consegnato`.
# ------------------------------------------------------------
"""
Indice test eseguiti:
1) NoteDiRigaPaginaDbTests.test_la_pagina_della_bolla_porta_le_note_di_riga
"""
from __future__ import annotations

import unittest

from django.db import connection, transaction

from apps.core.tests.db_e2e import richiedi_db_provvisto
from apps.vendite.db.ddt_repository import DdtRepository
from apps.vendite.tests.db._ddt_consegnato import crea_ddt_consegnato


class NoteDiRigaPaginaDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto()

    def test_la_pagina_della_bolla_porta_le_note_di_riga(self):
        with transaction.atomic():
            try:
                with connection.cursor() as cur:
                    ddt = crea_ddt_consegnato(cur, etichetta="note pagina db")
                    cur.execute(
                        "SELECT id FROM vendite.ddt_righe WHERE ddt_id = %s ORDER BY riga_nr LIMIT 1",
                        [ddt["id"]],
                    )
                    riga = int(cur.fetchone()[0])
                    cur.execute("SELECT id FROM config.note_stili WHERE attivo ORDER BY id LIMIT 1")
                    stile = cur.fetchone()[0]
                    # Due note dopo (seq invertito rispetto all'id), una prima,
                    # una di testata: tutte interne, le sole ammesse fuori bozza.
                    cur.execute(
                        """
                        INSERT INTO vendite.note (target_tipo, target_id, target_riga_id,
                                                  anchor_tipo, posizione, seq, testo,
                                                  in_stampa, id_stile)
                        VALUES ('DDT_VENDITA', %(d)s, %(r)s, 'RIGA', 'AFTER', 20, 'DOPO-2', false, %(s)s),
                               ('DDT_VENDITA', %(d)s, %(r)s, 'RIGA', 'AFTER', 10, 'DOPO-1', false, %(s)s),
                               ('DDT_VENDITA', %(d)s, %(r)s, 'RIGA', 'BEFORE', 10, 'PRIMA', false, %(s)s),
                               ('DDT_VENDITA', %(d)s, NULL, 'DOCUMENTO', 'HEADER', 10, 'TESTATA', false, %(s)s)
                        """,
                        {"d": ddt["id"], "r": riga, "s": stile},
                    )

                righe, _ = DdtRepository().list_righe_pagina(ddt["id"], limit=50)
                per_id = {r["id"]: r for r in righe}
                self.assertIn(riga, per_id)
                con_note = per_id.pop(riga)
                self.assertEqual([n["testo"] for n in con_note["note_prima"]], ["PRIMA"])
                self.assertEqual([n["testo"] for n in con_note["note_dopo"]], ["DOPO-1", "DOPO-2"])
                self.assertEqual({n["in_stampa"] for n in con_note["note_dopo"]}, {False})
                self.assertTrue(all(n["id"] for n in con_note["note_dopo"]))
                # Le altre righe: due elenchi vuoti, e la testata su nessuna.
                for r in per_id.values():
                    self.assertEqual((r["note_prima"], r["note_dopo"]), ([], []))
            finally:
                transaction.set_rollback(True)
