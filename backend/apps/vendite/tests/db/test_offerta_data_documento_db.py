# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La DATA DEL DOCUMENTO dell'offerta dal lato del backend, sul DATABASE
#        VERO (D-40 di brief-db-email-documenti-stampati, §7-quater punti 1 e
#        2): il campo arriva alla colonna in creazione e in modifica, torna dal
#        dettaglio, dalla lista e dal contesto di stampa, ordina la lista;
#        fuori bozza la ferma il DB, e la capability lo dice al drawer.
# Note: le REGOLE (default la data operativa, lucchetto fuori bozza, la
#       revisione che nasce con la data di oggi) le prova il pgTAP
#       `vendite/offerte_commerciali/test-offerta-data-documento-v1`. Qui si
#       prova la GIUNTURA: nomi di colonna, whitelist, cast. Il mondo si
#       COSTRUISCE. Transazione ANNULLATA. Opt-in `ZEROERP_TEST_DB_E2E=1`.
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) test_senza_data_l_offerta_nasce_con_la_data_operativa
2) test_la_data_fa_il_giro_in_creazione_e_in_modifica
3) test_una_data_che_non_e_una_data_e_un_400_sul_campo
4) test_la_lista_ordina_per_data_e_le_revisioni_la_portano
5) test_fuori_bozza_la_data_e_ferma_e_la_capability_lo_dice
6) test_il_contesto_di_stampa_porta_la_data
"""
from __future__ import annotations

import unittest
from datetime import date, timedelta
from typing import Any
from uuid import uuid4

from django.db import connection, transaction

from apps.core.db._helpers import row_to_dict
from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import apri_transazione_annullata, richiedi_db_provvisto
from apps.vendite.services.offerta_document_context_builder import (
    OffertaDocumentContextBuilder,
)
from apps.vendite.services.offerte_service import OfferteService


class OffertaDataDocumentoDbTests(unittest.TestCase):

    @classmethod
    def setUpClass(cls) -> None:
        # La sonda e' la fixture che costruisce l'offerta fuori bozza. La colonna
        # `data` non ha una sonda sua: se manca (database prima di
        # `20261220-16`) i test sono ROSSI, ed e' giusto, il DB e' indietro.
        richiedi_db_provvisto(
            "dbops.fn_pgtap_crea_offerta(text,character varying,bigint,bigint)"
        )

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        self.servizio = OfferteService()
        sfx = uuid4().hex[:8].upper()
        self.mondo = self._riga(
            "SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente(%s)", [f"data offerta {sfx}"],
        )
        listino = self._riga(
            "SELECT l.listino_id, script.fn_data_operativa() AS oggi"
            "  FROM dbops.fn_pgtap_crea_listino(%s, %s) l",
            [self.mondo["utility_id"], f"data offerta {sfx}"],
        )
        self.oggi: date = listino["oggi"]
        self.listino_id = int(listino["listino_id"])

    def _riga(self, sql: str, parametri: list[Any]) -> dict[str, Any]:
        with connection.cursor() as cur:
            cur.execute(sql, parametri)
            riga = row_to_dict(cur)
        assert riga is not None
        return riga

    # Scopo: un'offerta in bozza dal service, col corpo che manda il drawer.
    def _offerta(self, **campi: Any) -> dict[str, Any]:
        return self.servizio.crea_offerta({
            "emittente_fiscale_id": self.mondo["emittente_fiscale_id"],
            "billing_account_id": self.mondo["billing_account_id"],
            "istanza_utility_id": self.mondo["istanza_utility_id"],
            "utility_id": self.mondo["utility_id"],
            "listino_id": self.listino_id,
            "validita_dal": self.oggi.isoformat(),
            **campi,
        })

    def _rifiuto(self, chiamata: Any) -> ServiceError:
        with self.assertRaises(ServiceError) as cm, transaction.atomic():
            chiamata()
        return cm.exception

    def _data_a_db(self, offerta_id: int) -> date:
        return self._riga(
            "SELECT data FROM vendite.offerte_commerciali WHERE id = %s", [offerta_id],
        )["data"]

    # 1. Senza data, e con `null`: il default del DB, la data operativa.
    def test_senza_data_l_offerta_nasce_con_la_data_operativa(self) -> None:
        for nome, campi in (("assente", {}), ("null", {"data": None})):
            with self.subTest(nome):
                offerta = self._offerta(**campi)
                self.assertEqual(self._data_a_db(offerta["id"]), self.oggi)
                self.assertEqual(str(offerta["data"]), self.oggi.isoformat())

    # 2. La data scelta arriva alla colonna, e torna dal dettaglio.
    def test_la_data_fa_il_giro_in_creazione_e_in_modifica(self) -> None:
        ieri = self.oggi - timedelta(days=1)
        offerta = self._offerta(data=ieri.isoformat())
        self.assertEqual(self._data_a_db(offerta["id"]), ieri)

        prima = self.oggi - timedelta(days=5)
        out = self.servizio.aggiorna_offerta(offerta["id"], {"data": prima.isoformat()})
        self.assertEqual(self._data_a_db(offerta["id"]), prima)
        self.assertEqual(str(out["data"]), prima.isoformat())

    # 3. Una stringa che non e' una data si rifiuta sul campo, prima del DB; un
    #    `null` da solo non e' una modifica.
    def test_una_data_che_non_e_una_data_e_un_400_sul_campo(self) -> None:
        offerta_id = self._offerta()["id"]
        for nome, chiamata in (
            ("creazione", lambda: self._offerta(data="21/12/2026")),
            ("modifica", lambda: self.servizio.aggiorna_offerta(offerta_id, {"data": "domani"})),
            ("vuota", lambda: self.servizio.aggiorna_offerta(offerta_id, {"data": ""})),
        ):
            with self.subTest(nome):
                errore = self._rifiuto(chiamata)
                self.assertEqual(errore.code, "E_VENDITE_VALIDATION")
                self.assertEqual((errore.context or {}).get("field"), "data")
        self._rifiuto(lambda: self.servizio.aggiorna_offerta(offerta_id, {"data": None}))
        self.assertEqual(self._data_a_db(offerta_id), self.oggi)

    # 4. `data` e' nella whitelist della lista delle offerte: l'ordinamento e'
    #    SQL valido, e la riga la porta. La lista delle REVISIONI la porta nella
    #    riga ma non ci ordina ancora: li' `data` e' oggi il codice logico della
    #    colonna che legge `data_emissione`, e la voce di whitelist entra insieme
    #    al cambio di `campo_sorgente` nel seed (brief §7-quater, esito).
    def test_la_lista_ordina_per_data_e_le_revisioni_la_portano(self) -> None:
        ieri = self.oggi - timedelta(days=1)
        offerta = self._offerta(data=ieri.isoformat())
        for verso in ("asc", "desc"):
            with self.subTest(lista="offerte", verso=verso):
                righe, _totale = self.servizio.list_offerte(
                    billing_account_id=self.mondo["billing_account_id"],
                    order_by="data", order_dir=verso,
                    auth_user_id=self.mondo["auth_user_id"],
                )
                trovata = [r for r in righe if r["id"] == offerta["id"]]
                self.assertEqual([str(r["data"]) for r in trovata], [ieri.isoformat()])
        righe, totale = self.servizio.list_revisioni(offerta["id"])
        self.assertEqual(totale, 1)
        self.assertEqual(str(righe[0]["data"]), ieri.isoformat())

    # 5. Fuori bozza la data non si cambia: lo rifiuta il DB, e la capability la
    #    mette fra i campi fermi, da cui il drawer spegne il campo.
    def test_fuori_bozza_la_data_e_ferma_e_la_capability_lo_dice(self) -> None:
        offerta_id = self._riga(
            "SELECT offerta_id FROM dbops.fn_pgtap_crea_offerta('data ferma', 'EMESSA', %s, %s)",
            [self.mondo["billing_account_id"], self.listino_id],
        )["offerta_id"]
        prima = self._data_a_db(offerta_id)

        errore = self._rifiuto(lambda: self.servizio.aggiorna_offerta(
            offerta_id, {"data": (prima - timedelta(days=3)).isoformat()},
        ))

        self.assertEqual(errore.code, "E_DOC_IDENTITA_FUORI_BOZZA")
        self.assertEqual(self._data_a_db(offerta_id), prima)
        capabilities = self.servizio.get_offerta(offerta_id)["capabilities"]
        self.assertIn("data", capabilities["non_editable_fields"])

    # 6. Il contesto di stampa porta la data del documento nelle due forme.
    def test_il_contesto_di_stampa_porta_la_data(self) -> None:
        ieri = self.oggi - timedelta(days=1)
        offerta = self._offerta(data=ieri.isoformat())

        contesto = OffertaDocumentContextBuilder().build_context(
            offerta["id"], auth_user_id=self.mondo["auth_user_id"],
        )

        self.assertEqual(contesto["offerta"]["data"], ieri.strftime("%d-%m-%Y"))
        self.assertEqual(contesto["offerta"]["data_iso"], ieri.isoformat())
