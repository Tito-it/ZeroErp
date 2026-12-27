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
6) PlafondRicalcoloDbTests.test_kit — i pezzi si spezzano insieme: ogni meta' dice gli stessi kit,
   e riepilogo, totali, rate e numerazione tornano su importi che non dividono tondo
7) PlafondRicalcoloDbTests.test_fondo_e_arrotondamento — il fondo gia' applicato resta uno, e il
   saldo d'ambito resta la somma dei contributi (precedente piu' attuale) delle fatture; il
   modello standard stampa le due voci e il totale a pagare (forma 8)
8) PlafondRicalcoloDbTests.test_rata_impegnata_ferma_il_giro — un incasso sulla rata:
   E_SCADENZE_RATE_IMPEGNATE, e niente di scritto
9) PlafondRicalcoloDbTests.test_rata_impegnata_e_copertura_piena — l'IVA non cambia: il giro passa
10) PlafondRicalcoloDbTests.test_prezzo_alto — la quantita' non basta: si corregge il prezzo della
   parte, e righe, registro e totale tornano al centesimo; il secondo giro non cambia niente
11) PlafondRicalcoloDbTests.test_prezzo_alto_in_un_kit — lo stesso coi pezzi di un kit
12) PlafondNotaDiCreditoDbTests.test_reso_intero — 10 pezzi da 250.000, coperti 100,01: la nota
   rende ogni parte al centesimo, col prezzo corretto della riga
13) PlafondNotaDiCreditoDbTests.test_reso_in_parte — 5 pezzi su 10: ogni parte al prezzo concordato
14) PlafondPipelineDbTests.test_il_giro_intero — dalla commessa alla DEFINITIVA col runner vero e
   la configurazione vera della pipeline
