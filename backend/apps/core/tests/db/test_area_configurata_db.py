# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il codice del 403 per livello insufficiente, sul DB vero:
#        `E_REPARTO_SENZA_PROFILO` esce solo quando l'area non l'ha configurata
#        nessuno, ne' un'eccezione personale ne' il profilo
#        (`PermissionResolver.area_configurata`).
#
# ⚠️ CASI COSTRUITI in una transazione SEMPRE annullata: l'operatore del
#    builder ha un reparto senza profilo, e il livello lo da' solo l'eccezione
#    che il test scrive col verbo del SUPER_ADMIN.
#
# Indice test (opt-in `ZEROERP_TEST_DB_E2E=1`):
#   1. area non configurata → `E_REPARTO_SENZA_PROFILO`
#   2. area concessa da un'eccezione, oggetto bloccato → diniego generico
#   3. area bloccata da un'eccezione → diniego generico
#   4. l'eccezione d'area scaduta non configura l'area
# ------------------------------------------------------------

from __future__ import annotations

from types import SimpleNamespace
from typing import Any
from unittest import TestCase
from unittest.mock import patch

from django.db import connection

from apps.amm_software.db.amm_software_repository import AmmSoftwareRepository
from apps.core.api.permissions import ZeroERPPermission
from apps.core.tests.db_e2e import (
    apri_contesto_su,
    apri_operatore_costruito,
    apri_super_admin_costruito,
    apri_transazione_annullata,
    richiedi_db_provvisto,
)


class _VistaCliente:
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "cliente")


class AreaConfigurataDbTests(TestCase):

    @classmethod
    def setUpClass(cls) -> None:
        super().setUpClass()
        richiedi_db_provvisto()

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        with connection.cursor() as cur:
            self.uid = apri_operatore_costruito(cur)
            cur.execute("SELECT id FROM config.aree_funzionali WHERE schema_db = 'anagrafiche'")
            self.area_id = int(cur.fetchone()[0])
        # La cache L2 (Redis) non e' materia di questi test.
        for nome in ("load_user_cache", "save_user_cache"):
            patcher = patch(f"apps.core.api.permissions.{nome}", return_value=None)
            patcher.start()
            self.addCleanup(patcher.stop)

    # Scopo: scrive le eccezioni come SUPER_ADMIN e torna sull'operatore.
    def _eccezioni(self, *, area: dict, oggetto: str | None = None) -> None:
        repo = AmmSoftwareRepository()
        with connection.cursor() as cur:
            apri_super_admin_costruito(cur, etichetta="area configurata")
            repo.put_override_aree(self.uid, [{"area_id": self.area_id, "motivo": "e2e", **area}])
            if oggetto is not None:
                repo.put_override_oggetti(self.uid, [{
                    "app_label": "anagrafiche", "model_name": "cliente",
                    "livello": oggetto, "motivo": "e2e",
                }])
            apri_contesto_su(cur, self.uid)

    # Scopo: la GET sul cliente e' negata; ritorna il codice del diniego.
    def _codice_diniego(self) -> str | None:
        perm = ZeroERPPermission()
        richiesta: Any = SimpleNamespace(
            method="GET", path="/prova/",
            user=SimpleNamespace(id=self.uid, pk=self.uid, is_authenticated=True),
        )
        self.assertFalse(perm.has_permission(richiesta, _VistaCliente()))
        return perm.code

    # 1.
    def test_area_non_configurata_reparto_senza_profilo(self) -> None:
        self.assertEqual(self._codice_diniego(), "E_REPARTO_SENZA_PROFILO")

    # 2.
    def test_oggetto_bloccato_con_area_concessa_diniego_generico(self) -> None:
        self._eccezioni(area={"livello": "TUTTO"}, oggetto="BLOCCATO")
        self.assertIsNone(self._codice_diniego())

    # 3.
    def test_area_bloccata_da_eccezione_diniego_generico(self) -> None:
        self._eccezioni(area={"livello": "BLOCCATO"})
        self.assertIsNone(self._codice_diniego())

    # 4.
    def test_eccezione_scaduta_non_configura(self) -> None:
        self._eccezioni(area={
            "livello": "TUTTO", "valido_dal": "2020-01-01", "valido_al": "2020-12-31",
        })
        self.assertEqual(self._codice_diniego(), "E_REPARTO_SENZA_PROFILO")
