# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La FORMA del corpo del gesto di recupero dei numeri
#        (`RecuperoNumeriService.recupera`): che cosa si rifiuta col campo
#        prima del verbo, e che cosa viaggia com'e' perche' a deciderlo e' il
#        verbo (brief-db-fattura-numerata-non-inviata §13.2 K-13).
# Note: repository finti. La chiamata vera sta in
#       `tests/db/test_recupero_numeri_db.py`.
# ------------------------------------------------------------
"""
Indice test eseguiti:
1) RecuperoNumeriServiceTests.test_il_corpo_buono_arriva_al_verbo
2) RecuperoNumeriServiceTests.test_serie_assente_e_il_contatore_senza_serie
3) RecuperoNumeriServiceTests.test_il_motivo_assente_viaggia — lo rifiuta il verbo
4) RecuperoNumeriServiceTests.test_l_elenco_non_si_riordina_e_non_si_deduplica
5) RecuperoNumeriServiceTests.test_corpi_rifiutati_col_campo
6) RecuperoNumeriServiceTests.test_il_gesto_non_legge_il_registro — perimetro al verbo
7) RecuperoNumeriServiceTests.test_la_dichiarazione_arriva_al_verbo — assente = non dichiarata
"""
from __future__ import annotations

from typing import Any
from unittest import TestCase
from unittest.mock import Mock

from apps.core.services.service_errors import ServiceError
from apps.vendite.db.recupero_numeri_repository import RecuperoNumeriRepository
from apps.vendite.db.registri_repository import RegistriRepository
from apps.vendite.services.recupero_numeri_service import RecuperoNumeriService


def _corpo(**modifiche: Any) -> dict[str, Any]:
    corpo: dict[str, Any] = {
        "anno": 2026, "serie": "VX2", "numero_da": 109,
        "motivo": "Lotto da rifare", "fatture_attese": [3, 1],
    }
    corpo.update(modifiche)
    return corpo


class RecuperoNumeriServiceTests(TestCase):

    def setUp(self) -> None:
        self.repo = Mock(spec=RecuperoNumeriRepository)
        self.registri = Mock(spec=RegistriRepository)
        self.service = RecuperoNumeriService(self.repo, self.registri)

    def test_il_corpo_buono_arriva_al_verbo(self) -> None:
        self.repo.recupera.return_value = {"recupero_id": 1}
        self.assertEqual(self.service.recupera(7, _corpo()), {"recupero_id": 1})
        self.repo.recupera.assert_called_once_with(
            registro_id=7, anno=2026, serie="VX2", numero_da=109,
            motivo="Lotto da rifare", fatture_attese=[3, 1],
            dichiarata_nessuna_copia=False,
        )

    def test_serie_assente_e_il_contatore_senza_serie(self) -> None:
        for serie in (None, ""):
            self.repo.reset_mock()
            self.service.recupera(7, _corpo(serie=serie, anno=0))
            kwargs = self.repo.recupera.call_args.kwargs
            self.assertEqual((kwargs["serie"], kwargs["anno"]), ("", 0))

    def test_il_motivo_assente_viaggia(self) -> None:
        corpo = _corpo()
        del corpo["motivo"]
        self.service.recupera(7, corpo)
        self.assertIsNone(self.repo.recupera.call_args.kwargs["motivo"])

    def test_la_dichiarazione_arriva_al_verbo(self) -> None:
        for valore, atteso in ((True, True), (False, False), (None, False)):
            with self.subTest(valore=valore):
                self.service.recupera(7, _corpo(dichiarata_nessuna_copia=valore))
                self.assertIs(
                    self.repo.recupera.call_args.kwargs["dichiarata_nessuna_copia"], atteso)

    def test_l_elenco_non_si_riordina_e_non_si_deduplica(self) -> None:
        self.service.recupera(7, _corpo(fatture_attese=[5, 2, 5]))
        self.assertEqual(self.repo.recupera.call_args.kwargs["fatture_attese"], [5, 2, 5])

    def test_corpi_rifiutati_col_campo(self) -> None:
        casi: list[tuple[str, Any]] = [
            ("anno", None), ("anno", -1), ("anno", 40000), ("anno", "x"),
            ("numero_da", None), ("numero_da", 0),
            ("serie", 12), ("motivo", 12),
            ("fatture_attese", None), ("fatture_attese", []), ("fatture_attese", "1,2"),
            ("fatture_attese", [1, "2"]), ("fatture_attese", [1, 0]),
            ("fatture_attese", [True]),
            ("dichiarata_nessuna_copia", "true"), ("dichiarata_nessuna_copia", 1),
        ]
        for campo, valore in casi:
            with self.subTest(campo=campo, valore=valore):
                with self.assertRaises(ServiceError) as cm:
                    self.service.recupera(7, _corpo(**{campo: valore}))
                self.assertEqual(cm.exception.code, "E_VENDITE_VALIDATION")
        self.repo.recupera.assert_not_called()

    def test_il_gesto_non_legge_il_registro(self) -> None:
        self.service.recupera(7, _corpo())
        self.registri.get_registro.assert_not_called()
