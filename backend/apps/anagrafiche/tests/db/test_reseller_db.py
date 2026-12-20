# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il RESELLER sul DATABASE VERO dal service del BB delle
#        specializzazioni (brief-db-reseller §6.5 punto 4): la nascita dalla
#        madre `anagrafiche.fn_crea_reseller` per l'azienda di chi agisce, la
#        lista e il dettaglio da `vw_resellers_dettaglio` con l'azienda e il
#        giudizio `ritirato` del DB, la PATCH del ritiro, la seconda riga per
#        la stessa azienda tradotta. Cio' che i test del service, che mockano
#        il repository, non vedono: la proiezione con `script.fn_e_obsoleto`,
#        l'ordinamento sulla data, il binding della madre.
# Note: ⚠️ Il mondo si COSTRUISCE (operatore della sua azienda), in transazione
#       ANNULLATA. Opt-in `ZEROERP_TEST_DB_E2E=1` (acceso in CI). Lo
#       spegnimento rifiutato del reseller nominato e il ritiro presso
#       un'azienda sola li provano i pgTAP `test-reseller-billing-account-v1` e
#       `test-reseller-per-azienda-v1`.
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) ResellerDbTests.test_nasce_si_elenca_si_ritira
   il reseller nasce acceso, in uso, col codice `RES-` e l'azienda di chi lo
   crea; la lista lo trova e si ordina sulla data del ritiro; la PATCH lo
   ritira (`ritirato` vero dal DB) e lo rimette in uso con `null`.
2) ResellerDbTests.test_seconda_riga_per_la_stessa_azienda_tradotta
   lo stesso soggetto una seconda volta per la stessa azienda:
   E_ANAG_DUPLICATO (vincolo `uq_resellers_ruolo_emittente`).
"""
from __future__ import annotations

import unittest
from datetime import date

from django.db import connection, transaction

from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import Annulla, apri_operatore_con_aree, richiedi_db_provvisto


class ResellerDbTests(unittest.TestCase):
    def setUp(self):
        richiedi_db_provvisto("anagrafiche.fn_crea_reseller(uuid,jsonb,jsonb,jsonb)")

    # Scopo: il service del reseller e il soggetto nuovo, nel contesto di un
    #        operatore costruito con l'area anagrafiche (e la sua azienda).
    @staticmethod
    def _mondo(cur, nome: str):
        from apps.anagrafiche.services.specializzazioni_service import (
            SPEC_RESELLER,
            SpecializzazioniService,
        )

        apri_operatore_con_aree(cur, aree=("anagrafiche",))
        cur.execute("SELECT dbops.fn_pgtap_crea_soggetto_pg(%s)", [nome])
        soggetto_id = str(cur.fetchone()[0])
        cur.execute("SET CONSTRAINTS ALL DEFERRED")
        return SpecializzazioniService(SPEC_RESELLER), soggetto_id

    # 1. Nascita, lista, ritiro e ritorno in uso.
    def test_nasce_si_elenca_si_ritira(self):
        try:
            with transaction.atomic(), connection.cursor() as cur:
                svc, soggetto_id = self._mondo(cur, "Reseller scrres")
                esito = svc.crea({"soggetto_id": soggetto_id, "descrizione": " Rivenditore scrres "})

                d = svc.dettaglio(esito["id"])
                self.assertTrue(d["attivo"])
                self.assertIsNone(d["obsoleto_dal"])
                self.assertIs(d["ritirato"], False)
                self.assertTrue(d["codice"].startswith("RES-"))
                self.assertEqual(d["descrizione"], "Rivenditore scrres")
                self.assertTrue(d["emittente_ragione_sociale"])

                righe, _ = svc.lista(search=d["codice"], order_by="obsoleto_dal", order_dir="asc")
                self.assertEqual([r["id"] for r in righe], [esito["id"]])

                svc.aggiorna(esito["id"], {"obsoleto_dal": "2000-01-01"})
                d = svc.dettaglio(esito["id"])
                self.assertEqual(d["obsoleto_dal"], date(2000, 1, 1))
                self.assertIs(d["ritirato"], True)

                svc.aggiorna(esito["id"], {"obsoleto_dal": None})
                self.assertIs(svc.dettaglio(esito["id"])["ritirato"], False)
                raise Annulla
        except Annulla:
            pass

    # 2. La seconda riga dello stesso soggetto per la stessa azienda.
    def test_seconda_riga_per_la_stessa_azienda_tradotta(self):
        try:
            with transaction.atomic(), connection.cursor() as cur:
                svc, soggetto_id = self._mondo(cur, "Reseller scrdop")
                svc.crea({"soggetto_id": soggetto_id, "descrizione": "Primo"})
                with self.assertRaises(ServiceError) as ctx, transaction.atomic():
                    svc.crea({"soggetto_id": soggetto_id, "descrizione": "Secondo"})
                self.assertEqual(ctx.exception.code, "E_ANAG_DUPLICATO")
                raise Annulla
        except Annulla:
            pass
