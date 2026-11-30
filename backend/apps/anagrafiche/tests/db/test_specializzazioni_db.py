# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le specializzazioni semplici — vettore e PSP — sul DATABASE VERO, dal
#        service del BB (`SpecializzazioniService`): la nascita dalle madri
#        `anagrafiche.fn_crea_vettore` / `fn_crea_psp`, la lista e il dettaglio
#        dalle viste di dettaglio, la PATCH, e i rifiuti tradotti (doppione,
#        descrizione assente, natura non ammessa).
# Note: ⚠️ Il mondo si COSTRUISCE (operatore e soggetti pgTAP), in transazione
#       ANNULLATA. Opt-in `ZEROERP_TEST_DB_E2E=1` (acceso in CI).
#       T13 di brief-db-revisione-anagrafiche, §31.9 (2026-11-30).
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) SpecializzazioniDbTests.test_vettore_nasce_si_elenca_si_spegne
   il vettore nasce acceso col codice generato e il ruolo VT; il dettaglio e la
   ricerca della lista lo trovano dalla vista; la PATCH cambia descrizione e lo
   spegne.
2) SpecializzazioniDbTests.test_psp_nasce_con_zero_canali
   il PSP nasce su una societa', e la vista gli conta zero canali accesi.
3) SpecializzazioniDbTests.test_doppione_e_descrizione_assente_tradotti
   lo stesso soggetto una seconda volta: E_ANAG_DUPLICATO; la descrizione assente
   in creazione e vuota nella PATCH: E_ANAG_VALIDAZIONE (il NOT NULL del DB).
4) SpecializzazioniDbTests.test_psp_su_persona_fisica_rifiutato_dal_db
   la natura non ammessa la dice il DB alla nascita del ruolo
   (E_RUOLO_NATURA_NON_AMMESSA): il backend non la ricopia.
