# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: L'agenda dell'operatore sul DB vero, coi binding reali. Le regole
#        (fasce, viste, perimetro) le prova `pratiche/test-agenda-operatore-v1`:
#        qui si prova che il backend le legge. Mondo costruito, in una
#        transazione annullata.
# ------------------------------------------------------------

"""
Indice test:
 1. test_le_voci_e_i_conteggi_della_vista_personale
 2. test_la_vista_del_reparto_senza_azione_e_rifiutata
 3. test_con_l_azione_ma_senza_reparto_la_scelta_non_si_offre
"""

from __future__ import annotations

import unittest
from types import SimpleNamespace

from django.db import connection, transaction

from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import (
    Annulla,
    apri_operatore_con_aree,
    apri_operatore_costruito,
    richiedi_db_provvisto,
)
from apps.pratiche.services import agenda_service
from apps.pratiche.services import richieste_amministratore_service

_RICHIESTA = {
    "target_tipo": "PSP", "target_chiave": "1",
    "codice_rifiuto": "E_MODIFICA_RISERVATA_AMMINISTRATORE",
}


def _leggi(utente: int, *, vista: str | None = None, limit: int = 25) -> dict:
    return agenda_service.leggi(SimpleNamespace(id=utente), vista=vista, limit=limit, offset=0)


class AgendaDbTests(unittest.TestCase):

    def setUp(self):
        richiedi_db_provvisto("pratiche.fn_agenda_voci(text)")

    # Esegue il corpo di un test in una transazione sempre annullata.
    def _annullata(self, corpo):
        try:
            with transaction.atomic(), connection.cursor() as cur:
                corpo(cur)
                raise Annulla
        except Annulla:
            pass

    def test_le_voci_e_i_conteggi_della_vista_personale(self):
        def corpo(cur):
            chi = apri_operatore_con_aree(cur, aree=("pratiche",))
            nate = [
                richieste_amministratore_service.invia({**_RICHIESTA, "target_chiave": chiave})["pratica_id"]
                for chiave in ("1", "2")
            ]
            agenda = _leggi(chi, limit=1)
            self.assertEqual((agenda["count"], len(agenda["results"])), (2, 1), "il totale non e' la pagina")
            voce = agenda["results"][0]
            self.assertEqual((voce["tipo"], voce["fascia"]), ("RICHIESTA_INVIATA", "IN_ATTESA"))
            self.assertIn(voce["pratica_id"], nate)
            self.assertEqual(voce["richiesta"]["pratica_id"], voce["pratica_id"])
            self.assertIs(voce["richiesta"]["ritirabile"], True)
            conteggi = {c["fascia"]: c for c in agenda["conteggi"]}
            self.assertEqual(conteggi["IN_ATTESA"]["numero"], 2)
            self.assertEqual(conteggi["OGGI"]["giorni"], 0)
            self.assertIn("DA_PRENDERE", conteggi)
            self.assertIs(agenda["vista_reparto_disponibile"], False)
        self._annullata(corpo)

    def test_la_vista_del_reparto_senza_azione_e_rifiutata(self):
        def corpo(cur):
            chi = apri_operatore_costruito(cur)
            with self.assertRaises(ServiceError) as ctx, transaction.atomic():
                _leggi(chi, vista="REPARTO")
            self.assertEqual(ctx.exception.code, "E_PERMESSO_NEGATO")
        self._annullata(corpo)

    def test_con_l_azione_ma_senza_reparto_la_scelta_non_si_offre(self):
        def corpo(cur):
            chi = apri_operatore_con_aree(cur, aree=("pratiche",))
            cur.execute("SELECT dbops.fn_pgtap_concedi_azione(%s, 'vedi_agenda_reparto')", [chi])
            agenda = _leggi(chi, vista="REPARTO")
            self.assertEqual((agenda["vista"], agenda["count"]), ("REPARTO", 0))
            self.assertNotIn("DA_PRENDERE", {c["fascia"] for c in agenda["conteggi"]})
            self.assertIs(agenda["vista_reparto_disponibile"], False)
        self._annullata(corpo)
