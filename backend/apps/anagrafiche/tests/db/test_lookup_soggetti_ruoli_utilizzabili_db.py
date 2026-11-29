# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il lookup soggetti-ruoli con `solo_utilizzabili` propone i soli ruoli
#        che si scelgono per il nuovo, letti da
#        `anagrafiche.vw_soggetti_ruoli_stato.utilizzabile`, e toglie le righe
#        «senza ruolo». Provato sul DATABASE VERO, coi soggetti costruiti.
# Note: D-BE-1 (brief-db-revisione-anagrafiche §28.6 (1)): il picker del
#       vettore della bolla e del PSP del canale proponeva ruoli spenti, che il
#       DB poi rifiutava (`E_DDT_VETTORE_NON_ATTIVO`, `E_ENTE_INCASSO_PSP_SPENTO`).
#       Il filtro e' un `EXISTS` nel ramo SQL della UNION: un mock non lo vede.
#       ⚠️ I soggetti si COSTRUISCONO (`dbops.fn_pgtap_crea_soggetto_pg`, ruoli
#       da `dbops.fn_pgtap_crea_soggetto_ruolo`, la riga del vettore scritta
#       qui), in transazione ANNULLATA. Il predicato della vista (ritiro
#       compreso) lo prova il pgTAP `anagrafiche/test-ruolo-acceso-v1`: qui si
#       prova che il lookup lo legge. Opt-in `ZEROERP_TEST_DB_E2E=1` (acceso in CI).
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) LookupSoggettiRuoliUtilizzabiliDbTests.test_senza_filtro_propone_anche_gli_spenti
2) LookupSoggettiRuoliUtilizzabiliDbTests.test_solo_utilizzabili_toglie_spenti_e_senza_ruolo
3) LookupSoggettiRuoliUtilizzabiliDbTests.test_solo_utilizzabili_col_tipo_vettore
"""
from __future__ import annotations

import unittest

from django.db import connection, transaction

from apps.core.tests.db_e2e import Annulla, richiedi_db_provvisto

# Un termine che sta solo nei soggetti costruiti qui.
_TERMINE = "ZqUtilizzabiliLookup"


class LookupSoggettiRuoliUtilizzabiliDbTests(unittest.TestCase):

    def setUp(self):
        richiedi_db_provvisto()

    # Scopo: i cinque casi col termine, e la ricerca del repository, in una
    #        transazione che si annulla. Restituisce le righe e gli id per nome.
    def _cerca(
        self, *, solo_utilizzabili: bool, tipo_ruolo: str | None = None,
    ) -> tuple[list[dict], dict[str, object]]:
        from apps.anagrafiche.db.soggetti_repository import SoggettiRepository

        esito: dict = {}
        try:
            with transaction.atomic(), connection.cursor() as cur:
                def soggetto(nome: str) -> str:
                    cur.execute(
                        "SELECT dbops.fn_pgtap_crea_soggetto_pg(%s)::text",
                        [f"{_TERMINE} {nome}"],
                    )
                    return cur.fetchone()[0]

                def ruolo(soggetto_id: str, tipo: str) -> int:
                    cur.execute(
                        "SELECT dbops.fn_pgtap_crea_soggetto_ruolo(%s::uuid, %s)",
                        [soggetto_id, tipo],
                    )
                    return cur.fetchone()[0]

                ids: dict[str, object] = {"senza": soggetto("senza ruolo")}
                ids["ve"] = ruolo(soggetto("venditore"), "VE")
                ids["vt_on"] = ruolo(soggetto("vettore acceso"), "VT")
                ids["vt_off"] = ruolo(soggetto("vettore spento"), "VT")
                # Il ruolo VT senza la riga di `vettori`: non e' acceso.
                ids["vt_nudo"] = ruolo(soggetto("vettore nudo"), "VT")
                cur.execute(
                    "INSERT INTO anagrafiche.vettori (soggetto_ruolo_id, descrizione)"
                    " VALUES (%s, %s), (%s, %s)",
                    [ids["vt_on"], f"{_TERMINE} acceso", ids["vt_off"], f"{_TERMINE} spento"],
                )
                cur.execute(
                    "UPDATE anagrafiche.vettori SET attivo = false WHERE soggetto_ruolo_id = %s",
                    [ids["vt_off"]],
                )
                righe, _tot = SoggettiRepository().search_ruoli_lookup(
                    q=_TERMINE, tipo_ruolo=tipo_ruolo, emittente_ids=None, limit=50,
                    solo_utilizzabili=solo_utilizzabili,
                )
                esito.update(righe=righe, ids=ids)
                raise Annulla
        except Annulla:
            pass
        return esito["righe"], esito["ids"]

    # 1. Senza filtro: ci sono tutti, il vettore spento e il nudo compresi, e
    #    la riga «senza ruolo». È la prova che i casi costruiti si vedono.
    def test_senza_filtro_propone_anche_gli_spenti(self):
        righe, ids = self._cerca(solo_utilizzabili=False)
        ruoli = {r["soggetto_ruolo_id"] for r in righe}
        self.assertTrue({ids["ve"], ids["vt_on"], ids["vt_off"], ids["vt_nudo"]} <= ruoli)
        self.assertIn(ids["senza"], {str(r["soggetto_id"]) for r in righe})

    # 2. Con `solo_utilizzabili`: restano il vettore acceso e il venditore (un
    #    tipo senza specializzazione è acceso per costruzione); spariscono lo
    #    spento, il nudo e la riga «senza ruolo».
    def test_solo_utilizzabili_toglie_spenti_e_senza_ruolo(self):
        righe, ids = self._cerca(solo_utilizzabili=True)
        ruoli = {r["soggetto_ruolo_id"] for r in righe}
        self.assertIn(ids["vt_on"], ruoli)
        self.assertIn(ids["ve"], ruoli)
        self.assertNotIn(ids["vt_off"], ruoli)
        self.assertNotIn(ids["vt_nudo"], ruoli)
        self.assertNotIn(None, ruoli)
        self.assertNotIn(ids["senza"], {str(r["soggetto_id"]) for r in righe})

    # 3. Il picker del vettore (tipo VT e solo utilizzabili): il vettore acceso
    #    e basta.
    def test_solo_utilizzabili_col_tipo_vettore(self):
        righe, ids = self._cerca(solo_utilizzabili=True, tipo_ruolo="VT")
        self.assertEqual([r["soggetto_ruolo_id"] for r in righe], [ids["vt_on"]])
