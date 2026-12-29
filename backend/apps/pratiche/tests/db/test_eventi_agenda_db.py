# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Gli eventi dell'agenda sul DB vero, coi binding reali. Le regole le
#        prova `pratiche/test-eventi-agenda-v1`: qui si prova che il backend
#        chiama i verbi e che i rifiuti arrivano col loro campo. Mondo
#        costruito, in una transazione annullata.
# ------------------------------------------------------------

"""
Indice test:
 1. test_nasce_si_legge_si_riscrive_e_si_elimina
 2. test_la_serie_salta_una_data_fino_all_ultima
 3. test_il_collegamento_a_una_pratica_torna_e_si_conserva
 4. test_i_rifiuti_arrivano_col_loro_campo
 5. test_l_evento_di_un_altro_non_si_trova
 6. test_la_vista_del_reparto_segue_l_azione
"""

from __future__ import annotations

import unittest
from datetime import date, timedelta

from django.db import connection, transaction

from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import (
    Annulla,
    apri_contesto_su,
    apri_operatore_con_aree,
    apri_operatore_costruito,
    richiedi_db_provvisto,
)
from apps.pratiche.services import eventi_agenda_service as service

_LUNEDI = date(2027, 3, 1)
_VUOTO: dict = dict.fromkeys(service.CAMPI_EVENTO)
_RIUNIONE = _VUOTO | {
    "titolo": "Riunione", "visibilita": "PERSONALE", "note": "Portare i conti",
    "inizio": "2027-03-01T08:00:00Z", "fine": "2027-03-01T09:00:00Z",
}
_FERIE = _VUOTO | {
    "titolo": "Ferie", "visibilita": "PERSONALE",
    "giorno_dal": "2027-03-01", "giorno_al": "2027-03-03",
}


def _eventi(dal: date = _LUNEDI, giorni: int = 28, vista: str | None = None) -> list[dict]:
    return service.leggi(dal=dal, al=dal + timedelta(days=giorni), vista=vista)["results"]