"""
from __future__ import annotations

import unittest

from django.db import DatabaseError, connection, transaction

from apps.core.services.db_error_fields import structured_db_error_code
from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import Annulla, apri_operatore_costruito, richiedi_db_provvisto


class SpecializzazioniDbTests(unittest.TestCase):
    def setUp(self):
        richiedi_db_provvisto("anagrafiche.fn_crea_vettore(uuid,jsonb,jsonb,jsonb)")

    # Scopo: una societa' nuova, il suo id.
    @staticmethod
    def _societa(cur, nome: str) -> str:
        cur.execute("SELECT dbops.fn_pgtap_crea_soggetto_pg(%s)", [nome])
        return str(cur.fetchone()[0])

    # 1. Il vettore dal service: nascita, dettaglio, lista, PATCH.
    def test_vettore_nasce_si_elenca_si_spegne(self):
        from apps.anagrafiche.services.specializzazioni_service import (
            SPEC_VETTORE,
            SpecializzazioniService,
        )

        svc = SpecializzazioniService(SPEC_VETTORE)
        try:
            with transaction.atomic(), connection.cursor() as cur:
                apri_operatore_costruito(cur)
                soggetto_id = self._societa(cur, "Vettore scrvet")
                cur.execute("SET CONSTRAINTS ALL DEFERRED")

                esito = svc.crea({"soggetto_id": soggetto_id, "descrizione": " Corriere scrvet "})
                cur.execute(
                    "SELECT v.attivo, v.codice IS NOT NULL, v.descrizione, tr.codice_interno"
                    "  FROM anagrafiche.vettori v"
                    "  JOIN anagrafiche.soggetti_ruoli sr ON sr.id = v.soggetto_ruolo_id"
                    "  JOIN config.tipi_ruoli tr ON tr.id = sr.tipo_ruolo_id"
                    " WHERE v.id = %s",
                    [esito["id"]],
                )
                self.assertEqual(cur.fetchone(), (True, True, "Corriere scrvet", "VT"))

                dettaglio = svc.dettaglio(esito["id"])
                self.assertEqual(str(dettaglio["soggetto_id"]), soggetto_id)
                self.assertEqual(dettaglio["soggetto_ruolo_id"], esito["soggetto_ruolo_id"])

                righe, totale = svc.lista(search=dettaglio["codice"])
                self.assertIn(esito["id"], [r["id"] for r in righe])
                self.assertGreaterEqual(totale, 1)

                svc.aggiorna(esito["id"], {"descrizione": "Corriere nuovo", "attivo": False})
                self.assertEqual(
                    (svc.dettaglio(esito["id"])["descrizione"], svc.dettaglio(esito["id"])["attivo"]),
                    ("Corriere nuovo", False),
                )
                righe, _ = svc.lista(search=dettaglio["codice"], attivo=True)
                self.assertNotIn(esito["id"], [r["id"] for r in righe])
                raise Annulla
        except Annulla:
            pass

    # 2. Il PSP dal service: nasce acceso, e nessun canale lo usa.
    def test_psp_nasce_con_zero_canali(self):
        from apps.anagrafiche.services.specializzazioni_service import (
            SPEC_PSP,
            SpecializzazioniService,
        )

        svc = SpecializzazioniService(SPEC_PSP)
        try:
            with transaction.atomic(), connection.cursor() as cur:
                apri_operatore_costruito(cur)
                soggetto_id = self._societa(cur, "PSP scrpsp")
                cur.execute("SET CONSTRAINTS ALL DEFERRED")

                esito = svc.crea({"soggetto_id": soggetto_id, "descrizione": "Prestatore scrpsp"})
                dettaglio = svc.dettaglio(esito["id"])
                self.assertTrue(dettaglio["attivo"])
                self.assertEqual(dettaglio["canali_attivi"], 0)
                self.assertTrue(dettaglio["codice"])
                raise Annulla
        except Annulla:
            pass

    # 3. Il doppione e la descrizione assente: rifiuti del DB, tradotti.
    def test_doppione_e_descrizione_assente_tradotti(self):
        from apps.anagrafiche.services.specializzazioni_service import (
            SPEC_VETTORE,
            SpecializzazioniService,
        )

        svc = SpecializzazioniService(SPEC_VETTORE)
        try:
            with transaction.atomic(), connection.cursor() as cur:
                apri_operatore_costruito(cur)
                soggetto_id = self._societa(cur, "Vettore scrdop")
                cur.execute("SET CONSTRAINTS ALL DEFERRED")
                esito = svc.crea({"soggetto_id": soggetto_id, "descrizione": "Primo"})

                with self.assertRaises(ServiceError) as ctx, transaction.atomic():
                    svc.crea({"soggetto_id": soggetto_id, "descrizione": "Secondo"})
                self.assertEqual(ctx.exception.code, "E_ANAG_DUPLICATO")

                altro = self._societa(cur, "Vettore scrnul")
                with self.assertRaises(ServiceError) as ctx, transaction.atomic():
                    svc.crea({"soggetto_id": altro})
                self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")

                with self.assertRaises(ServiceError) as ctx, transaction.atomic():
                    svc.aggiorna(esito["id"], {"descrizione": "  "})
                self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
                raise Annulla
        except Annulla:
            pass

    # 4. Il PSP su una persona fisica: lo rifiuta il DB, non il backend.
    def test_psp_su_persona_fisica_rifiutato_dal_db(self):
        from apps.anagrafiche.services.specializzazioni_service import (
            SPEC_PSP,
            SpecializzazioniService,
        )

        try:
            with transaction.atomic(), connection.cursor() as cur:
                apri_operatore_costruito(cur)
                cur.execute("SELECT dbops.fn_pgtap_crea_soggetto_pf('Scrpf')")
                soggetto_id = str(cur.fetchone()[0])
                cur.execute("SET CONSTRAINTS ALL DEFERRED")
                with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
                    SpecializzazioniService(SPEC_PSP).crea(
                        {"soggetto_id": soggetto_id, "descrizione": "PSP privato"},
                    )
                self.assertEqual(
                    structured_db_error_code(ctx.exception), "E_RUOLO_NATURA_NON_AMMESSA",
                )
                raise Annulla
        except Annulla:
            pass
