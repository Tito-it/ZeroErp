# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: «Conferma la vendita» su ordine e bolla e «fai ripartire la conferma
#        per mail», dalle ROTTE vere al DATABASE VERO: le colonne in lista e nel
#        dettaglio, i verbi, i rifiuti (brief-negozio-area-clienti §13.4
#        richiesta 5).
# Note: Le regole le provano i pgTAP `shop/test-negozio-freno-bolla-v1` e
#       `shop/test-negozio-invio-mail-v1`. Transazione ANNULLATA. Opt-in
#       `ZEROERP_TEST_DB_E2E=1` (acceso in CI).
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) l'ordine di un cliente sospeso si conferma, con chi e quando; due volte 409; senza l'azione 403
2) la bolla nata da un ordine si conferma sull'ordine (409); quella senza ordine da se'
3) la conferma per mail: NULL su un ordine dell'operatore, fallita riparte, due volte 409
4) documento inesistente: 404 sulle tre rotte
5) l'export non porta le colonne delle azioni
"""
from __future__ import annotations

import json
import unittest
from typing import Any
from unittest.mock import patch
from uuid import uuid4

from django.contrib.auth.models import User
from django.db import connection, transaction
from rest_framework.test import APIClient

from apps.core.api.multi_veste_token_serializer import emetti_refresh_veste
from apps.core.db._helpers import row_to_dict
from apps.core.tests.db_e2e import apri_transazione_annullata, richiedi_db_provvisto
from apps.vendite.services import ordini_service

_ORDINI = "/api/v1/vendite/ordini/"
_DDT = "/api/v1/vendite/ddt/"


class VenditaAzioniDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto("vendite.fn_ddt_conferma_vendita(bigint)")

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        cancello = patch("apps.core.api.jwt_audit_authentication.verifica_obblighi", return_value=None)
        cancello.start()
        self.addCleanup(cancello.stop)
        self.mondo = self._uno("SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('vendita azioni be')")
        self.operatore = self.mondo["operatore_auth_user_id"]
        self._contesto("OPERATORE", self.operatore)

    @staticmethod
    def _uno(sql: str, *params: Any) -> dict[str, Any]:
        with connection.cursor() as cur:
            cur.execute(sql, list(params))
            riga = row_to_dict(cur)
        assert riga is not None
        return riga

    def _json(self, sql: str, *params: Any) -> dict[str, Any]:
        v = self._uno(sql, *params)["v"]
        return json.loads(v) if isinstance(v, str) else v

    def _contesto(self, ruolo: str, utente: int, identita: Any = "") -> None:
        self._uno(
            "SELECT set_config('app.ruolo_applicativo', %s, true), set_config('app.current_user_id', %s, true), "
            "set_config('app.current_identita_id', %s, true)", ruolo, str(utente), str(identita),
        )

    # Scopo: un ordine confermato dell'operatore, su un articolo senza magazzino.
    def _ordine(self) -> int:
        self.articolo = self._uno(
            "SELECT dbops.fn_pgtap_crea_articolo(%s::varchar, false) AS id", f"BEVA-{uuid4().hex[:8]}",
        )["id"]
        return self._uno(
            "SELECT ordine_id FROM dbops.fn_pgtap_crea_ordine_con_righe("
            "'vendita azioni be', 'CONFERMATO', %s, 1, 10, %s)",
            self.mondo["billing_account_id"], self.articolo,
        )["ordine_id"]

    def _sospendi(self) -> None:
        self._uno(
            "UPDATE anagrafiche.clienti SET data_sospensione = script.fn_data_operativa(), "
            "stato_cliente_id = (SELECT id FROM config.stati_cliente WHERE codice_interno = 'SC') "
            "WHERE id = %s RETURNING id", self.mondo["cliente_id"],
        )

    def _concedi(self) -> None:
        self._uno("SELECT dbops.fn_pgtap_concedi_azione(%s, 'emetti_ordine')", self.operatore)

    def _http(self, metodo: str, url: str, *, rifiutata: bool = False):
        veste = self._uno(
            "SELECT script.fn_veste_di_riferimento(%s, 'OPERATORE'::config.ruolo_applicativo) AS id", self.operatore,
        )["id"]
        access = emetti_refresh_veste(
            User.objects.get(id=self.operatore), {"id": veste, "ruolo_applicativo": "OPERATORE"},
        ).access_token
        http = APIClient()
        http.credentials(HTTP_AUTHORIZATION=f"Bearer {access}", HTTP_IDEMPOTENCY_KEY=f"test-{uuid4()}")
        with transaction.atomic():
            risposta = getattr(http, metodo)(url, **({"data": {}, "format": "json"} if metodo == "post" else {}))
            transaction.set_rollback(rifiutata)
        return risposta

    def _ok(self, metodo: str, url: str) -> dict[str, Any]:
        risposta = self._http(metodo, url)
        self.assertEqual(200, risposta.status_code, risposta.content)
        return risposta.json()["data"]

    def _rifiuto(self, stato: int, codice: str, url: str) -> None:
        risposta = self._http("post", url, rifiutata=True)
        self.assertEqual(
            (stato, codice), (risposta.status_code, risposta.json()["error"]["code"]), risposta.content,
        )

    def _in_lista(self, base: str, documento_id: int) -> dict[str, Any]:
        righe = self._ok("get", f"{base}?limit=100")["results"]
        return next(r for r in righe if r["id"] == documento_id)

    def test_conferma_la_vendita_dell_ordine(self) -> None:
        ordine = self._ordine()
        self.assertFalse(self._in_lista(_ORDINI, ordine)["cliente_sospeso"])
        self._sospendi()
        riga = self._in_lista(_ORDINI, ordine)
        self.assertTrue(riga["cliente_sospeso"])
        self.assertIsNone(riga["vendita_conferma_blocco_reason"])

        url = f"{_ORDINI}{ordine}/conferma-vendita/"
        self._concedi()
        self._ok("post", url)
        for letta in (self._in_lista(_ORDINI, ordine), self._ok("get", f"{_ORDINI}{ordine}/")):
            self.assertTrue(letta["vendita_confermata_at"])
            self.assertEqual(User.objects.get(id=self.operatore).username, letta["vendita_confermata_da"])
            self.assertEqual("VENDITA_GIA_CONFERMATA", letta["vendita_conferma_blocco_reason"])
            self.assertEqual("CONFERMATO", letta["stato_codice_interno"])
        self._rifiuto(409, "E_ORDINE_VENDITA_GIA_CONFERMATA", url)
        # Il livello pieno sulle vendite porta gia' l'azione: qui gli si nega.
        self._uno("SELECT dbops.fn_pgtap_nega_azione(%s, 'emetti_ordine')", self.operatore)
        self.assertEqual(403, self._http("post", url, rifiutata=True).status_code)

    def test_conferma_la_vendita_della_bolla(self) -> None:
        ordine = self._ordine()
        da_ordine = self._uno(
            "SELECT ddt_id FROM dbops.fn_pgtap_crea_ddt_da_ordine('vendita azioni be', 'DRAFT', p_ordine_id => %s)",
            ordine,
        )["ddt_id"]
        da_sola = self._uno(
            "SELECT ddt_id FROM dbops.fn_pgtap_crea_ddt_senza_ordine('vendita azioni be', 'DRAFT', %s, 1, 10, %s)",
            self.mondo["billing_account_id"], self.articolo,
        )["ddt_id"]
        self._sospendi()
        self._concedi()
        self.assertEqual(
            "SI_CONFERMA_SULL_ORDINE", self._in_lista(_DDT, da_ordine)["vendita_conferma_blocco_reason"],
        )
        self._rifiuto(409, "E_DDT_VENDITA_SI_CONFERMA_SULL_ORDINE", f"{_DDT}{da_ordine}/conferma-vendita/")
        self._ok("post", f"{_ORDINI}{ordine}/conferma-vendita/")
        self.assertTrue(self._ok("get", f"{_DDT}{da_ordine}/")["vendita_confermata"])

        prima = self._ok("get", f"{_DDT}{da_sola}/")
        self.assertEqual((True, False, None), (
            prima["cliente_sospeso"], prima["vendita_confermata"], prima["vendita_conferma_blocco_reason"],
        ))
        self._ok("post", f"{_DDT}{da_sola}/conferma-vendita/")
        self.assertTrue(self._in_lista(_DDT, da_sola)["vendita_confermata"])
        self._rifiuto(409, "E_ORDINE_VENDITA_GIA_CONFERMATA", f"{_DDT}{da_sola}/conferma-vendita/")

    # Scopo: l'ordine che il cliente conferma dal carrello.
    def _ordine_del_negozio(self) -> tuple[int, int]:
        m = self.mondo
        self._contesto("CLIENTE", m["cliente_auth_user_id"], m["cliente_identita_id"])
        cliente = m["cliente_id"]
        self._uno("SELECT shop.fn_carrello_metti(%s, %s, NULL, 2)", cliente, m["articolo_s_id"])
        dove = self._uno("SELECT origine, indirizzo_id FROM shop.fn_indirizzi_consegna(%s) LIMIT 1", cliente)
        self._uno("SELECT shop.fn_carrello_consegna(%s, %s, %s)", cliente, dove["origine"], dove["indirizzo_id"])
        k = self._json("SELECT shop.fn_carrello(%s) AS v", cliente)
        ordine = self._json(
            "SELECT shop.fn_carrello_conferma(%s, %s, %s, %s) AS v",
            cliente, k["carrello_id"], k["versione"], k["totale_con_iva"],
        )["ordine_id"]
        self._contesto("OPERATORE", self.operatore)
        return ordine, k["carrello_id"]

    # Scopo: il processo delle mail esaurisce i tentativi.
    def _fallisci_la_mail(self, carrello: int) -> None:
        with connection.cursor() as cur:
            cur.execute("SET CONSTRAINTS ALL DEFERRED")
        tecnico = self._uno(
            "SELECT dbops.fn_pgtap_fixture_crea_utente_tecnico('invia_conferme_negozio', %s, NULL) AS id",
            self.mondo["emittente_codice"],
        )["id"]
        self._contesto("OPERATORE", tecnico)
        for _ in range(20):
            esito = self._uno("SELECT shop.fn_invio_fallito('CONFERMA', %s, 'posta giu') AS s", carrello)["s"]
            if esito == "FALLITA":
                break
        self.assertEqual("FALLITA", esito)
        self._contesto("OPERATORE", self.operatore)

    def test_riparte_la_conferma_per_mail(self) -> None:
        mio = self._ordine()
        self.assertIsNone(self._in_lista(_ORDINI, mio)["conferma_mail_stato"])
        ordine, carrello = self._ordine_del_negozio()
        url = f"{_ORDINI}{ordine}/riparti-conferma-mail/"
        self._rifiuto(409, "E_SHOP_CONFERMA_NON_FALLITA", url)
        self._fallisci_la_mail(carrello)
        riga = self._in_lista(_ORDINI, ordine)
        self.assertEqual(("FALLITA", "posta giu", None), (
            riga["conferma_mail_stato"], riga["conferma_mail_ultimo_errore"], riga["riparti_blocco_reason"],
        ))
        self._ok("post", url)
        self.assertEqual("DA_FARE", self._ok("get", f"{_ORDINI}{ordine}/")["conferma_mail_stato"])
        self._rifiuto(409, "E_SHOP_CONFERMA_NON_FALLITA", url)

    def test_il_documento_che_non_c_e(self) -> None:
        self._concedi()
        for url, codice in (
            (f"{_ORDINI}2000000000/conferma-vendita/", "E_ORD_NOT_FOUND"),
            (f"{_ORDINI}2000000000/riparti-conferma-mail/", "E_ORD_NOT_FOUND"),
            (f"{_DDT}2000000000/conferma-vendita/", "E_DDT_NOT_FOUND"),
        ):
            with self.subTest(url):
                self._rifiuto(404, codice, url)

    def test_l_export_non_le_porta(self) -> None:
        self._ordine()
        righe, _ = ordini_service.list_ordini_rows(auth_user_id=self.operatore, limit=5, offset=0)
        self.assertTrue(righe)
        self.assertNotIn("cliente_sospeso", righe[0])