"""
from __future__ import annotations

import unittest
from decimal import ROUND_HALF_UP, Decimal
from typing import Any
from unittest.mock import patch

from django.db import DatabaseError, connection

from apps.core.tests.db_e2e import apri_transazione_annullata, richiedi_db_provvisto
from apps.documenti.services.render_service import _render_html_with_jinja
from apps.vendite.db.pipeline_repository import VenditePipelineRepository
from apps.vendite.db.vendite_repository import VenditeRepository
from apps.vendite.services.fattura_document_context_builder import FatturaDocumentContextBuilder
from apps.vendite.services.fatture_righe_service import FattureRigheService
from apps.vendite.services.pipeline_service import run_lotto_pipeline_until_done
from apps.vendite.services.plafond_fattura_service import PlafondFatturaService


# Il cliente, l'articolo e le due aliquote, con gli attrezzi dei due mondi qui sotto.
class _BasePlafond(unittest.TestCase):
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

    # Scopo: il titolo IVA del cliente, valido oggi per ogni articolo.
    def _titolo(self, plafond: str) -> None:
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

    # Scopo: i decimali del totale a pagare per l'utility del cliente.
    # ⚠️ Due istruzioni: la fattura del builder non si vede in quella che la crea.
    def _decimali(self, decimali: int) -> None:
        campione = self._una(
            "SELECT fattura_id FROM dbops.fn_pgtap_crea_fattura('BE K19 utility', 'DRAFT', %s)",
            [self.ba],
        )[0]
        self._esegui(
            "INSERT INTO anagrafiche.emittenti_fiscali_utilities"
            "  (emittente_soggetto_ruolo_id, utility_id, arrotondamento_importi_dec,"
            "   metodo_arrotondamento_importi)"
            " SELECT f.emittente_soggetto_ruolo_id, f.utility_id, %s, 'HALF_UP'"
            "   FROM vendite.fatture f WHERE f.id = %s"
            " ON CONFLICT (emittente_soggetto_ruolo_id, utility_id) DO UPDATE"
            "   SET arrotondamento_importi_dec = EXCLUDED.arrotondamento_importi_dec,"
            "       metodo_arrotondamento_importi = EXCLUDED.metodo_arrotondamento_importi",
            [decimali, campione],
        )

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


class PlafondRicalcoloDbTests(_BasePlafond):
    # Scopo: le fatture del lotto come le lascia lo step EMESSA: una riga da
    #        1000 con l'IVA del titolo, stato EMESSA, riepilogo, totali e rate
    #        scritti dagli stessi due task della pipeline.
    #        `kit`: al posto della riga sciolta, i due pezzi di 10 kit.
    #        `fondo`: una fattura di minimo gia' definitiva, da riportare qui.
    #        `totale`: quello atteso per ogni fattura prima del consumo.
    def _lotto_emesso(
        self, *, quante: int, plafond: str, prezzo: str = "100",
        kit: bool = False, prezzi_kit: tuple[str, str] = ("3.33", "1.11"), fondo: str | None = None, totale: str | None = "1000.00",
    ) -> tuple[int, list[int]]:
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
        self._titolo(plafond)
        for fattura in fatture:
            if kit:
                self._righe_kit(fattura, prezzi_kit)
            else:
                self._riga(fattura, self.articolo, 10, prezzo)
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
        if fondo is not None:
            self._una(
                "SELECT fattura_id FROM dbops.fn_pgtap_crea_fattura('BE K19 minimo',"
                " 'DEFINITIVA', %s, p_minimo => true, p_totale_a_pagare => %s,"
                " p_termine_pagamento_id => %s)",
                [self.ba, Decimal(fondo), self.termine],
            )
            self._esegui("SET CONSTRAINTS ALL DEFERRED")
            self.assertEqual(1, self.repo.applica_fondi_fattura(fatture[0]))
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
            imposta, a_pagare, rate = self._importi(fattura)
            self.assertEqual((Decimal(0), a_pagare), (imposta, rate))
            if totale is not None:
                self.assertEqual(Decimal(totale), a_pagare)
        return lotto, fatture

    # Scopo: una riga con l'IVA del titolo, sciolta o pezzo di un kit.
    def _riga(
        self, fattura: int, articolo: str, qta: int, prezzo: str, padre: str | None = None,
    ) -> None:
        self._esegui(
            "INSERT INTO vendite.fatture_righe"
            "       (fattura_id, articolo_id, descrizione, uom_id, qta, prezzo_unitario,"
            "        iva_id, competenza_dal, competenza_al, kit_key, kit_esposizione,"
            "        kit_articolo_padre_id, kit_descrizione_padre, kit_qta, kit_uom_id)"
            " SELECT %(fattura)s, a.id, 'BE K19', a.uom_id, %(qta)s, %(prezzo)s, %(iva)s,"
            "        script.fn_data_operativa(), script.fn_data_operativa(),"
            "        k.padre || ':1', CASE WHEN k.padre IS NOT NULL THEN 'DESCRITTIVO' END,"
            "        k.padre::uuid, CASE WHEN k.padre IS NOT NULL THEN 'Kit K19' END,"
            "        CASE WHEN k.padre IS NOT NULL THEN 10 END,"
            "        CASE WHEN k.padre IS NOT NULL THEN a.uom_id END"
            "   FROM catalogo.articoli a, (SELECT %(padre)s::text AS padre) k"
            "  WHERE a.id = %(articolo)s",
            {"fattura": fattura, "articolo": articolo, "qta": qta,
             "prezzo": Decimal(prezzo), "iva": self.iva_titolo, "padre": padre},
        )

    # Scopo: 10 kit da due pezzi, a coefficiente 2 e 3: 66,60 + 33,30.
    def _righe_kit(self, fattura: int, prezzi: tuple[str, str] = ("3.33", "1.11")) -> None:
        pezzi = [
            self._una("SELECT dbops.fn_pgtap_crea_articolo(%s)", [f"BE-K19-{n}"])[0]
            for n in (1, 2)
        ]
        self._esegui("SET CONSTRAINTS ALL DEFERRED")
        for pezzo, qta, prezzo in zip(pezzi, (20, 30), prezzi, strict=True):
            self._riga(fattura, pezzo, qta, prezzo, padre=str(self.articolo))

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

    def _numera(self, fattura: int) -> None:
        self._esegui("SELECT vendite.fn_assign_numero_fattura(%s)", [fattura])
        self.assertIsNotNone(
            self._una("SELECT numero FROM vendite.fatture WHERE id = %s", [fattura])[0]
        )

    # Scopo: le parti che spiegano il totale a pagare in testata.
    def _scomposizione(self, fattura: int) -> dict[str, Decimal]:
        valori = self._una(
            "SELECT f.totale_doc, vendite.fn_get_totale_fondi_fattura(f.id),"
            "       f.arrotondamento_precedente, f.arrotondamento_attuale, f.totale_a_pagare"
            "  FROM vendite.fatture f WHERE f.id = %s", [fattura],
        )
        return dict(zip(("doc", "fondi", "precedente", "attuale", "totale"), valori, strict=True))

    def test_kit(self) -> None:
        lotto, (fattura,) = self._lotto_emesso(
            quante=1, plafond="40", kit=True, totale="99.90")
        esito = PlafondFatturaService(self.repo).consuma_lotto(lotto)
        self.assertEqual((2, 1), (esito["righe_spezzate"], esito["ricalcolate"]), esito)
        # 99,90 - 40,00 = 59,90 al 22% fa 13,18.
        self._assert_coerente(fattura, scoperto="59.90", imposta="13.18", totale="113.08")
        with connection.cursor() as cur:
            cur.execute(
                "SELECT iva_id, count(DISTINCT kit_qta), count(*), count(DISTINCT kit_key)"
                "  FROM vendite.fatture_righe WHERE fattura_id = %s GROUP BY iva_id", [fattura],
            )
            meta = {r[0]: r[1:] for r in cur.fetchall()}
            # Ogni meta': due pezzi, la stessa quantita' di kit, lo stesso kit.
            self.assertEqual({self.iva_titolo: (1, 2, 1), self.iva_ord: (1, 2, 1)}, meta)
            cur.execute(
                "SELECT sum(kit_qta), sum(qta), sum(imponibile_riga) FROM vendite.fatture_righe"
                " WHERE fattura_id = %s GROUP BY articolo_id ORDER BY 2", [fattura],
            )
            self.assertEqual(
                [(Decimal(10), Decimal(20), Decimal("66.60")),
                 (Decimal(10), Decimal(30), Decimal("33.30"))], cur.fetchall(),
            )
        self.assertEqual(
            (Decimal("40.00"),),
            self._una(
                "SELECT sum(imponibile) FROM anagrafiche.soggetti_titoli_iva_movimenti"
                " WHERE fattura_id = %s", [fattura],
            ),
        )
        self._numera(fattura)

    # Scopo: gli importi del registro, per riga, contro quelli delle righe esenti.
    def _assert_registro(self, fattura: int) -> None:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT r.id, r.imponibile_riga, m.imponibile FROM vendite.fatture_righe r"
                "  LEFT JOIN anagrafiche.soggetti_titoli_iva_movimenti m"
                "    ON m.fattura_riga_id = r.id AND m.tipo_movimento = 'FATTURA'"
                " WHERE r.fattura_id = %s AND r.iva_id = %s", [fattura, self.iva_titolo],
            )
            righe = cur.fetchall()
        self.assertTrue(righe)
        for riga, importo, movimento in righe:
            self.assertEqual(movimento, importo, f"riga {riga}: registro diverso")

    def _righe_scritte(self, fattura: int) -> list[tuple[Any, ...]]:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT id, qta, prezzo_unitario, imponibile_riga, iva_id"
                "  FROM vendite.fatture_righe WHERE fattura_id = %s ORDER BY id", [fattura])
            return cur.fetchall()

    def test_prezzo_alto(self) -> None:
        lotto, (fattura,) = self._lotto_emesso(
            quante=1, plafond="1000000.01", prezzo="250000", totale="2500000.00")
        servizio = PlafondFatturaService(self.repo)
        servizio.consuma_lotto(lotto)
        # 1.499.999,99 al 22% fa 330.000,00 (329.999,9978).
        self._assert_coerente(
            fattura, scoperto="1499999.99", imposta="330000.00", totale="2830000.00")
        self._assert_registro(fattura)
        righe = self._righe_scritte(fattura)
        esito = servizio.consuma_lotto(lotto)
        self.assertEqual((0, 0), (esito["righe_spezzate"], esito["ricalcolate"]), esito)
        self.assertEqual(righe, self._righe_scritte(fattura))
        self._numera(fattura)

    def test_prezzo_alto_in_un_kit(self) -> None:
        # 20 × 33.333,33 + 30 × 77.777,77 = 2.999.999,70.
        lotto, (fattura,) = self._lotto_emesso(
            quante=1, plafond="1234567.89", kit=True,
            prezzi_kit=("33333.33", "77777.77"), totale="2999999.70")
        PlafondFatturaService(self.repo).consuma_lotto(lotto)
        # 1.765.431,81 al 22% fa 388.395,00 (388.394,9982).
        self._assert_coerente(
            fattura, scoperto="1765431.81", imposta="388395.00", totale="3388394.70")
        self._assert_registro(fattura)
        self._numera(fattura)

    # Scopo: il modello standard pubblicato legge la forma del builder, e sulla
    #        carta ogni voce diversa da zero sta accanto al suo importo.
    def _assert_lo_standard_spiega_il_totale(self, fattura: int) -> None:
        with patch.object(VenditeRepository, "_add_scope_emittente", autospec=True):
            ctx = FatturaDocumentContextBuilder().build_context(fattura, auth_user_id=1)
        html_template, forma = self._una(
            "SELECT v.html_template, v.versione_contesto"
            "  FROM documenti.template_documenti_versioni v"
            "  JOIN documenti.template_documenti t ON t.id = v.template_documento_id"
            "  JOIN config.sorgenti s ON s.id = t.sorgente_tipo_id"
            " WHERE t.standard AND s.codice_interno = 'FATTURA'"
            "   AND t.codice_interno = 'fattura_vendita' AND v.stato = 'PUBBLICATA' AND v.attivo"
            "   AND v.validita @> script.fn_data_operativa()"
            " ORDER BY v.versione DESC LIMIT 1", [])
        self.assertEqual(FatturaDocumentContextBuilder.CONTEXT_VERSION, forma)
        carta = " ".join(_render_html_with_jinja(html_template, ctx).split())
        totali = ctx["fattura"]["totali"]
        for voce, chiave in (("Fondi", "fondi"), ("Arrotondamento", "arrotondamento")):
            riga = f"<th>{voce}</th> <td>{totali[chiave]} "
            (self.assertNotIn if totali[chiave] == "0,00" else self.assertIn)(riga, carta)
        self.assertIn(f"<th>Totale a pagare</th> <td>{totali['a_pagare']} ", carta)
        self.assertNotIn("<th>Sconto</th>", carta)

    def test_fondo_e_arrotondamento(self) -> None:
        self._decimali(0)
        lotto, (prima, seconda) = self._lotto_emesso(
            quante=2, plafond="1400.64", fondo="8.10", totale=None)
        prima_del_giro = {f: self._scomposizione(f) for f in (prima, seconda)}
        self.assertEqual(Decimal("8.10"), prima_del_giro[prima]["fondi"])
        self.assertNotEqual(Decimal(0), prima_del_giro[prima]["attuale"], "la prova e' a vuoto")
        PlafondFatturaService(self.repo).consuma_lotto(lotto)
        # La prima e' coperta per intero: non si tocca. La seconda per 400,64:
        # le righe restano ai centesimi anche a 0 decimali (D-RF-1), e
        # 599,36 al 22% fa 131,86.
        self.assertEqual(prima_del_giro[prima], self._scomposizione(prima))
        self.assertEqual(Decimal("1131.86"), self._scomposizione(seconda)["doc"])
        for fattura in (prima, seconda):
            c = self._scomposizione(fattura)
            self.assertEqual(
                c["totale"], c["doc"] + c["fondi"] + c["precedente"] + c["attuale"])
            self.assertEqual(c["totale"], c["totale"].to_integral_value())
            self.assertEqual(c["totale"], self._importi(fattura)[2])
            # Il dettaglio e la stampa leggono un arrotondamento solo (D-RF-4).
            # Il perimetro dell'utente non e' l'oggetto della prova.
            with patch.object(VenditeRepository, "_add_scope_emittente", autospec=True):
                testata = VenditeRepository().get_fattura_testata(fattura, auth_user_id=1)
            assert testata is not None
            self.assertEqual(c["precedente"] + c["attuale"], testata["arrotondamento"])
            self.assertEqual(c["fondi"], testata["fondi_tot"])
            self._assert_lo_standard_spiega_il_totale(fattura)
        self.assertNotEqual(
            Decimal(0), self._scomposizione(seconda)["precedente"], "il riporto e' a vuoto")
        self.assertEqual(Decimal("8.10"), self._scomposizione(prima)["fondi"])
        self.assertEqual(
            sum(
                c["precedente"] + c["attuale"]
                for c in map(self._scomposizione, (prima, seconda))
            ),
            self._una(
                "SELECT vendite.fn_get_arrotondamento_scope(f.billing_account_id, f.utility_id,"
                "  f.tipo_doc_fiscale_id, f.emittente_soggetto_ruolo_id, f.valuta_id,"
                "  f.termine_pagamento_id, f.modalita_pagamento_id)"
                "  FROM vendite.fatture f WHERE f.id = %s", [seconda],
            )[0],
        )
        self._numera(prima)
        self._numera(seconda)

    # Scopo: un incasso sulla prima rata.
    def _incassa_rata(self, fattura: int) -> None:
        self._esegui(
            "SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.vendite_movimenti',"
            "  jsonb_build_object('fattura_id', %s::bigint, 'scadenza_id', %s::bigint,"
            "    'billing_account_id', %s::bigint, 'importo', 10,"
            "    'data_effettiva', script.fn_data_operativa(),"
            "    'data_registrazione', script.fn_data_operativa()))",
            [fattura, self._rate(fattura)[0][0], self.ba],
        )

    def test_rata_impegnata_ferma_il_giro(self) -> None:
        lotto, (fattura,) = self._lotto_emesso(quante=1, plafond="400")
        self._incassa_rata(fattura)
        rate = self._rate(fattura)
        with self.assertRaises(DatabaseError) as ctx:
            PlafondFatturaService(self.repo).consuma_lotto(lotto)
        self.assertEqual(
            "E_SCADENZE_RATE_IMPEGNATE",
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

    def test_rata_impegnata_e_copertura_piena(self) -> None:
        lotto, (fattura,) = self._lotto_emesso(quante=1, plafond="5000")
        self._incassa_rata(fattura)
        rate = self._rate(fattura)
        esito = PlafondFatturaService(self.repo).consuma_lotto(lotto)
        self.assertEqual((1, 0), (esito["movimenti"], esito["ricalcolate"]), esito)
        self.assertEqual(rate, self._rate(fattura))


# La merce venduta con una bolla, fatturata e spezzata dal plafond, poi resa: il
# verbo `vendite.fn_accredita_riga_reso` scrive le rettifiche, e la nota la fa il
# servizio delle righe. Il prezzo lo decide il verbo (brief §8.1, §9.2).
class PlafondNotaDiCreditoDbTests(_BasePlafond):
    def setUp(self) -> None:
        super().setUp()
        # Non gestito a magazzino: la bolla qui non muove merce.
        self.articolo = self._una("SELECT dbops.fn_pgtap_crea_articolo('BE-K19-R', false)")[0]
        self._esegui(
            "UPDATE catalogo.articoli SET iva_id = %s WHERE id = %s",
            [self.iva_ord, self.articolo])
        self.commessa = self._una(
            "SELECT commessa_id FROM dbops.fn_pgtap_crea_commessa("
            " 'BE K19 reso', NULL, %s, p_con_sorgente_root => true)", [self.ba])[0]
        self.ddt, ddt_uid, self.ddt_riga = self._una(
            "SELECT ddt_id, ddt_uid::text, ddt_riga_id FROM dbops.fn_pgtap_crea_ddt_da_ordine("
            " 'BE K19 reso', p_billing_account_id => %s, p_quantita => 10, p_prezzo => 250000,"
            " p_articolo_id => %s::uuid, p_fatturazione_trigger => 'CONSEGNATO')",
            [self.ba, self.articolo])
        self.attivita = self._una(
            "SELECT attivita_id FROM dbops.fn_pgtap_crea_commessa_attivita(%s, 250000,"
            " p_articolo_id => %s::uuid, p_sorgente_codice => 'DDT_VENDITA',"
            " p_sorgente_chiave => %s, p_sorgente_riga_id => %s, p_quantita => 10)",
            [self.commessa, self.articolo, ddt_uid, self.ddt_riga])[0]
        self._titolo("100.01")

    # Scopo: cio' che la commessa ha da emettere, in righe di fattura scritte dal
    #        servizio su un lotto nuovo. Ritorna lotto e fattura.
    def _righe_dal_giro(self) -> tuple[int, int]:
        lotto, batch = self._una(
            "SELECT l.lotto_id, l.lock_batch_id::text FROM dbops.fn_pgtap_crea_lotto("
            " 'BE K19 reso', 'DRAFT', %s, (SELECT tipo_doc_fiscale_id"
            "   FROM vendite.commesse_attivita WHERE id = %s), p_del_cliente => true) l",
            [self.ba, self.attivita])
        self._esegui(
            "SELECT vendite.fn_emit_attivita_fatturabili_da_commessa(%s, true, false, NULL, %s::uuid)",
            [self.commessa, batch])
        self._esegui(
            "UPDATE vendite.attivita_fatturabili SET lock_in_fatturazione = true,"
            "       lock_batch_id = emit_batch_id, stato_esecuzione = 'PENDING'"
            " WHERE emit_batch_id = %s::uuid AND fattura_riga_id IS NULL", [batch])
        self._esegui("SET CONSTRAINTS ALL DEFERRED")
        FattureRigheService(self.repo).generate_fatture_righe(lotto)
        fattura = self._una(
            "SELECT fattura_id FROM vendite.fatturazione_lotti_fatture WHERE lotto_id = %s",
            [lotto])[0]
        return lotto, fattura

    # Scopo: (qta, prezzo, importo, IVA, riga rettificata) per riga, la parte al
    #        titolo per prima.
    def _righe(self, fattura: int) -> list[tuple[Any, ...]]:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT qta, prezzo_unitario, imponibile_riga, iva_id, id, riga_rettificata_id"
                "  FROM vendite.fatture_righe WHERE fattura_id = %s"
                " ORDER BY (iva_id = %s) DESC", [fattura, self.iva_titolo])
            return cur.fetchall()

    # Scopo: la fattura spezzata, e la nota di credito di un reso di `qta` pezzi.
    def _fattura_e_nota(
        self, qta: int
    ) -> tuple[list[tuple[Any, ...]], list[tuple[Any, ...]]]:
        lotto, fattura = self._righe_dal_giro()
        self._esegui(
            "UPDATE vendite.fatture SET termine_pagamento_id = %s WHERE id = %s",
            [self.termine, fattura])
        self._esegui(
            "SELECT vendite.fn_snapshot_indirizzi_fattura(%s),"
            "       vendite.fn_snapshot_intestazione_fattura(%s)", [fattura, fattura])
        self.repo.sync_lotto_fatture_stato(
            lotto_id=lotto,
            stato_doc_fiscale_id=self._una(
                "SELECT id FROM config.stati_doc_fiscale WHERE codice_interno = 'EMESSA'")[0])
        self.repo.run_ricalcola_iva_lotto_task(lotto_id=lotto)
        self.assertEqual(
            0, self.repo.run_genera_scadenze_lotto_task(lotto_id=lotto)["failed_rows"])
        esito = PlafondFatturaService(self.repo).consuma_lotto(lotto)
        self.assertEqual(1, esito["righe_spezzate"], esito)
        # Lo stato lo porta il lotto, e la coerenza e' un vincolo differito: il
        # builder del reso lo chiude.
        self._esegui(
            "SELECT vendite.fn_lotto_proietta_stato_step(%s, s.id)"
            "  FROM config.stati_doc_fiscale s WHERE s.codice_interno = 'EMESSA'", [lotto])
        righe = self._righe(fattura)
        # Il caso che distingue i due prezzi: 0,0004 pezzi valgono 100,01 solo a 250.025.
        self.assertEqual(
            (Decimal("0.0004"), Decimal("250025"), Decimal("100.01")), righe[0][:3])
        reso = self._una(
            "SELECT resi_riga_id FROM dbops.fn_pgtap_crea_reso('BE K19 reso', %s, %s,"
            " p_ddt_riga_id => %s)", [self.ddt, qta, self.ddt_riga])[0]
        self._esegui("SELECT * FROM vendite.fn_accredita_riga_reso(%s)", [reso])
        nota = self._righe(self._righe_dal_giro()[1])
        self.assertEqual([(r[3], r[4]) for r in righe], [(n[3], n[5]) for n in nota])
        return righe, nota

    def test_reso_intero(self) -> None:
        righe, nota = self._fattura_e_nota(10)
        self.assertEqual(
            [(-r[0], r[1], -r[2]) for r in righe], [n[:3] for n in nota])

    def test_reso_in_parte(self) -> None:
        _, nota = self._fattura_e_nota(5)
        self.assertEqual(Decimal(-5), sum(n[0] for n in nota))
        self.assertEqual([Decimal(250000)] * 2, [n[1] for n in nota])
        # Meta' riga, ai prezzi concordati: 0,0002 e 4,9998 pezzi.
        self.assertEqual([Decimal("-50.00"), Decimal("-1249950.00")], [n[2] for n in nota])


# Il giro come lo lancia l'operatore: una commessa pronta, il runner, e i task
# letti da `vendite.fatturazione_pipeline`. Qui nessun passo e' scritto a mano.
class PlafondPipelineDbTests(_BasePlafond):
    def test_il_giro_intero(self) -> None:
        attivita, commessa = self._una(
            "SELECT attivita_id, commessa_id FROM dbops.fn_pgtap_crea_commessa("
            " 'BE K19 giro', 'PRONTA_FATTURAZIONE', %s, p_con_sorgente_root => true)",
            [self.ba],
        )
        self._esegui(
            "UPDATE catalogo.articoli a SET iva_id = %s FROM vendite.commesse_attivita ca"
            " WHERE ca.id = %s AND a.id = ca.articolo_id", [self.iva_ord, attivita],
        )
        imponibile, tipo_doc, utility, mese = self._una(
            "SELECT round(ca.quantita * ca.prezzo_snapshot, 2), ca.tipo_doc_fiscale_id,"
            "       ba.utility_id, ca.competenza_mese"
            "  FROM vendite.commesse_attivita ca"
            "  JOIN anagrafiche.billing_account ba ON ba.id = %s WHERE ca.id = %s",
            [self.ba, attivita],
        )
        coperto = (imponibile * Decimal("0.4")).quantize(Decimal("0.01"))
        self._titolo(str(coperto))
        self._esegui("SET CONSTRAINTS ALL DEFERRED")
        esito = run_lotto_pipeline_until_done(
            competenza_mese=mese, tipo_doc_fiscale_id=tipo_doc, utility_id=utility,
            billing_account_id=self.ba, fino_a_stato="DEFINITIVA",
        )
        self._esegui("SET CONSTRAINTS ALL IMMEDIATE")
        self.assertEqual("FERMATO_A_STATO", esito["motivo_stop"], esito)
        fattura, stato, numero = self._una(
            "SELECT f.id, s.codice_interno, f.numero"
            "  FROM vendite.fatturazione_lotti_fatture lf"
            "  JOIN vendite.fatture f ON f.id = lf.fattura_id"
            "  JOIN config.stati_doc_fiscale s ON s.id = f.stato_doc_fiscale_id"
            " WHERE lf.lotto_id = %s", [esito["lotto_id"]],
        )
        self.assertEqual("DEFINITIVA", stato)
        self.assertIsNotNone(numero)
        scoperto = imponibile - coperto
        imposta = (scoperto * Decimal("0.22")).quantize(Decimal("0.01"), ROUND_HALF_UP)
        self._assert_coerente(
            fattura, scoperto=str(scoperto), imposta=str(imposta),
            totale=str(imponibile + imposta))
        # La lettura singola del gruppo (la usa solo la facade diagnostica) dice
        # le stesse cose di quella del giro.
        fatturabile = self._una(
            "SELECT id FROM vendite.attivita_fatturabili WHERE commessa_attivita_id = %s",
            [attivita],
        )[0]
        self.assertEqual(
            self.repo.batch_get_group_attivita_inputs([fatturabile])[fatturabile],
            self.repo.get_group_attivita_input(fatturabile),
        )