class EventiAgendaDbTests(unittest.TestCase):

    def setUp(self):
        richiedi_db_provvisto("pratiche.fn_agenda_eventi(date, date, text)")

    # Esegue il corpo di un test in una transazione sempre annullata.
    def _annullata(self, corpo):
        try:
            with transaction.atomic(), connection.cursor() as cur:
                corpo(cur)
                raise Annulla
        except Annulla:
            pass

    def _rifiuta(self, codice, campo, chiamata):
        with self.assertRaises(ServiceError) as ctx, transaction.atomic():
            chiamata()
        self.assertEqual(ctx.exception.code, codice)
        self.assertEqual(list(ctx.exception.fields or []), [campo] if campo else [])

    def test_nasce_si_legge_si_riscrive_e_si_elimina(self):
        def corpo(cur):
            apri_operatore_costruito(cur)
            uid = service.crea(_RIUNIONE)
            riga, = _eventi()
            self.assertEqual((str(riga["evento_uid"]), riga["titolo"], riga["mio"]), (uid, "Riunione", True))
            self.assertEqual((riga["giornata_intera"], riga["giorno"]), (False, _LUNEDI))
            self.assertEqual(service.riscrivi(uid, _FERIE), uid)
            riga, = _eventi()
            self.assertEqual((riga["giornata_intera"], riga["giorno_al"]), (True, date(2027, 3, 3)))
            self.assertIsNone(riga["note"], "la modifica riscrive tutto")
            # Tocca il periodo anche se e' cominciato prima.
            self.assertEqual(len(_eventi(date(2027, 3, 3), 0)), 1)
            service.elimina(uid)
            self.assertEqual(_eventi(), [])
        self._annullata(corpo)

    def test_la_serie_salta_una_data_fino_all_ultima(self):
        def corpo(cur):
            apri_operatore_costruito(cur)
            uid = service.crea(_RIUNIONE | {
                "ripeti_unita": "SETTIMANA", "ripeti_ogni": 1, "ripeti_giorni": [1],
                "ripeti_fino_al": "2027-03-08",
            })
            prima, seconda = _eventi()
            self.assertEqual(seconda["giorno"], date(2027, 3, 8))
            self.assertEqual(seconda["serie_inizio"], prima["inizio"], "serie_* e' dell'evento")
            self.assertEqual(seconda["ripeti_giorni"], [1])
            self.assertIs(service.salta(uid, {"giorno": "2027-03-01"}), True)
            self.assertEqual([e["giorno"] for e in _eventi()], [date(2027, 3, 8)])
            self._rifiuta("E_PARAMETRO_INVALIDO", "giorno",
                          lambda: service.salta(uid, {"giorno": "2027-03-02"}))
            self.assertIs(service.salta(uid, {"giorno": "2027-03-08"}), False)
            self._rifiuta("E_EVENTO_AGENDA_NOT_FOUND", None, lambda: service.elimina(uid))
        self._annullata(corpo)

    def test_il_collegamento_a_una_pratica_torna_e_si_conserva(self):
        def corpo(cur):
            cur.execute(
                "SELECT auth_user_id, emittente_fiscale_id"
                "  FROM dbops.fn_pgtap_crea_emittente_operatore(p_persona := true)")
            chi, emittente = cur.fetchone()
            apri_contesto_su(cur, int(chi))
            cur.execute("SELECT dbops.fn_pgtap_concedi_livello_area(%s, 'pratiche', 'TUTTO')", [chi])
            cur.execute(
                "SELECT pratiche.fn_crea_pratica(%s, (SELECT id FROM pratiche.tipi_prestazione"
                " WHERE attivo AND NOT riservata AND obsoleto_dal IS NULL ORDER BY id LIMIT 1),"
                " p_descrizione := 'Collegata')", [emittente])
            pratica = cur.fetchone()[0]
            uid = service.crea(_RIUNIONE | {"pratica_id": pratica})
            riga, = _eventi()
            self.assertEqual(
                (riga["collegato_tipo"], riga["collegato_id"], riga["collegato_leggibile"],
                 riga["collegato_descrizione"]),
                ("PRATICA", pratica, True, "Collegata"))
            # Persa la lettura, l'id resta al proprietario: rimandato, il
            # collegamento si conserva.
            cur.execute("SELECT dbops.fn_pgtap_concedi_livello_area(%s, 'pratiche', 'BLOCCATO')", [chi])
            riga, = _eventi()
            self.assertEqual((riga["collegato_leggibile"], riga["collegato_id"]), (False, pratica))
            service.riscrivi(uid, _FERIE | {"pratica_id": riga["collegato_id"]})
            self.assertEqual(_eventi()[0]["collegato_id"], pratica)
        self._annullata(corpo)

    def test_i_rifiuti_arrivano_col_loro_campo(self):
        def corpo(cur):
            apri_operatore_con_aree(cur, aree=("pratiche",))
            for modifica, codice, campo in (
                ({"titolo": None}, "E_PARAMETRO_INVALIDO", "titolo"),
                ({"fine": "2027-03-01T07:00:00Z"}, "E_PARAMETRO_INVALIDO", "fine"),
                ({"ripeti_unita": "GIORNO", "fine": "2027-03-02T09:00:00Z"}, "E_PARAMETRO_INVALIDO", "fine"),
                ({"ripeti_unita": "SETTIMANA", "ripeti_giorni": [2]}, "E_PARAMETRO_INVALIDO", "ripeti_giorni"),
                ({"visibilita": "REPARTO"}, "E_EVENTO_AGENDA_SENZA_REPARTO", "visibilita"),
                ({"pratica_id": 2147483000}, "E_PRATICA_NOT_FOUND", "pratica_id"),
            ):
                with self.subTest(campo=campo, codice=codice):
                    self._rifiuta(codice, campo, lambda m=modifica: service.crea(_RIUNIONE | m))
            self._rifiuta("E_PARAMETRO_INVALIDO", "al", lambda: _eventi(giorni=366))
        self._annullata(corpo)

    def test_l_evento_di_un_altro_non_si_trova(self):
        def corpo(cur):
            apri_operatore_costruito(cur)
            uid = service.crea(_RIUNIONE)
            apri_operatore_costruito(cur)
            self.assertEqual(_eventi(), [])
            for gesto in (lambda: service.elimina(uid), lambda: service.riscrivi(uid, _FERIE)):
                self._rifiuta("E_EVENTO_AGENDA_NOT_FOUND", None, gesto)
        self._annullata(corpo)

    def test_la_vista_del_reparto_segue_l_azione(self):
        def corpo(cur):
            chi = apri_operatore_costruito(cur)
            service.crea(_RIUNIONE)
            self._rifiuta("E_PERMESSO_NEGATO", None, lambda: _eventi(vista="REPARTO"))
            cur.execute("SELECT dbops.fn_pgtap_concedi_azione(%s, 'vedi_agenda_reparto')", [chi])
            self.assertEqual(_eventi(vista="REPARTO"), [], "un evento «solo io» non e' del reparto")
        self._annullata(corpo)
