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
 4. test_i_filtri_per_fascia_e_per_giorni
"""

from __future__ import annotations

import unittest
from datetime import timedelta
from types import SimpleNamespace

from django.db import connection, transaction

from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import (
    Annulla,
    apri_contesto_su,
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


def _leggi(utente: int, *, vista: str | None = None, limit: int = 25, **filtri) -> dict:
    return agenda_service.leggi(
        SimpleNamespace(id=utente), vista=vista, limit=limit, offset=0, **filtri)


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

    def test_i_filtri_per_fascia_e_per_giorni(self):
        def corpo(cur):
            # Con una persona: senza risorsa umana niente puo' essere in carico.
            cur.execute("SELECT auth_user_id FROM dbops.fn_pgtap_crea_emittente_operatore(p_persona := true)")
            chi = apri_contesto_su(cur, int(cur.fetchone()[0]))
            cur.execute("SELECT dbops.fn_pgtap_concedi_livello_area(%s, 'pratiche', 'TUTTO')", [chi])
            nata = richieste_amministratore_service.invia(_RICHIESTA)["pratica_id"]
            # Il filtro ammette tutte e sole le fasce che il database conta.
            self.assertEqual(
                [c["fascia"] for c in _leggi(chi)["conteggi"] if c["fascia"] != "DA_PRENDERE"],
                list(agenda_service.FASCE))
            self.assertEqual(_leggi(chi, fascia="IN_ATTESA")["count"], 1)
            self.assertEqual(_leggi(chi, fascia="OGGI")["count"], 0)
            # La richiesta ha una data, ma tocca ad altri: non e' una scadenza
            # di chi guarda (Q-AG-8).
            giorno = _leggi(chi)["results"][0]["data_scadenza"]
            self.assertIsNotNone(giorno)
            settimana = _leggi(chi, dal=giorno, al=giorno)
            self.assertEqual(settimana["count"], 0)
            conteggi = {c["fascia"]: c["numero"] for c in settimana["conteggi"]}
            self.assertEqual(conteggi["IN_ATTESA"], 1, "i conteggi non seguono i filtri")

            # Una pratica in carico che scade quel giorno invece c'e', e il
            # giorno dopo no.
            cur.execute(
                "SELECT pratiche.fn_crea_pratica(p.emittente_fiscale_id,"
                "       (SELECT id FROM pratiche.tipi_prestazione WHERE attivo AND NOT riservata AND obsoleto_dal IS NULL ORDER BY id LIMIT 1),"
                "       p_descrizione := 'In agenda') FROM pratiche.pratiche p WHERE p.id = %s", [nata])
            in_carico = cur.fetchone()[0]
            cur.execute(
                "UPDATE pratiche.pratiche SET data_scadenza = %s,"
                "       risorsa_umana_id = script.fn_get_risorsa_umana_id_for_user(%s) WHERE id = %s",
                [giorno, chi, in_carico])
            del_giorno = _leggi(chi, dal=giorno, al=giorno)["results"]
            self.assertEqual([v["pratica_id"] for v in del_giorno], [in_carico])
            dopo = giorno + timedelta(days=1)
            self.assertEqual(_leggi(chi, dal=dopo, al=dopo)["count"], 0)
        self._annullata(corpo)
