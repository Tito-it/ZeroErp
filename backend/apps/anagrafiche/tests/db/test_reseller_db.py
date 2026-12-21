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
3) ResellerDbTests.test_il_form_della_nascita_non_propone_il_privato
   D-R-32 (brief §6.6.8): il resolver del ruolo `RE` propone le nature di
   dettaglio che il BB del DB `fn_nature_dettaglio_ammesse_per_ruolo` ammette,
   e nessuna e' un privato; la persona fisica resta fra le nature (la ditta
   individuale), e l'elenco dei ruoli per natura la offre. Caso costruito: col
   flag `privato_ammesso` acceso il privato torna fra le proposte.
4) ResellerDbTests.test_il_privato_non_nasce_reseller
   la nascita su un privato la rifiuta il DB (E_RUOLO_NATURA_NON_AMMESSA, col
   campo della natura): il backend non ricopia la regola.
"""
from __future__ import annotations

import unittest
from datetime import date

from django.db import DatabaseError, connection, transaction

from apps.core.services.error_translator import ErrorTranslator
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

    # 3. Il form della nascita propone cio' che il guard ammette (D-R-32).
    def test_il_form_della_nascita_non_propone_il_privato(self):
        from apps.anagrafiche.db.soggetti_repository import SoggettiRepository
        from apps.core.db.lookup_repository import LookupRepository

        # Le nature di dettaglio che il DB ammette per il reseller, e quali
        # sono un privato: lette dal DB, non scritte qui.
        sql_bb = """
            SELECT n.tipo_soggetto_dettaglio_id,
                   anagrafiche.fn_natura_e_privato(n.tipo_soggetto_dettaglio_id)
              FROM config.tipi_ruoli tr
             CROSS JOIN LATERAL anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo(
                       tr.id, script.fn_data_operativa()) n
             WHERE tr.codice_interno = 'RE' AND n.ammessa
        """
        try:
            with transaction.atomic(), connection.cursor() as cur:
                apri_operatore_con_aree(cur, aree=("anagrafiche",))
                cur.execute(sql_bb)
                ammesse = dict(cur.fetchall())
                self.assertTrue(ammesse)
                self.assertNotIn(True, ammesse.values())

                config = SoggettiRepository().get_config_resolver("RE")
                proposte = {d["id"]: d for d in config["tipi_soggetto_dettaglio"]}
                self.assertEqual(set(proposte), set(ammesse))
                # ⭐ Il riassunto per natura NON e' la regola: la persona fisica
                #    resta (la ditta individuale), il privato no.
                self.assertEqual(
                    set(config["nature_ammesse"]),
                    {d["natura_soggetto"] for d in proposte.values()},
                )
                self.assertIn("PF", config["nature_ammesse"])
                ruoli_pf = LookupRepository().list_tipi_ruoli_per_natura("PF")
                self.assertIn("RE", [r["codice_interno"] for r in ruoli_pf])

                # Caso costruito: il flag acceso, e il privato si propone.
                cur.execute(
                    "UPDATE config.tipi_ruoli SET privato_ammesso = true "
                    " WHERE codice_interno = 'RE'"
                )
                self.assertEqual(cur.rowcount, 1)
                cur.execute(sql_bb)
                col_privato = dict(cur.fetchall())
                self.assertIn(True, col_privato.values())
                config = SoggettiRepository().get_config_resolver("RE")
                self.assertEqual(
                    {d["id"] for d in config["tipi_soggetto_dettaglio"]}, set(col_privato),
                )
                raise Annulla
        except Annulla:
            pass

    # 4. La nascita su un privato: il rifiuto e' del DB, tradotto.
    def test_il_privato_non_nasce_reseller(self):
        try:
            with transaction.atomic(), connection.cursor() as cur:
                svc, _ = self._mondo(cur, "Reseller scrpri")
                cur.execute("SELECT dbops.fn_pgtap_crea_soggetto_pf('Scrprivato')")
                privato_id = str(cur.fetchone()[0])
                cur.execute(
                    "SELECT anagrafiche.fn_natura_e_privato(s.tipo_soggetto_dettaglio_id) "
                    "  FROM anagrafiche.soggetti s WHERE s.id = %s::uuid",
                    [privato_id],
                )
                self.assertIs(cur.fetchone()[0], True)
                with self.assertRaises((DatabaseError, ServiceError)) as ctx, transaction.atomic():
                    svc.crea({"soggetto_id": privato_id, "descrizione": "Reseller privato"})
                api = ErrorTranslator.to_api_error(ctx.exception)
                self.assertEqual("E_RUOLO_NATURA_NON_AMMESSA", api.code, api.message)
                raise Annulla
        except Annulla:
            pass
