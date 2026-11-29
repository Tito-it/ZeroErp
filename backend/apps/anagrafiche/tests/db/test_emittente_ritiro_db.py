# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il ritiro dell'azienda (emittente fiscale) dal backend VERO sul DB vero
#        (giro T12 di brief-db-revisione-anagrafiche, §27.7): la PATCH di
#        `obsoleto_dal`, il `ritirato` calcolato dal DB nel dettaglio e nel
#        lookup, la capability `can_attivare` delle utility, il riepilogo che
#        spegne «Rendi predefinita», il rifiuto del gestore globale.
# Note: ⭐ PERCHE' SUL DB. `ritirato` e' `script.fn_e_obsoleto` alla data
#       operativa, e i due rifiuti (gestore globale, spegnimento di un'azienda
#       in uso) sono trigger: un mock non ne vede nessuno.
#       Il mondo si COSTRUISCE: due aziende da `dbops.fn_pgtap_crea_emittente_operatore`;
#       il gestore globale si sposta sulla SECONDA, cosi' la prima si ritira
#       qualunque sia la predefinita del DB (su un DB vuoto la prima azienda
#       nata prende il gestore dal bootstrap). Le date le da' il DB
#       (`script.fn_data_operativa`), non l'orologio di Python.
#       Opt-in `ZEROERP_TEST_DB_E2E=1`.
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) EmittenteRitiroDbTests.test_ritiro_e_riapertura — la data di oggi ritira (dettaglio,
   lista e lookup dicono `ritirato`), `null` riapre
2) EmittenteRitiroDbTests.test_ritiro_programmato — una data futura non ritira oggi, ma
   spegne gia' «Rendi predefinita» (riepilogo)
3) EmittenteRitiroDbTests.test_utility_non_si_attiva_sull_azienda_ritirata — `can_attivare`
   vero prima, falso dopo il ritiro
4) EmittenteRitiroDbTests.test_data_malformata — 400 sul campo, prima del DB
5) EmittenteRitiroDbTests.test_gestore_globale_non_si_ritira — la data sull'azienda del
   gestore e' `E_EMITTENTE_RITIRO_GESTORE_GLOBALE`; il gestore non si sposta su
   un'azienda con la data
6) EmittenteRitiroDbTests.test_spenta_in_uso_si_ritira — `attivo = false` su un'azienda
   in uso e' `E_ATTIVO_BLOCK_SI_RITIRA`
7) EmittenteRitiroDbTests.test_riepilogo_azienda_che_non_ce — il riepilogo di un ruolo
   senza azienda e' `None` (la query parte dall'azienda), non un `assert`
