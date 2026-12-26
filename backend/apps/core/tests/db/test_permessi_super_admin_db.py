# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: il SUPER_ADMIN davanti alla catena dei permessi, sul DATABASE VERO:
#        passa ovunque il catalogo sia acceso, ed e' negato dove non lo e'
#        (Q-S-7 e Q-S-23 di brief-db-revisione-script).
# Note: ⛔ Perche' esiste (2026-12-21). La catena rispondeva «si'» al
#       SUPER_ADMIN prima di chiedere al DB: un'area spenta o un'azione
#       ritirata, che il DB nega a tutti, a lui restavano aperte.
#       ⚠️ L'area SPENTA non si costruisce da qui: l'app ha il solo `SELECT` su
#       `config.aree_funzionali`. La prova `script/test-permessi-tetto-area-v1.sql`;
#       qui si usa l'area FUORI CATALOGO, che il DB nega allo stesso passo.
# ------------------------------------------------------------
"""Indice test (opt-in `ZEROERP_TEST_DB_E2E=1`, transazione annullata).

1. test_passa_su_ogni_area_e_azione_accesa
2. test_negato_su_area_e_azione_fuori_catalogo
"""

from __future__ import annotations

from types import SimpleNamespace
from unittest import TestCase

from django.db import connection

from apps.core.api.permissions import ZeroERPPermission
from apps.core.services.coda_lavori.gestione_service import puo_gestire_tutte_le_code
from apps.core.tests.db_e2e import (
    apri_super_admin_costruito,
    apri_transazione_annullata,
    richiedi_db_provvisto,
)


class PermessiSuperAdminDbTests(TestCase):

    @classmethod
    def setUpClass(cls) -> None:
        super().setUpClass()
        richiedi_db_provvisto("script.fn_resolve_livello_area(integer,character varying)")

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        with connection.cursor() as cur:
            self.user = SimpleNamespace(
                id=apri_super_admin_costruito(cur, etichetta="permessi super admin db"),
            )
            cur.execute("SELECT schema_db FROM config.aree_funzionali WHERE attivo")
            self.aree = [r[0] for r in cur.fetchall()]
            cur.execute(
                "SELECT ap.permission_codename FROM config.azioni_processo ap"
                "  JOIN config.aree_funzionali af ON af.id = ap.area_id"
                " WHERE ap.attivo AND af.attivo"
            )
            self.azioni = [r[0] for r in cur.fetchall()]

    # Scopo: la decisione vera della catena su una view che dichiara `attributi`.
    def _consentito(self, **attributi: str) -> bool:
        view = type("VistaDiProva", (), attributi)
        return ZeroERPPermission.valuta(self.user, view, method="POST", cache={}).consentito

    def test_passa_su_ogni_area_e_azione_accesa(self) -> None:
        self.assertTrue(self.aree and self.azioni, "catalogo vuoto: non proverebbe niente")
        self.assertEqual([a for a in self.aree if not self._consentito(area_funzionale=a)], [])
        self.assertEqual([a for a in self.azioni if not self._consentito(post_permission=a)], [])
        self.assertTrue(puo_gestire_tutte_le_code(self.user))

    def test_negato_su_area_e_azione_fuori_catalogo(self) -> None:
        self.assertFalse(self._consentito(area_funzionale="area_che_non_esiste"))
        self.assertFalse(self._consentito(post_permission="azione_che_non_esiste"))
