# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test del service `pagamenti` per il seguito del TERZO collaudo
#        in-app (D20, brief-db-validata-e-registrazione-tardiva §5): il verbo
#        «valida» col suo motivo nel dettaglio (BE-1) e le scartate «non
#        nostre» in quadratura.
# Note: ⚠️ A mock: qui si provano le regole che il BACKEND tiene — il cancello
#       della terna e la forma della risposta. I guard si provano sul DB
#       provvisto (`tests/db/test_validata_e_tardiva_db.py`) e in pgTAP.
#       ⛔ La registrazione TARDIVA (BE-3) e' uscita col giro 2b della
#       revisione pagamenti: dopo la registrazione la sospesa e' gia' incasso
#       da attribuire, e una riga registrata si RIPENSA (`RipensamentoTests`
#       in `test_pagamenti_service.py`). Il nome del file e' rimasto.
# ------------------------------------------------------------

"""
Indice test eseguiti:
1)  DettaglioTests.test_la_terna_viaggia_se_lo_stato_ammette_validata
2)  DettaglioTests.test_la_terna_si_azzera_dove_validata_non_e_fra_le_uscite
3)  DettaglioTests.test_le_scartate_in_quadratura_dalle_righe_per_stato
4)  DettaglioTests.test_senza_righe_per_stato_le_scartate_sono_zero
"""

from decimal import Decimal
from unittest.mock import MagicMock, create_autospec, patch

from django.test import SimpleTestCase

from apps.pagamenti.services import pagamenti_service
from apps.pagamenti.db.pagamenti_repository import PagamentiRepository

# La matrice della TESTATA come la legge il repository: da BOZZA si chiede
# VALIDATA, da CHIUSA non si chiede niente.
_GRAFO_DISTINTA = [("BOZZA", "VALIDATA"), ("BOZZA", "ANNULLATA"), ("VALIDATA", "BOZZA")]

_TERNA_BLOCCATA = {
    "validazione_blocco_reason": "RIGHE_NON_LAVORATE",
    "validazione_blocco_reason_key": "pagamenti.distinte.validazione_reason.righe_non_lavorate",
    "validazione_blocco_dettaglio": {"quante": 2, "contabile_righe_ids": [1, 2]},
    "can_validare": False,
}


def _distinta(**over):
    riga = {
        "id": 7, "codice": "DIS-0001", "stato_codice": "BOZZA", "origine": "MANUALE",
        "stato_info_key": None, "stato_is_registrabile": False,
        "righe_totali": 0, "righe_registrabili": 0,
        "totale_righe": Decimal("0"), "totale_registrabile": Decimal("0"),
        "importo_dichiarato": None, "scarto_dichiarato": None,
        "righe_per_stato": [],
        **_TERNA_BLOCCATA,
    }
    riga.update(over)
    return riga


def _repo() -> MagicMock:
    repo = create_autospec(PagamentiRepository, instance=True)
    repo.get_distinta.return_value = _distinta()
    repo.get_riga.return_value = {"id": 11, "contabile_id": 7, "attivo": True,
                                  "stato_codice": "SOSPESA"}
    repo.list_stati_distinta.return_value = []
    repo.list_stati_riga.return_value = []
    repo.list_transizioni.return_value = (list(_GRAFO_DISTINTA), [])
    return repo


class _Base(SimpleTestCase):
    # Scopo: Sostituisce il repository con un doppio per ogni test.
    def setUp(self) -> None:
        self.repo = _repo()
        patcher = patch.object(
            pagamenti_service, "PagamentiRepository", autospec=True, return_value=self.repo
        )
        patcher.start()
        self.addCleanup(patcher.stop)


class DettaglioTests(_Base):
    # Scopo: BE-1 — da uno stato che ammette VALIDATA la terna del verbo
    #        «valida» arriva com'e' dal repository (cioe' dalla check).
    def test_la_terna_viaggia_se_lo_stato_ammette_validata(self):
        d = pagamenti_service.get_distinta(7)["distinta"]
        self.assertIs(d["can_validare"], False)
        self.assertEqual(d["validazione_blocco_reason"], "RIGHE_NON_LAVORATE")
        self.assertEqual(
            d["validazione_blocco_reason_key"],
            "pagamenti.distinte.validazione_reason.righe_non_lavorate",
        )
        self.assertEqual(d["validazione_blocco_dettaglio"]["quante"], 2)

    # Scopo: ⚠️ Dove VALIDATA non e' fra le uscite (CHIUSA, ANNULLATA) la terna
    #        si AZZERA: un motivo su un verbo che non si propone e' rumore, e
    #        il frontend non deve nemmeno poterlo leggere per sbaglio.
    def test_la_terna_si_azzera_dove_validata_non_e_fra_le_uscite(self):
        self.repo.get_distinta.return_value = _distinta(stato_codice="CHIUSA")
        d = pagamenti_service.get_distinta(7)["distinta"]
        self.assertIsNone(d["can_validare"])
        self.assertIsNone(d["validazione_blocco_reason"])
        self.assertIsNone(d["validazione_blocco_reason_key"])
        self.assertIsNone(d["validazione_blocco_dettaglio"])

    # Scopo: ⭐ «Di cui non nostre» (D20-c): righe e importo delle SCARTATA si
    #        derivano dall'array per stato con lo STESSO codice con cui la
    #        lista le nasconde — una sede, non un secondo letterale.
    def test_le_scartate_in_quadratura_dalle_righe_per_stato(self):
        self.repo.get_distinta.return_value = _distinta(righe_per_stato=[
            {"stato_codice_interno": "ABBINATA", "stato_descrizione": "Abbinata",
             "righe": 3, "importo": Decimal("300.00")},
            {"stato_codice_interno": pagamenti_service.STATO_RIGA_SCARTATA,
             "stato_descrizione": "Scartata", "righe": 2, "importo": Decimal("15.50")},
        ])
        d = pagamenti_service.get_distinta(7)["distinta"]
        self.assertEqual(d["righe_scartate"], 2)
        self.assertEqual(d["totale_scartate"], Decimal("15.50"))
        # L'array resta intero accanto ai due numeri: e' cio' che il dialog di
        # validazione elenca.
        self.assertEqual(len(d["righe_per_stato"]), 2)

    def test_senza_righe_per_stato_le_scartate_sono_zero(self):
        self.repo.get_distinta.return_value = _distinta(righe_per_stato=None)
        d = pagamenti_service.get_distinta(7)["distinta"]
        self.assertEqual(d["righe_scartate"], 0)
        self.assertEqual(d["totale_scartate"], Decimal("0"))
