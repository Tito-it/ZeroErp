# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il consumo del plafond lascia la fattura COERENTE CON LE SUE RIGHE, sul
#        DATABASE VERO (K-19 di brief-db-fattura-numerata-non-inviata §13.9,
#        2026-12-25). Riepilogo IVA, totali e rate nascono nello step EMESSA,
#        quando la riga ha ancora l'IVA del titolo; il consumo gira dopo e puo'
#        portarla all'ordinaria. Senza un ricalcolo la fattura si numera con
#        l'imposta vecchia, e la numerazione non lo vede: confronta riepilogo,
#        testata e rate fra loro, mai con le righe.
# Note: ⭐ Il caso si COSTRUISCE (regola zero): cliente, articolo al 22%, titolo
#       con plafond, fattura portata in EMESSA dall'allineamento della
#       pipeline, e gli
#       stessi due task dello step EMESSA. Il confronto e' con le RIGHE, scritto
#       qui da capo: chiederlo al riepilogo direbbe che il riepilogo e' uguale
#       a se' stesso.
#       Transazione ANNULLATA. Opt-in `ZEROERP_TEST_DB_E2E=1` (acceso in CI).
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) PlafondRicalcoloDbTests.test_copertura_parziale — capienza 400 su 1000: la riga si spezza,
   e riepilogo, totali e rate portano l'imposta sui 600 scoperti
2) PlafondRicalcoloDbTests.test_capienza_finita — un'altra fattura dello stesso lotto ha preso
   tutto il plafond: la seconda va per intero all'ordinaria, e i suoi importi la seguono
3) PlafondRicalcoloDbTests.test_copertura_piena_non_tocca_le_rate — l'IVA non cambia: le rate
   restano le stesse righe, con lo stesso id
4) PlafondRicalcoloDbTests.test_la_fattura_ricalcolata_si_numera — dopo il consumo la fattura
   passa le verifiche della numerazione e prende il numero
5) PlafondRicalcoloDbTests.test_un_rifiuto_annulla_anche_il_consumo — se le rate non si possono
   rifare, il giro si ferma col codice del database e non resta ne' plafond consumato ne' riga
   spezzata