"""
from __future__ import annotations

import unittest

from django.db import DatabaseError, connection, transaction

from apps.amm_software.db.amm_software_repository import AmmSoftwareRepository
from apps.anagrafiche.db.emittenti_fiscali_repository import (
    EmittentiFiscaliBillingAccountRepository,
)
from apps.anagrafiche.services.emittenti_fiscali_service import (
    EmittentiFiscaliBillingAccountService,
    EmittentiFiscaliService,
    EmittentiFiscaliUtilitiesService,
)
from apps.core.services.db_error_fields import structured_db_error_code
from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import (
    apri_super_admin_costruito,
    apri_transazione_annullata,
    richiedi_db_provvisto,
)


class EmittenteRitiroDbTests(unittest.TestCase):

    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto("anagrafiche.trgfn_emittenti_fiscali_guard_ritiro_gestore()")

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        with connection.cursor() as cur:
            cur.execute(
                "SELECT emittente_fiscale_id, soggetto_ruolo_id"
                "  FROM dbops.fn_pgtap_crea_emittente_operatore('RIT')"
            )
            emittente_id, sr_id = cur.fetchone()
            self.emittente_id, self.sr_id = int(emittente_id), int(sr_id)
            cur.execute(
                "SELECT emittente_fiscale_id, soggetto_ruolo_id"
                "  FROM dbops.fn_pgtap_crea_emittente_operatore('RIG')"
            )
            altra_id, altra_sr = cur.fetchone()
            self.altra_id, self.altra_sr = int(altra_id), int(altra_sr)
            cur.execute(
                "SELECT script.fn_data_operativa(), script.fn_data_operativa() + 30"
            )
            self.oggi, self.fra_un_mese = cur.fetchone()
            apri_super_admin_costruito(cur, etichetta="ritiro emittente admin")
        # Il gestore globale sull'ALTRA azienda: la prima si puo' ritirare.
        EmittentiFiscaliBillingAccountRepository().imposta_predefinita(self.altra_sr)
        self.svc = EmittentiFiscaliService()

    def _ritira(self, data) -> None:
        self.svc.update_emittente(
            self.emittente_id, {"obsoleto_dal": None if data is None else data.isoformat()},
        )

    def _dal_lookup(self) -> dict:
        (riga,) = [r for r in AmmSoftwareRepository().list_emittenti_fiscali()
                   if r["id"] == self.emittente_id]
        return riga

    def test_ritiro_e_riapertura(self) -> None:
        self._ritira(self.oggi)
        dettaglio = self.svc.get_emittente(self.emittente_id)
        self.assertEqual(self.oggi.isoformat(), dettaglio["obsoleto_dal"])
        self.assertTrue(dettaglio["ritirato"])
        # La lista cercata per codice: la riga c'e' sempre, qualunque sia il
        # numero di aziende del DB (una pagina fissa la perdeva in silenzio).
        righe, _ = self.svc.list_emittenti_fiscali(search=dettaglio["codice"], limit=50)
        (in_lista,) = [r for r in righe if r["id"] == self.emittente_id]
        self.assertEqual(self.oggi.isoformat(), in_lista["obsoleto_dal"])
        self.assertTrue(in_lista["ritirato"])
        # Il lookup porta ANCHE la ritirata (l'azienda di lavoro ha un nome).
        self.assertTrue(self._dal_lookup()["ritirato"])

        self._ritira(None)
        dettaglio = self.svc.get_emittente(self.emittente_id)
        self.assertIsNone(dettaglio["obsoleto_dal"])
        self.assertFalse(dettaglio["ritirato"])
        self.assertFalse(self._dal_lookup()["ritirato"])

    def test_ritiro_programmato(self) -> None:
        ba = EmittentiFiscaliBillingAccountService()
        self.assertFalse(ba.summary_mapping(self.emittente_id)["emittente_con_data_ritiro"])
        self._ritira(self.fra_un_mese)
        self.assertFalse(self.svc.get_emittente(self.emittente_id)["ritirato"])
        self.assertTrue(ba.summary_mapping(self.emittente_id)["emittente_con_data_ritiro"])

    def test_utility_non_si_attiva_sull_azienda_ritirata(self) -> None:
        utilities = EmittentiFiscaliUtilitiesService()
        gestite = [r for r in utilities.list_records(self.emittente_id) if r["gestita"]]
        if not gestite:
            self.skipTest("la matrice non ammette nessuna utility per EF su questo DB")
        riga = gestite[0]
        # Tolta la riga (nessun billing account la usa), l'utility e' attivabile.
        utilities.elimina_record(self.emittente_id, riga["record_id"])
        prima = {r["utility_id"]: r for r in utilities.list_records(self.emittente_id)}
        self.assertTrue(prima[riga["utility_id"]]["can_attivare"])

        self._ritira(self.oggi)
        dopo = {r["utility_id"]: r for r in utilities.list_records(self.emittente_id)}
        self.assertFalse(dopo[riga["utility_id"]]["can_attivare"])

    def test_data_malformata(self) -> None:
        with self.assertRaises(ServiceError) as ctx:
            self.svc.update_emittente(self.emittente_id, {"obsoleto_dal": "31-02-2026"})
        self.assertEqual("E_ANAG_VALIDAZIONE", ctx.exception.code)

    def test_gestore_globale_non_si_ritira(self) -> None:
        # Sull'azienda del gestore la data e' rifiutata, anche futura.
        with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
            self.svc.update_emittente(
                self.altra_id, {"obsoleto_dal": self.fra_un_mese.isoformat()},
            )
        self.assertEqual(
            "E_EMITTENTE_RITIRO_GESTORE_GLOBALE", structured_db_error_code(ctx.exception),
        )
        # E il gestore non si sposta su un'azienda con la data.
        self._ritira(self.fra_un_mese)
        with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
            EmittentiFiscaliBillingAccountRepository().imposta_predefinita(self.sr_id)
        self.assertEqual(
            "E_EMITTENTE_RITIRO_GESTORE_GLOBALE", structured_db_error_code(ctx.exception),
        )

    def test_spenta_in_uso_si_ritira(self) -> None:
        # L'azienda costruita ha l'operatore e le utility: e' in uso.
        with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
            self.svc.update_emittente(self.emittente_id, {"attivo": False})
        self.assertEqual("E_ATTIVO_BLOCK_SI_RITIRA", structured_db_error_code(ctx.exception))

    def test_riepilogo_azienda_che_non_ce(self) -> None:
        with connection.cursor() as cur:
            cur.execute("SELECT COALESCE(MAX(soggetto_ruolo_id), 0) + 1000"
                        "  FROM anagrafiche.emittenti_fiscali")
            (assente,) = cur.fetchone()
        self.assertIsNone(
            EmittentiFiscaliBillingAccountRepository().summary_by_emittente(int(assente)))
