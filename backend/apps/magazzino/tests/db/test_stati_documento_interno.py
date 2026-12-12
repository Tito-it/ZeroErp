# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il vocabolario degli stati del documento interno SPECCHIATO in
#        Python (`STATI_DOCUMENTO_INTERNO`) e' pinnato sui `CHECK` che lo
#        possiedono — `chk_mag_<famiglia>_stato`, uno per famiglia di
#        `FAMIGLIE` (inventari, rettifiche, trasferimenti), letti dal catalogo
#        PG col BB `valori_check`. E i RICHIEDIBILI sono
#        un sottoinsieme che NON contiene `POSTED`, per decisione.
# Note: Le famiglie devono dire la STESSA cosa: e' la matrice unica
#       (D-L2-h) letta da un CHECK per famiglia, e una divergenza fra i due sarebbe un
#       difetto del modello da segnalare, non da assorbire.
# ------------------------------------------------------------
"""
Indice test eseguiti:
1) StatiDocumentoInternoTests.test_il_vocabolario_python_e_quello_dei_check_di_ogni_famiglia
2) StatiDocumentoInternoTests.test_i_richiedibili_sono_un_sottoinsieme_senza_posted
"""
from __future__ import annotations

import unittest

from apps.core.tests.db_e2e import richiedi_db_provvisto, valori_check
from apps.magazzino.db.famiglie import FAMIGLIE
from apps.magazzino.services.magazzino_service import (
    STATI_DOCUMENTO_INTERNO,
    STATI_RICHIEDIBILI,
)


class StatiDocumentoInternoTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto()

    def test_il_vocabolario_python_e_quello_dei_check_di_ogni_famiglia(self):
        for f in FAMIGLIE.values():
            with self.subTest(famiglia=f.codice):
                self.assertEqual(
                    valori_check(f.tabella, f"chk_mag_{f.codice}_stato"), set(STATI_DOCUMENTO_INTERNO),
                )

    def test_i_richiedibili_sono_un_sottoinsieme_senza_posted(self):
        self.assertTrue(set(STATI_RICHIEDIBILI) < set(STATI_DOCUMENTO_INTERNO))
        self.assertNotIn("POSTED", STATI_RICHIEDIBILI)