"""
from __future__ import annotations

import unittest
from decimal import Decimal
from typing import Any

from django.db import DatabaseError, connection

from apps.core.tests.db_e2e import apri_transazione_annullata, richiedi_db_provvisto
from apps.vendite.db.pipeline_repository import VenditePipelineRepository
from apps.vendite.services.plafond_fattura_service import PlafondFatturaService


class PlafondRicalcoloDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto("vendite.fn_ricalcola_fattura(bigint)")

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        self.repo = VenditePipelineRepository()
        mondo = self._una(
            "SELECT billing_account_id, cliente_soggetto_id::text"
            "  FROM dbops.fn_pgtap_crea_mondo_cliente('BE K19')"
        )
        self.ba, self.soggetto = mondo
        self.iva_ord = self._una(
            "SELECT i.id FROM config.iva i WHERE i.attivo"
            "   AND config.fn_get_aliquota_iva(i.id, NULL) = 22 ORDER BY i.id LIMIT 1"
        )[0]
        self.iva_titolo = self._una(
            "SELECT i.id FROM config.iva i WHERE i.attivo"
            "   AND config.fn_get_aliquota_iva(i.id, NULL) = 0 ORDER BY i.id LIMIT 1"
        )[0]
        self.articolo = self._una("SELECT dbops.fn_pgtap_crea_articolo('BE-K19')")[0]
        self._esegui(
            "UPDATE catalogo.articoli SET iva_id = %s WHERE id = %s",
            [self.iva_ord, self.articolo],
        )
        self.termine = self._una(
            "SELECT id FROM config.termini_pagamento"
            " WHERE attivo AND numero_rate = 2 ORDER BY id LIMIT 1"
        )[0]

    # Scopo: una riga di risultato.
    def _una(self, sql: str, params: list[Any] | None = None) -> tuple[Any, ...]:
        with connection.cursor() as cur:
            cur.execute(sql, params or [])
            riga = cur.fetchone()
        assert riga is not None, sql
        return riga

    # Scopo: una scrittura della fixture.
    def _esegui(self, sql: str, params: list[Any] | None = None) -> None:
        with connection.cursor() as cur:
            cur.execute(sql, params or [])

    # Scopo: le fatture del lotto come le lascia lo step EMESSA: una riga da
    #        1000 con l'IVA del titolo, stato EMESSA, riepilogo, totali e rate
    #        scritti dagli stessi due task della pipeline.
    def _lotto_emesso(self, *, quante: int, plafond: str) -> tuple[int, list[int]]:
        fatture = [
            self._una(
                "SELECT fattura_id FROM dbops.fn_pgtap_crea_fattura("
                " %s, 'DRAFT', %s, p_termine_pagamento_id => %s)",
                [f"BE K19 {n}", self.ba, self.termine],
            )[0]
            for n in range(quante)
        ]
        lotto = self._una(
            "SELECT lotto_id FROM dbops.fn_pgtap_crea_lotto('BE K19', 'DRAFT', %s,"
            " (SELECT tipo_doc_fiscale_id FROM vendite.fatture WHERE id = %s))",
            [self.ba, fatture[0]],
        )[0]
        self._esegui("SET CONSTRAINTS ALL DEFERRED")
        self._esegui(
            "INSERT INTO anagrafiche.soggetti_titoli_iva"
            "       (soggetto_id, emittente_fiscale_id, tipo_titolo_iva_id, iva_id,"
            "        ambito, valido_dal, valido_al, protocollo, plafond)"
            " SELECT %s::uuid, anagrafiche.fn_get_emittente_fiscale_pk(%s),"
            "        (SELECT id FROM config.tipi_titolo_iva WHERE codice_interno = 'INTENTO'),"
            "        %s, 'TUTTO', script.fn_data_operativa(), script.fn_data_operativa(),"
            "        'BE-K19', %s",
            [self.soggetto, self.ba, self.iva_titolo, Decimal(plafond)],
        )
        for fattura in fatture:
            self._esegui(
                "INSERT INTO vendite.fatture_righe"
                "       (fattura_id, riga_nr, articolo_id, descrizione, uom_id, qta,"
                "        prezzo_unitario, iva_id, competenza_dal, competenza_al)"
                " SELECT %s, 1, a.id, 'BE K19', a.uom_id, 10, 100, %s,"
                "        script.fn_data_operativa(), script.fn_data_operativa()"
                "   FROM catalogo.articoli a WHERE a.id = %s",
                [fattura, self.iva_titolo, self.articolo],
            )
            self._esegui(
                "SELECT vendite.fn_snapshot_indirizzi_fattura(%s),"
                "       vendite.fn_snapshot_intestazione_fattura(%s)",
                [fattura, fattura],
            )
            self._esegui(
                "INSERT INTO vendite.fatturazione_lotti_fatture (lotto_id, fattura_id)"
                " VALUES (%s, %s)",
                [lotto, fattura],
            )
        # Come lo step: allinea le fatture. Il lotto non avanza, e la coerenza
        # lotto ↔ fatture e' un vincolo differito che qui non si chiude mai.
        self.repo.sync_lotto_fatture_stato(
            lotto_id=lotto,
            stato_doc_fiscale_id=self._una(
                "SELECT id FROM config.stati_doc_fiscale WHERE codice_interno = 'EMESSA'"
            )[0],
        )
        self.repo.run_ricalcola_iva_lotto_task(lotto_id=lotto)
        esito = self.repo.run_genera_scadenze_lotto_task(lotto_id=lotto)
        self.assertEqual(0, esito["failed_rows"], esito)
        for fattura in fatture:
            # Il punto di partenza: tutto sotto il titolo, imposta zero.
            self.assertEqual(
                (Decimal("0.00"), Decimal("1000.00"), Decimal("1000.00")),
                self._importi(fattura),
            )
        return lotto, fatture

    # Scopo: imposta di testata, totale a pagare e somma delle rate.
    def _importi(self, fattura: int) -> tuple[Decimal, Decimal, Decimal]:
        return self._una(  # type: ignore[return-value]
            "SELECT f.imposta_tot, f.totale_a_pagare,"
            "       (SELECT COALESCE(sum(s.importo), 0) FROM vendite.fatture_scadenze s"
            "         WHERE s.fattura_id = f.id)"
            "  FROM vendite.fatture f WHERE f.id = %s",
            [fattura],
        )

    # Scopo: per codice IVA, l'imponibile secondo le RIGHE e secondo il RIEPILOGO.
    def _per_iva(self, fattura: int, tabella: str, colonna: str) -> dict[int, Decimal]:
        with connection.cursor() as cur:
            cur.execute(
                f"SELECT iva_id, sum({colonna}) FROM vendite.{tabella}"
                " WHERE fattura_id = %s GROUP BY iva_id",
                [fattura],
            )
            return dict(cur.fetchall())

    # Scopo: il riepilogo dice le stesse cose delle righe, e i totali e le rate
    #        portano l'imposta attesa.
    def _assert_coerente(
        self, fattura: int, *, scoperto: str, imposta: str, totale: str
    ) -> None:
        righe = self._per_iva(fattura, "fatture_righe", "imponibile_riga")
        self.assertEqual(Decimal(scoperto), righe.get(self.iva_ord, Decimal(0)))
        self.assertEqual(
            righe, self._per_iva(fattura, "fatture_riepiloghi_iva", "imponibile"),
            "il riepilogo IVA non e' quello delle righe",
        )
        self.assertEqual(
            (Decimal(imposta), Decimal(totale), Decimal(totale)), self._importi(fattura),
        )

    def _rate(self, fattura: int) -> list[tuple[Any, ...]]:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT id, importo FROM vendite.fatture_scadenze"
                " WHERE fattura_id = %s ORDER BY numero_rata",
                [fattura],
            )
            return cur.fetchall()

    def test_copertura_parziale(self) -> None:
        lotto, (fattura,) = self._lotto_emesso(quante=1, plafond="400")
        esito = PlafondFatturaService(self.repo).consuma_lotto(lotto)
        self.assertEqual(1, esito["righe_spezzate"], esito)
        self._assert_coerente(fattura, scoperto="600", imposta="132.00", totale="1132.00")
        self.assertEqual(2, len(self._rate(fattura)))

    def test_capienza_finita(self) -> None:
        lotto, (prima, seconda) = self._lotto_emesso(quante=2, plafond="1000")
        PlafondFatturaService(self.repo).consuma_lotto(lotto)
        self._assert_coerente(prima, scoperto="0", imposta="0.00", totale="1000.00")
        self._assert_coerente(seconda, scoperto="1000", imposta="220.00", totale="1220.00")

    def test_copertura_piena_non_tocca_le_rate(self) -> None:
        lotto, (fattura,) = self._lotto_emesso(quante=1, plafond="5000")
        rate = self._rate(fattura)
        esito = PlafondFatturaService(self.repo).consuma_lotto(lotto)
        self.assertEqual(1, esito["movimenti"], esito)
        self.assertEqual(rate, self._rate(fattura))
        self._assert_coerente(fattura, scoperto="0", imposta="0.00", totale="1000.00")

    def test_la_fattura_ricalcolata_si_numera(self) -> None:
        lotto, (fattura,) = self._lotto_emesso(quante=1, plafond="400")
        PlafondFatturaService(self.repo).consuma_lotto(lotto)
        self._esegui("SELECT vendite.fn_assign_numero_fattura(%s)", [fattura])
        numero, imposta = self._una(
            "SELECT numero, imposta_tot FROM vendite.fatture WHERE id = %s", [fattura],
        )
        self.assertIsNotNone(numero)
        self.assertEqual(Decimal("132.00"), imposta)

    def test_un_rifiuto_annulla_anche_il_consumo(self) -> None:
        lotto, (fattura,) = self._lotto_emesso(quante=1, plafond="400")
        rate = self._rate(fattura)
        # Un rifiuto vero del generatore delle rate: la testata ha perso il termine.
        self._esegui(
            "UPDATE vendite.fatture SET termine_pagamento_id = NULL WHERE id = %s", [fattura],
        )
        with self.assertRaises(DatabaseError) as ctx:
            PlafondFatturaService(self.repo).consuma_lotto(lotto)
        self.assertEqual(
            "E_SCADENZE_TERMINE_MANCANTE",
            getattr(getattr(ctx.exception.__cause__, "diag", None), "constraint_name", None),
        )
        self.assertEqual(rate, self._rate(fattura))
        self._assert_coerente(fattura, scoperto="0", imposta="0.00", totale="1000.00")
        self.assertEqual(
            (0,),
            self._una(
                "SELECT count(*) FROM anagrafiche.soggetti_titoli_iva_movimenti"
                " WHERE fattura_id = %s", [fattura],
            ),
        )
