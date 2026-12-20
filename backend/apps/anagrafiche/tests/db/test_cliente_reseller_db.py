# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il reseller del cliente sul DATABASE VERO (brief-db-reseller §6.5,
#        punti 2 e 3, 2026-12-19): il dettaglio del cliente porta il reseller
#        del suo billing account e il motivo del pulsante dalla check del DB,
#        il picker legge `fn_resellers_proponibili`, il verbo
#        `fn_assegna_reseller_billing_account`. Cio' che i test del service,
#        che mockano il repository, non vedono: la SQL del dettaglio con la
#        LATERAL del motivo, i nomi delle colonne del picker, il binding del
#        verbo.
# Note: ⚠️ Il mondo si COSTRUISCE (operatore della sua azienda, cliente dal
#       service, reseller dalla madre `fn_crea_reseller` nel contesto
#       dell'operatore), in transazione ANNULLATA. Opt-in
#       `ZEROERP_TEST_DB_E2E=1` (acceso in CI).
#       ⚠️ I vincoli restano DIFFERITI: il COMMIT non arriva, e gli indirizzi
#       obbligatori del cliente e del reseller non sono l'oggetto del test. I
#       rifiuti del verbo (documenti, famiglia, altra azienda, ritirato) li
#       provano i pgTAP `test-reseller-billing-account-v1` e
#       `test-reseller-per-azienda-v1`.
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) ClienteResellerDbTests.test_cliente_nuovo_senza_reseller_e_cambiabile
   il dettaglio: nessun reseller, `can_cambia_reseller` vero e motivo nullo
   (il cliente non ha documenti).
2) ClienteResellerDbTests.test_picker_dare_e_togliere
   il picker propone il reseller dell'azienda; il verbo lo da' (1 billing
   account), il dettaglio ne porta codice e descrizione; ridarlo non scrive
   niente (0); `None` lo toglie.
"""
from __future__ import annotations

import unittest

from django.db import connection, transaction

from apps.core.tests.db_e2e import Annulla, apri_operatore_con_aree, richiedi_db_provvisto


class ClienteResellerDbTests(unittest.TestCase):
    def setUp(self):
        richiedi_db_provvisto("anagrafiche.fn_resellers_proponibili(bigint)")

    # Scopo: un cliente manuale dal service, nel contesto di un operatore
    #        costruito con l'area anagrafiche; ritorna l'id del cliente.
    @staticmethod
    def _cliente(cur) -> int:
        from apps.anagrafiche.services.clienti_service import ClientiService

        apri_operatore_con_aree(cur, aree=("anagrafiche",))
        cur.execute(
            "CREATE TEMP TABLE _mondo AS "
            "SELECT m.* FROM dbops.fn_pgtap_crea_mondo_cliente('RESCLI') m"
        )
        cur.execute(
            "SELECT ba.categoria_cliente_id"
            "  FROM _mondo m"
            "  JOIN anagrafiche.billing_account ba ON ba.id = m.billing_account_id"
        )
        (categoria_id,) = cur.fetchone()
        cur.execute("SELECT id FROM config.utilities WHERE NOT richiede_pdp ORDER BY id LIMIT 1")
        riga = cur.fetchone()
        if riga is None:
            raise unittest.SkipTest("nessuna utility senza PDP a catalogo")
        cur.execute("SELECT dbops.fn_pgtap_crea_soggetto_pg('Cliente rescli')")
        soggetto_id = str(cur.fetchone()[0])
        cur.execute("SET CONSTRAINTS ALL DEFERRED")
        esito = ClientiService().crea_cliente({
            "soggetto_id": soggetto_id, "utility_id": riga[0],
            "ba_categoria_cliente_id": categoria_id, "servizio_da_fatturare": False,
        })
        return int(esito["id"])

    # Scopo: il soggetto del reseller. ⚠️ Si costruisce PRIMA del cliente: il
    #        builder chiude la sua finestra con `SET CONSTRAINTS ALL IMMEDIATE`,
    #        e dopo il cliente giudicherebbe i suoi indirizzi obbligatori.
    @staticmethod
    def _soggetto_reseller(cur) -> str:
        cur.execute("SELECT dbops.fn_pgtap_crea_soggetto_pg('Reseller rescli')")
        return str(cur.fetchone()[0])

    # Scopo: un reseller dell'azienda di chi agisce, dalla madre del DB.
    @staticmethod
    def _reseller(cur, soggetto_id: str) -> int:
        cur.execute(
            "SELECT reseller_id FROM anagrafiche.fn_crea_reseller("
            "  %s::uuid, jsonb_build_object('descrizione', 'Reseller rescli'))",
            [soggetto_id],
        )
        return int(cur.fetchone()[0])

    # 1. Il cliente appena nato non ha reseller, e si puo' dargliene uno.
    def test_cliente_nuovo_senza_reseller_e_cambiabile(self):
        from apps.anagrafiche.services.clienti_service import ClientiService

        try:
            with transaction.atomic(), connection.cursor() as cur:
                cliente_id = self._cliente(cur)
                dettaglio = ClientiService().get_cliente(cliente_id)
                self.assertIsNone(dettaglio["ba_reseller_id"])
                self.assertIsNone(dettaglio["ba_reseller_codice"])
                self.assertTrue(dettaglio["can_cambia_reseller"])
                self.assertIsNone(dettaglio["can_cambia_reseller_reason"])
                self.assertIsNone(dettaglio["can_cambia_reseller_reason_key"])
                raise Annulla
        except Annulla:
            pass

    # 2. Il picker propone il reseller dell'azienda; il verbo lo da' e lo toglie.
    def test_picker_dare_e_togliere(self):
        from apps.anagrafiche.services.clienti_service import ClientiService

        try:
            with transaction.atomic(), connection.cursor() as cur:
                soggetto_reseller = self._soggetto_reseller(cur)
                cliente_id = self._cliente(cur)
                reseller_id = self._reseller(cur, soggetto_reseller)
                svc = ClientiService()

                proposti = svc.lookup_resellers(cliente_id)
                self.assertIn(reseller_id, [r["id"] for r in proposti])
                self.assertEqual(
                    set(proposti[0]), {"id", "codice", "descrizione"},
                    "le colonne del picker sono il contratto del FE",
                )

                esito = svc.assegna_reseller(cliente_id, {"reseller_id": reseller_id})
                self.assertEqual(esito, {"billing_account_aggiornati": 1})
                dettaglio = svc.get_cliente(cliente_id)
                self.assertEqual(dettaglio["ba_reseller_id"], reseller_id)
                self.assertEqual(dettaglio["ba_reseller_descrizione"], "Reseller rescli")
                self.assertTrue(dettaglio["ba_reseller_codice"])

                # Ridarlo non scrive niente: il verbo conta i BA cambiati.
                self.assertEqual(
                    svc.assegna_reseller(cliente_id, {"reseller_id": reseller_id}),
                    {"billing_account_aggiornati": 0},
                )

                esito = svc.assegna_reseller(cliente_id, {"reseller_id": None})
                self.assertEqual(esito, {"billing_account_aggiornati": 1})
                self.assertIsNone(svc.get_cliente(cliente_id)["ba_reseller_id"])
                raise Annulla
        except Annulla:
            pass
