# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La matrice utility / tipi di listino sul DATABASE VERO: la lettura di
#        tutte le coppie e il verbo `config.fn_imposta_tipo_listino_utility`
#        chiamato dal service.
# Note: ⚠️ Il mondo si COSTRUISCE: un'utility e un tipo di listino nuovi, cosi'
#       la coppia non esiste per costruzione. Tutto in transazione ANNULLATA.
#       Opt-in `ZEROERP_TEST_DB_E2E=1` (acceso in CI).
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) test_la_coppia_nasce_si_spegne_e_si_riaccende — una riga sola, sempre la stessa
2) test_la_coppia_dice_quanti_listini_la_usano
3) test_il_tipo_ritirato_non_compare_e_non_si_ammette
4) test_chi_non_e_super_admin_e_rifiutato — E_PERMESSO_NEGATO dal verbo
5) test_id_fuori_misura — un id oltre smallint e' un 404, non un 500
"""
from __future__ import annotations

import unittest

from django.db import connection, transaction

from apps.config.services.utilities_tipi_listino_service import UtilitiesTipiListinoService
from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import (
    apri_contesto_su,
    apri_operatore_costruito,
    apri_super_admin_costruito,
    apri_transazione_annullata,
    richiedi_db_provvisto,
)


class UtilitiesTipiListinoDbTests(unittest.TestCase):
    def setUp(self) -> None:
        richiedi_db_provvisto()
        apri_transazione_annullata(self)
        with connection.cursor() as cur:
            self.operatore = apri_operatore_costruito(cur)
            self.admin = apri_super_admin_costruito(cur, etichetta="matrice-tipi-listino")
            cur.execute(
                "INSERT INTO config.utilities (codice, descrizione, codice_interno)"
                " VALUES ('MTLU', 'Utility di prova', 'MTLU') RETURNING id"
            )
            self.utility = int(cur.fetchone()[0])
            cur.execute(
                "INSERT INTO config.listini_tipologie (codice, descrizione, e_servizio)"
                " VALUES ('MTLT', 'Tipo di prova', true) RETURNING id"
            )
            self.tipo = int(cur.fetchone()[0])
        self.svc = UtilitiesTipiListinoService()

    def _imposta(self, attivo: bool) -> dict:
        return self.svc.imposta_coppia(self.utility, self.tipo, {"attivo": attivo})

    def _in_elenco(self) -> dict | None:
        return next(
            (r for r in self.svc.list_coppie()
             if (r["utility_id"], r["tipologia_id"]) == (self.utility, self.tipo)),
            None,
        )

    def test_la_coppia_nasce_si_spegne_e_si_riaccende(self) -> None:
        mai_scritta = self._in_elenco()
        assert mai_scritta is not None
        self.assertEqual((mai_scritta["id"], mai_scritta["attivo"]), (None, False))

        nata = self._imposta(True)
        self.assertIsNotNone(nata["id"])
        self.assertTrue(nata["attivo"])
        self.assertFalse(nata["nata_dal_seed"])
        self.assertEqual(self._in_elenco(), nata)

        spenta = self._imposta(False)
        self.assertEqual((spenta["id"], spenta["attivo"]), (nata["id"], False))
        self.assertEqual(self._imposta(True)["id"], nata["id"])

    def test_la_coppia_dice_quanti_listini_la_usano(self) -> None:
        with connection.cursor() as cur:
            # Il conteggio segue la RLS dei listini: l'azienda dell'operatore e'
            # nuova, quindi di listini suoi c'e' solo questo.
            apri_contesto_su(cur, self.operatore)
            cur.execute(
                "SELECT l.utility_id, x.tipologia_id"
                "  FROM (SELECT min(ltu.utility_id) AS utility_id"
                "          FROM config.listini_tipologie_utilities ltu"
                "          JOIN anagrafiche.emittenti_fiscali_utilities efu"
                "            ON efu.utility_id = ltu.utility_id"
                "          JOIN dbops.fn_pgtap_azienda_di_chi_agisce('test') a"
                "            ON a.emittente_soggetto_ruolo_id = efu.emittente_soggetto_ruolo_id"
                "         WHERE ltu.attivo) l,"
                " LATERAL dbops.fn_pgtap_crea_listino("
                "   l.utility_id, 'matrice tipi', '2026-01-01'::date, NULL) x"
            )
            self.utility, self.tipo = cur.fetchone()
            coppia = self._in_elenco()
        assert coppia is not None
        self.assertEqual(coppia["listini_count"], 1)

    def test_il_tipo_ritirato_non_compare_e_non_si_ammette(self) -> None:
        with connection.cursor() as cur:
            cur.execute(
                "UPDATE config.listini_tipologie SET attivo = false WHERE id = %s", [self.tipo],
            )
            # Il guard sul padre e' differito: qui risponde subito, come fuori
            # da una transazione.
            cur.execute("SET CONSTRAINTS ALL IMMEDIATE")
        self.assertIsNone(self._in_elenco())
        with self.assertRaises(ServiceError) as preso, transaction.atomic():
            self._imposta(True)
        self.assertEqual(preso.exception.code, "E_ATTIVO_PADRE_NON_ATTIVO")

    def test_chi_non_e_super_admin_e_rifiutato(self) -> None:
        with connection.cursor() as cur:
            apri_contesto_su(cur, self.operatore)
        with self.assertRaises(ServiceError) as preso:
            self._imposta(True)
        self.assertEqual(preso.exception.code, "E_PERMESSO_NEGATO")

    def test_id_fuori_misura(self) -> None:
        for utility, tipo in ((self.utility, 40000), (3_000_000_000, self.tipo)):
            with self.subTest(utility=utility, tipo=tipo), self.assertRaises(ServiceError) as preso:
                self.svc.imposta_coppia(utility, tipo, {"attivo": True})
            self.assertEqual(preso.exception.code, "E_CONFIG_MATRICE_NOT_FOUND")
