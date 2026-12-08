# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il lotto di fatturazione regge il rifiuto di UNA sua fattura al
#        cancello dell'emissione (GR-I-3, censimento F del
#        brief-db-accessi-area-clienti §5.15.16, punto 23, 2026-12-08), sul
#        DATABASE VERO: l'allineamento delle fatture allo step
#        (`VenditePipelineRepository.sync_lotto_fatture_stato` →
#        `vendite.fn_sync_lotto_fatture_stato`) incontra la fattura di un
#        soggetto da verificare, il guard dello stato la rifiuta
#        (`script.fn_check_fattura_emettibile`), e il runner traduce il rifiuto
#        nel codice di dominio (`LottoPipelineRunner._errore_di_dominio_dal_database`,
#        lo stesso ramo del giro vero), non in `E_PIPELINE`.
# Note: ⭐ Il caso si COSTRUISCE (regola zero): due fatture della stessa azienda
#       e di due clienti (`dbops.fn_pgtap_crea_fattura`), complete come le lascia
#       lo step DRAFT (riga con l'aliquota, indirizzi e intestazione dai building
#       block della pipeline), in un lotto (`dbops.fn_pgtap_crea_lotto` e il
#       ponte); il segno lo accende `dbops.fn_pgtap_segna_da_verificare`, come
#       la conferma di un'iscrizione.
#       ⚠️ I costruttori escono coi vincoli IMMEDIATE: si chiamano tutti in
#       testa, poi si torna a DEFERRED come nella transazione vera dello step
#       (la coerenza lotto ↔ fatture e' un CONSTRAINT TRIGGER differito, e qui
#       lo stato del lotto non avanza: il test prova l'allineamento, non lo step).
#       Transazione ANNULLATA. Opt-in `ZEROERP_TEST_DB_E2E=1` (acceso in CI).
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) LottoSoggettoDaVerificareDbTests.test_una_fattura_ferma_lo_step — l'allineamento a EMESSA
   si ferma con `E_FATTURA_SOGGETTO_DA_VERIFICARE` (tradotto dal ramo del runner, non
   `E_PIPELINE`); tutte e due le fatture restano in bozza, anche quella del cliente verificato
2) LottoSoggettoDaVerificareDbTests.test_dopo_la_verifica_il_rilancio_passa — l'operatore
   verifica il soggetto (`SoggettiService.verifica_soggetto`), e lo stesso allineamento porta
   le due fatture in EMESSA
