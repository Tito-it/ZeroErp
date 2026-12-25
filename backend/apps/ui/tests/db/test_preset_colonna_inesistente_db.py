# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La colonna che non esiste, nella composizione di un preset, sul DB
#        vero: il rifiuto e' del DB, prima della FK (`E_PADRE_INESISTENTE`,
#        fase `a09`, brief-db-padre-inesistente-prima-della-fk), e il campo
#        che arriva al client e' `colonne`, la chiave del corpo, non
#        `colonna_id` (D-BE-2, 2026-12-03, BB `campi_nel_payload`).
#        ⭐ La giuntura che i mock non vedono: il P0001 non e' un
#        `IntegrityError`, e il service lo traduce con `translate_db_errors`.
#        Tutto in transazione ANNULLATA; la colonna inesistente si COSTRUISCE
#        dal catalogo (il massimo + 1000).
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) PresetColonnaInesistenteDbTests.test_colonna_inesistente_accende_colonne
"""
from __future__ import annotations

import unittest

from django.db import connection, transaction

from apps.core.services.error_translator import ErrorTranslator
from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import Annulla, richiedi_db_provvisto
from apps.ui.services.lista_preset_admin_service import ListaPresetAdminService


class PresetColonnaInesistenteDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        super().setUpClass()
        richiedi_db_provvisto()

    def test_colonna_inesistente_accende_colonne(self) -> None:
        with connection.cursor() as cur:
            cur.execute("SELECT id FROM ui.lista_preset ORDER BY id LIMIT 1")
            riga = cur.fetchone()
            cur.execute("SELECT coalesce(max(id), 0) + 1000 FROM ui.lista_colonna")
            inesistente = int(cur.fetchone()[0])
        if riga is None:
            self.skipTest("nessun ui.lista_preset di seed su cui appoggiare la composizione")
        preset_id = int(riga[0])
        with self.assertRaises(Annulla):
            with transaction.atomic():
                with self.assertRaises(ServiceError) as ctx, transaction.atomic():
                    ListaPresetAdminService(emittenti_visibili=None).replace_preset_colonne(
                        preset_id, {"colonne": [{"colonna_id": inesistente, "ordine": 1}]},
                    )
                errore = ErrorTranslator.to_api_error(ctx.exception)
                self.assertEqual(errore.code, "E_PADRE_INESISTENTE")
                self.assertEqual(ErrorTranslator.get_http_status(errore), 400)
                self.assertEqual(tuple(errore.fields or ()), ("colonne",))
                raise Annulla
