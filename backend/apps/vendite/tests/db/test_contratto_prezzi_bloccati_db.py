# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: I PREZZI BLOCCATI di contratto e offerta dal lato del backend, sul
#        DATABASE VERO (giro 2 di brief-db-listino-versione-chiusa-dalle-date,
#        §17.5): il campo arriva alla colonna e torna dal dettaglio, il contesto
#        dei prezzi sceglie la versione con la regola del DB, e le due anteprime
#        del listino dicono quanti contratti restano senza prezzi (P-3).
# Note: le REGOLE (versione fissata, svuotata, portata dall'offerta) le prova il
#       pgTAP `vendite/test-contratto-prezzi-bloccati-v1`. Il mondo si
#       COSTRUISCE: V1 in vigore oggi, V2 attivata che le subentra fra 30 giorni,
#       e un contratto in bozza che comincia fra 40. Transazione ANNULLATA.
#       Opt-in `ZEROERP_TEST_DB_E2E=1`.
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) test_il_contesto_guarda_l_inizio_del_contratto
2) test_il_campo_fa_il_giro_e_l_attivazione_fissa_la_versione
2bis) test_una_versione_piu_recente_e_una_deriva
3) test_senza_listino_e_un_errore_sul_campo
4) test_l_offerta_porta_la_scelta
5) test_chiudi_dice_chi_resta_senza_prezzi — e a prezzi bloccati nessuno
6) test_attiva_dice_chi_resta_senza_prezzi — la versione nuova ha una fine
"""
from __future__ import annotations

import unittest
from datetime import date, timedelta
from decimal import Decimal
from typing import Any
from uuid import uuid4

from django.db import connection, transaction

from apps.core.db._helpers import row_to_dict
from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import apri_transazione_annullata, richiedi_db_provvisto
from apps.vendite.db.listini_repository import ListiniRepository
from apps.vendite.services.contratti_service import ContrattiService
from apps.vendite.services.listini_service import (
    fn_change_versione_state,
    fn_programma_chiusura_versione,
)
from apps.vendite.services.offerte_service import OfferteService


class PrezziBloccatiDbTests(unittest.TestCase):

    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto("vendite.fn_listino_contratti_senza_prezzi(bigint,date)")

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        self.repo = ListiniRepository()
        self.contratti = ContrattiService()
        sfx = uuid4().hex[:8].upper()
        self.mondo = self._riga("SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente(%s)", [f"bloccati {sfx}"])
        listino = self._riga(
            "SELECT l.*, script.fn_data_operativa() AS oggi"
            "  FROM dbops.fn_pgtap_crea_listino(%s, %s) l",
            [self.mondo["utility_id"], f"bloccati {sfx}"],
        )
        self.oggi: date = listino["oggi"]
        self.listino_id = int(listino["listino_id"])
        self.v1 = int(listino["listino_versione_id"])
        articolo = self._riga(
            "SELECT dbops.fn_pgtap_crea_articolo(%s, false, p_listino_tipologia_id => %s::smallint) AS id",
            [f"BLOC-{sfx}", listino["tipologia_id"]],
        )["id"]
        self.articolo = self._riga(
            "SELECT id::text AS articolo_id, uom_id FROM catalogo.articoli WHERE id = %s", [articolo],
        )
        self.v2 = self._versione("V2", self.oggi + timedelta(days=30))
        fn_change_versione_state(self.listino_id, self.v2, {"stato": "ATTIVA"})
        self.inizio = self.oggi + timedelta(days=40)
        self.contratto_id = self._contratto(self.listino_id)

    def _riga(self, sql: str, parametri: list[Any]) -> dict[str, Any]:
        with connection.cursor() as cur:
            cur.execute(sql, parametri)
            riga = row_to_dict(cur)
        assert riga is not None
        return riga

    # Scopo: una versione in bozza con un prezzo.
    def _versione(self, codice: str, dal: date, al: date | None = None) -> int:
        versione_id = self.repo.create_versione(
            self.listino_id, {"codice_versione": codice, "valido_dal": dal, "valido_al": al},
        )
        self.repo.create_riga(versione_id, {**self.articolo, "prezzo": Decimal("10")})
        return versione_id

    # Scopo: un contratto in bozza che comincia fra 40 giorni, dal service.
    def _contratto(self, listino_id: int | None, **campi: Any) -> int:
        return int(self.contratti.create_contratto({
            "billing_account_id": self.mondo["billing_account_id"],
            "istanza_utility_id": self.mondo["istanza_utility_id"],
            "utility_id": self.mondo["utility_id"],
            "emittente_fiscale_id": self.mondo["emittente_fiscale_id"],
            "listino_id": listino_id,
            "valido_dal": self.inizio.isoformat(),
            **campi,
        })["id"])

    def _attiva_contratto(self) -> None:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT dbops.fn_pgtap_porta_a_stato('vendite.contratti'::regclass, %s, 'ATTIVO')",
                [self.contratto_id],
            )

    def _rifiuto(self, chiamata: Any) -> ServiceError:
        with self.assertRaises(ServiceError) as cm, transaction.atomic():
            chiamata()
        return cm.exception

    # 1. Oggi e' in vigore V1, ma quando il contratto comincia c'e' V2: i prezzi
    #    che il drawer mostra sono quelli di V2, in bozza e da attivo. Chi segue
    #    il listino non ha una versione fissata, quindi nemmeno una deriva.
    def test_il_contesto_guarda_l_inizio_del_contratto(self) -> None:
        for passo in ("bozza", "attivo"):
            with self.subTest(passo=passo):
                if passo == "attivo":
                    self._attiva_contratto()
                contesto = self.contratti.get_contesto_pricing(self.contratto_id)
                self.assertEqual(contesto["listino_versione_id"], self.v2)
                self.assertEqual(
                    (contesto["listino_versione_bloccata"], contesto["listino_versione_fissata"],
                     contesto["drift_versione_listino"]),
                    (False, False, False),
                )

    # 2. La scelta passa dalla PATCH alla colonna, e indietro; l'attivazione
    #    fissa la versione; fuori bozza la scelta e' ferma, col codice del DB.
    def test_il_campo_fa_il_giro_e_l_attivazione_fissa_la_versione(self) -> None:
        out = self.contratti.update_contratto(self.contratto_id, {"listino_versione_bloccata": True})
        self.assertIs(out["listino_versione_bloccata"], True)
        self._attiva_contratto()
        testata = self.contratti.get_contratto(self.contratto_id)
        self.assertEqual(testata["listino_versione_id"], self.v2)
        # La fissata e' V2, oggi e' in vigore V1: il listino non e' andato avanti.
        contesto = self.contratti.get_contesto_pricing(self.contratto_id)
        self.assertIs(contesto["listino_versione_fissata"], True)
        self.assertIs(contesto["drift_versione_listino"], False)
        errore = self._rifiuto(
            lambda: self.contratti.update_contratto(self.contratto_id, {"listino_versione_bloccata": False}),
        )
        self.assertEqual(errore.code, "E_DOC_CONDIZIONI_FUORI_BOZZA")

    # 2bis. Il listino va avanti DOPO il fissaggio: V3 subentra a V2 prima che il
    #    contratto cominci. Il contratto tiene V2, e il contesto lo segnala.
    def test_una_versione_piu_recente_e_una_deriva(self) -> None:
        self.contratti.update_contratto(self.contratto_id, {"listino_versione_bloccata": True})
        self._attiva_contratto()
        v3 = self._versione("V3", self.inizio - timedelta(days=5))
        fn_change_versione_state(self.listino_id, v3, {"stato": "ATTIVA"})
        contesto = self.contratti.get_contesto_pricing(self.contratto_id)
        self.assertEqual(
            (contesto["listino_versione_id"], contesto["listino_versione_corrente_id"],
             contesto["drift_versione_listino"]),
            (self.v2, v3, True),
        )

    # 3. Senza listino non c'e' un prezzo da bloccare: il CHECK del DB arriva
    #    tradotto sul campo, in creazione e in modifica.
    def test_senza_listino_e_un_errore_sul_campo(self) -> None:
        senza = self._contratto(None)
        for nome, chiamata in (
            ("creazione", lambda: self._contratto(None, listino_versione_bloccata=True)),
            ("modifica", lambda: self.contratti.update_contratto(senza, {"listino_versione_bloccata": True})),
        ):
            with self.subTest(nome):
                errore = self._rifiuto(chiamata)
                self.assertEqual(errore.code, "E_VENDITE_VALIDATION")
                self.assertEqual((errore.context or {}).get("field"), "listino_versione_bloccata")

    # 4. L'offerta: stessa scelta, stesso giro.
    def test_l_offerta_porta_la_scelta(self) -> None:
        offerta_id = self._riga(
            "SELECT offerta_id FROM dbops.fn_pgtap_crea_offerta('bloccati', 'BOZZA', %s, %s)",
            [self.mondo["billing_account_id"], self.listino_id],
        )["offerta_id"]
        servizio = OfferteService()
        self.assertIs(servizio.get_offerta(offerta_id)["listino_versione_bloccata"], False)
        for scelta in (True, False):
            out = servizio.aggiorna_offerta(offerta_id, {"listino_versione_bloccata": scelta})
            self.assertIs(out["listino_versione_bloccata"], scelta)

    # 5. «Chiudi» su V2: il contratto attivo resta senza prezzi dal giorno dopo, e
    #    l'anteprima non scrive. A prezzi bloccati non conta.
    def test_chiudi_dice_chi_resta_senza_prezzi(self) -> None:
        fine = self.inizio + timedelta(days=20)
        corpo = {"valido_al": fine.isoformat(), "dry_run": True}

        def conto() -> dict[str, Any]:
            out = fn_programma_chiusura_versione(self.listino_id, self.v2, corpo)
            return dict(out["contratti_senza_prezzi"])

        self.assertEqual(conto(), {"contratti": 0, "dal": None})  # in bozza non conta
        with transaction.atomic():
            self._attiva_contratto()
            self.assertEqual(conto(), {"contratti": 1, "dal": fine + timedelta(days=1)})
            versione = self.repo.get_versione(self.listino_id, self.v2)
            assert versione is not None
            self.assertIsNone(versione["valido_al"])
            transaction.set_rollback(True)
        self.contratti.update_contratto(self.contratto_id, {"listino_versione_bloccata": True})
        self._attiva_contratto()
        self.assertEqual(conto(), {"contratti": 0, "dal": None})

    # 6. «Attiva» di una V3 con una fine: chiude V2 e, dopo la propria fine,
    #    lascia scoperto il contratto.
    def test_attiva_dice_chi_resta_senza_prezzi(self) -> None:
        self._attiva_contratto()
        fine = self.inizio + timedelta(days=60)
        v3 = self._versione("V3", self.inizio + timedelta(days=30), fine)
        out = fn_change_versione_state(self.listino_id, v3, {"stato": "ATTIVA", "dry_run": True})
        self.assertEqual(out["contratti_senza_prezzi"], {"contratti": 1, "dal": fine + timedelta(days=1)})