"""
from __future__ import annotations

import unittest

from django.db import DatabaseError, connection, transaction

from apps.anagrafiche.services.soggetti_service import SoggettiService
from apps.core.tests.db_e2e import apri_transazione_annullata, richiedi_db_provvisto
from apps.vendite.db.pipeline_repository import VenditePipelineRepository
from apps.vendite.services.pipeline_runner import LottoPipelineRunner


class LottoSoggettoDaVerificareDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        # Un DB indietro fallisce sull'oggetto mancante, non su un'attesa.
        richiedi_db_provvisto("dbops.fn_pgtap_segna_da_verificare(uuid)")

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        self.repo = VenditePipelineRepository()
        with connection.cursor() as cur:
            # La prima fattura apre azienda e operatore; la seconda li riusa,
            # con un cliente nuovo.
            cur.execute(
                "SELECT fattura_id, billing_account_id, auth_user_id, tipo_doc_fiscale_id"
                "  FROM dbops.fn_pgtap_crea_fattura('BE F23 da verificare')"
            )
            self.fattura_dv, ba_dv, operatore, tipo_doc = cur.fetchone()
            cur.execute(
                "SELECT fattura_id FROM dbops.fn_pgtap_crea_fattura('BE F23 verificato')"
            )
            self.fattura_ok = cur.fetchone()[0]
            cur.execute(
                "SELECT lotto_id FROM dbops.fn_pgtap_crea_lotto('BE F23', 'DRAFT', %s, %s)",
                [ba_dv, tipo_doc],
            )
            self.lotto_id = cur.fetchone()[0]
            # Il livello che la verifica chiede sul cliente (test 2).
            cur.execute(
                "SELECT dbops.fn_pgtap_concedi_livello_area(%s, 'anagrafiche',"
                " 'TUTTO'::config.livello_accesso)",
                [operatore],
            )
            cur.execute(
                "SELECT sr.soggetto_id::text"
                "  FROM anagrafiche.billing_account ba"
                "  JOIN anagrafiche.soggetti_ruoli sr ON sr.id = ba.soggetto_ruolo_id"
                " WHERE ba.id = %s",
                [ba_dv],
            )
            self.soggetto_dv = cur.fetchone()[0]
            cur.execute("SELECT dbops.fn_pgtap_segna_da_verificare(%s::uuid)", [self.soggetto_dv])
            cur.execute("SET CONSTRAINTS ALL DEFERRED")
            for fattura_id in (self.fattura_dv, self.fattura_ok):
                # Complete come le lascia lo step DRAFT: al cancello parla solo
                # il soggetto. Nessuna funzione DB scrive le righe della fattura.
                cur.execute(
                    "INSERT INTO vendite.fatture_righe (fattura_id, riga_nr, descrizione, qta,"
                    "       prezzo_unitario, imponibile_riga, competenza_dal, competenza_al, iva_id)"
                    " VALUES (%s, 1, 'BE F23', 1, 10.00, 10.00, script.fn_data_operativa(),"
                    "         script.fn_data_operativa(),"
                    "         (SELECT i.id FROM config.iva i WHERE i.attivo ORDER BY i.id LIMIT 1))",
                    [fattura_id],
                )
                cur.execute(
                    "SELECT vendite.fn_snapshot_indirizzi_fattura(%s),"
                    "       vendite.fn_snapshot_intestazione_fattura(%s)",
                    [fattura_id, fattura_id],
                )
                cur.execute(
                    "INSERT INTO vendite.fatturazione_lotti_fatture (lotto_id, fattura_id)"
                    " VALUES (%s, %s)",
                    [self.lotto_id, fattura_id],
                )
            cur.execute("SELECT id FROM config.stati_doc_fiscale WHERE codice_interno = 'EMESSA'")
            self.emessa = cur.fetchone()[0]

    def _stati(self) -> dict[int, int]:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT id, stato_doc_fiscale_id FROM vendite.fatture WHERE id IN (%s, %s)",
                [self.fattura_dv, self.fattura_ok],
            )
            return dict(cur.fetchall())

    def _allinea(self) -> None:
        with transaction.atomic():
            self.repo.sync_lotto_fatture_stato(
                lotto_id=self.lotto_id, stato_doc_fiscale_id=self.emessa,
            )

    def test_una_fattura_ferma_lo_step(self) -> None:
        bozza = self._stati()
        with self.assertRaises(DatabaseError) as ctx:
            self._allinea()
        dominio = LottoPipelineRunner._errore_di_dominio_dal_database(
            ctx.exception, lotto_id=self.lotto_id, tipo_lotto="MASSIVO",
        )
        self.assertIsNotNone(dominio, "il rifiuto sarebbe diventato E_PIPELINE")
        assert dominio is not None
        self.assertEqual("E_FATTURA_SOGGETTO_DA_VERIFICARE", dominio.code, dominio.message)
        # Lo step si ferma intero: nessuna delle due fatture avanza.
        self.assertEqual(bozza, self._stati())
        self.assertNotIn(self.emessa, bozza.values())

    def test_dopo_la_verifica_il_rilancio_passa(self) -> None:
        self.assertEqual({"verificato": True}, SoggettiService().verifica_soggetto(self.soggetto_dv))
        self._allinea()
        self.assertEqual(
            {self.fattura_dv: self.emessa, self.fattura_ok: self.emessa}, self._stati(),
        )
