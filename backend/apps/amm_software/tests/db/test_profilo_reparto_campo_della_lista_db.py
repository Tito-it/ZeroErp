# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: L'area o l'azione che il catalogo non ha, nel profilo di reparto, sul
#        DB vero: il rifiuto e' del DB, prima della FK (`E_PADRE_INESISTENTE`,
#        fase `a09`, brief-db-padre-inesistente-prima-della-fk), e il campo
#        che arriva al client e' la chiave del corpo (`aree`, `azioni`), non la
#        colonna (`area_id`, `azione_id`) che la maschera non ha (D-BE-2,
#        2026-12-03, BB `campi_nel_payload`).
#        ⭐ La giuntura che i mock non vedono: il codice e la colonna li mette
#        il DB nei canali CONSTRAINT e COLUMN, e solo il DB vero li consegna.
#
# ⚠️ CASI COSTRUITI in una transazione SEMPRE annullata: il reparto lo crea il
#    test, nel contesto di un SUPER_ADMIN costruito. La chiave inesistente si
#    COSTRUISCE dal catalogo (il massimo + 1000), non si scrive.
#
# Indice test (opt-in `ZEROERP_TEST_DB_E2E=1`):
#   1. area inesistente → E_PADRE_INESISTENTE, 400, campo `aree`
#   2. azione inesistente → E_PADRE_INESISTENTE, 400, campo `azioni`
# ------------------------------------------------------------

from __future__ import annotations

from collections.abc import Callable
from typing import Any
from unittest import TestCase

from django.db import connection, transaction

from apps.amm_software.services.amm_software_service import AmmSoftwareService
from apps.core.services.error_translator import ErrorTranslator
from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import Annulla, apri_super_admin_costruito, richiedi_db_provvisto


class ProfiloRepartoCampoDellaListaDbTests(TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto()

    # Scopo: un reparto costruito e la chiamata che il test sceglie; il rifiuto
    #        come lo riceve il client.
    def _rifiuto(self, chiamata: Callable[[int, int, int], Any]) -> tuple[Any, int]:
        try:
            with transaction.atomic(), connection.cursor() as cur:
                apri_super_admin_costruito(cur, etichetta="profilo reparto campo lista")
                cur.execute(
                    "INSERT INTO config.unita_organizzative (codice, codice_interno, descrizione) "
                    "VALUES ('T3CAMPO', 'T3CAMPO', 'Reparto campo della lista') RETURNING id"
                )
                uo_id = cur.fetchone()[0]
                cur.execute(
                    "SELECT id, area_id FROM config.azioni_processo "
                    "WHERE attivo ORDER BY id LIMIT 1"
                )
                azione_id, area_id = cur.fetchone()
                with self.assertRaises(ServiceError) as ctx, transaction.atomic():
                    chiamata(uo_id, area_id, azione_id)
                errore = ErrorTranslator.to_api_error(ctx.exception)
                esito = (errore, ErrorTranslator.get_http_status(errore))
                raise Annulla
        except Annulla:
            pass
        return esito

    @staticmethod
    def _inesistente(tabella: str) -> int:
        with connection.cursor() as cur:
            cur.execute(f"SELECT coalesce(max(id), 0) + 1000 FROM {tabella}")
            return int(cur.fetchone()[0])

    # 1.
    def test_area_inesistente_accende_aree(self) -> None:
        area = self._inesistente("config.aree_funzionali")
        errore, status = self._rifiuto(
            lambda uo, _area, _azione: AmmSoftwareService().put_profilo_reparto(
                uo, [{"area_id": area, "livello": "TUTTO"}], [],
            ),
        )
        self.assertEqual(errore.code, "E_PADRE_INESISTENTE")
        self.assertEqual(status, 400)
        self.assertEqual(tuple(errore.fields or ()), ("aree",))

    # 2.
    def test_azione_inesistente_accende_azioni(self) -> None:
        azione = self._inesistente("config.azioni_processo")
        errore, status = self._rifiuto(
            lambda uo, area, _azione: AmmSoftwareService().put_profilo_reparto(
                uo, [{"area_id": area, "livello": "TUTTO"}],
                [{"azione_id": azione, "abilitata": True}],
            ),
        )
        self.assertEqual(errore.code, "E_PADRE_INESISTENTE")
        self.assertEqual(status, 400)
        self.assertEqual(tuple(errore.fields or ()), ("azioni",))
