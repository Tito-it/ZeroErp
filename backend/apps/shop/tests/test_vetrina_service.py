# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Per quale azienda scrive la vetrina del negozio: la scelta fra la
#        riga comune, l'azienda del corpo e quella su cui si sta lavorando.
# Note: Senza database: repository finti. Le rotte sul DB vero stanno in
#       `tests/db/test_vetrina_db.py`.
# ------------------------------------------------------------

"""
Indice test eseguiti:
1) AziendaDellaRigaTests.test_l_azienda_su_cui_si_lavora
2) AziendaDellaRigaTests.test_generale_vince_e_non_chiede_l_azienda
3) AziendaDellaRigaTests.test_un_azienda_non_trovata_non_diventa_la_riga_comune
"""

from unittest import TestCase
from unittest.mock import MagicMock, patch
from uuid import uuid4

from apps.core.services.service_errors import ServiceError
from apps.shop.services.vetrina_service import VetrinaService

_EMITTENTE = "apps.shop.services.vetrina_service.emittente_per_scrivere"


class AziendaDellaRigaTests(TestCase):

    def setUp(self) -> None:
        self.repo = MagicMock()
        self.repo.scrivi_vendibile.return_value = 7
        self.emittenti = MagicMock()
        self.service = VetrinaService(repo=self.repo, emittenti=self.emittenti)
        self.corpo = {"articolo_id": str(uuid4()), "vendibile": True}

    def _azienda_scritta(self) -> object:
        return self.repo.scrivi_vendibile.call_args.kwargs["emittente_sr_id"]

    @patch(_EMITTENTE, return_value=3)
    def test_l_azienda_su_cui_si_lavora(self, _m) -> None:
        self.emittenti.get_sr_id_by_fiscale_id.return_value = 40
        self.service.scrivi_vendibile(object(), self.corpo)
        self.emittenti.get_sr_id_by_fiscale_id.assert_called_once_with(3)
        self.assertEqual(self._azienda_scritta(), 40)

    @patch(_EMITTENTE)
    def test_generale_vince_e_non_chiede_l_azienda(self, m_emittente) -> None:
        self.service.scrivi_vendibile(object(), {**self.corpo, "generale": True})
        m_emittente.assert_not_called()
        self.assertIsNone(self._azienda_scritta())

    # ⛔ Per il verbo `None` e' «comune a tutte le aziende»: un'azienda scelta
    #    e non trovata deve fermarsi qui, non scrivere la riga di tutti.
    @patch(_EMITTENTE, return_value=3)
    def test_un_azienda_non_trovata_non_diventa_la_riga_comune(self, _m) -> None:
        self.emittenti.get_sr_id_by_fiscale_id.return_value = None
        with self.assertRaises(ServiceError) as ctx:
            self.service.scrivi_vendibile(object(), self.corpo)
        self.assertEqual(ctx.exception.code, "E_EMITTENTE_NON_RISOLTO")
        self.repo.scrivi_vendibile.assert_not_called()
