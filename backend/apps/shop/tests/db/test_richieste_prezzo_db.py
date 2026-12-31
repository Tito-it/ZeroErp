# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le richieste di prezzo del negozio sul DB vero, con la sessione
#        dell'operatore: la coda, la risposta, il rifiuto, e chi non puo'.
# Note: ⭐ CASI COSTRUITI, in transazione annullata, col mondo dei pgTAP. Le
#       regole dei verbi le provano `shop/test-negozio-richieste-prezzo-v1` e
#       `shop/test-negozio-liste-operatore-v1`.
# ------------------------------------------------------------

"""Indice test (opt-in `ZEROERP_TEST_DB_E2E=1`).

1. test_la_coda_e_la_risposta — la richiesta in attesa; dopo la risposta esce dal filtro
   e il gesto e' spento col motivo
2. test_i_rifiuti_del_verbo_portano_il_campo — prezzo, data, motivo; richiesta gia' decisa 409
3. test_ordinamento_e_ricerca_reggono_sul_db — ogni colonna della whitelist, la ricerca
4. test_senza_l_azione_si_legge_e_non_si_decide — 200 sulla lista, 403 sul gesto
5. test_l_avviso_non_fallito_non_riparte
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
from apps.shop.db.richieste_prezzo_repository import RICHIESTE_PREZZO_ORDER_COLS
from apps.shop.services.richieste_prezzo_service import AZIONE_RISPONDI_PREZZO

_URL = "/api/v1/negozio/richieste-prezzo/"


class NegozioRichiestePrezzoDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto()

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        cancello = patch("apps.core.api.jwt_audit_authentication.verifica_obblighi", return_value=None)
        cancello.start()
        self.addCleanup(cancello.stop)
        self.mondo = self._uno("SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('richieste be')")
        self.operatore = self.mondo["operatore_auth_user_id"]
        self.righe = self._chiedi_i_prezzi()
        self._contesto("OPERATORE", self.operatore)

    @staticmethod
    def _uno(sql: str, *params: Any) -> dict[str, Any]:
        with connection.cursor() as cur:
            cur.execute(sql, list(params))
            riga = row_to_dict(cur)
        assert riga is not None
        return riga

    def _contesto(self, ruolo: str, utente: int, identita: Any = "") -> None:
        self._uno(
            "SELECT set_config('app.ruolo_applicativo', %s, true), set_config('app.current_user_id', %s, true), "
            "set_config('app.current_identita_id', %s, true)", ruolo, str(utente), str(identita),
        )

    # Scopo: due richieste del cliente, su articoli che non hanno piu' un prezzo.
    def _chiedi_i_prezzi(self) -> list[int]:
        m = self.mondo
        self._uno("DELETE FROM anagrafiche.categorie_clienti_listini WHERE listino_id = %s RETURNING id", m["listino_id"])
        self._contesto("CLIENTE", m["cliente_auth_user_id"], m["cliente_identita_id"])
        righe = []
        for articolo in ("articolo_s_id", "articolo_t_id"):
            v = self._uno("SELECT shop.fn_carrello_metti(%s, %s, NULL, 3) AS v", m["cliente_id"], m[articolo])["v"]
            carrello = json.loads(v) if isinstance(v, str) else v
            riga = next(r for r in carrello["righe"] if r["articolo_id"] == str(m[articolo]))
            self._uno("SELECT shop.fn_carrello_chiedi_prezzo(%s, %s)", m["cliente_id"], riga["riga_id"])
            righe.append(riga["riga_id"])
        return righe

    def _concedi(self) -> None:
        self._uno("SELECT dbops.fn_pgtap_concedi_azione(%s, %s)", self.operatore, AZIONE_RISPONDI_PREZZO)

    # Scopo: una chiamata dell'operatore, in un savepoint se deve essere rifiutata.
    def _http(self, metodo: str, url: str, corpo: Any = None, *, rifiutata: bool = False):
        veste = self._uno(
            "SELECT script.fn_veste_di_riferimento(%s, 'OPERATORE'::config.ruolo_applicativo) AS id", self.operatore,
        )["id"]
        access = emetti_refresh_veste(
            User.objects.get(id=self.operatore), {"id": veste, "ruolo_applicativo": "OPERATORE"},
        ).access_token
        http = APIClient()
        http.credentials(HTTP_AUTHORIZATION=f"Bearer {access}", HTTP_IDEMPOTENCY_KEY=f"test-{uuid4()}")
        with transaction.atomic():
            risposta = getattr(http, metodo)(url, corpo, **({"format": "json"} if metodo == "post" else {}))
            transaction.set_rollback(rifiutata)
        return risposta

    def _coda(self, query: str = "") -> dict[str, Any]:
        risposta = self._http("get", f"{_URL}{query}")
        self.assertEqual(risposta.status_code, 200, risposta.content)
        return risposta.json()["data"]

    def _domani(self, giorni: int = 1) -> str:
        return str(self._uno("SELECT script.fn_data_operativa() + %s AS d", giorni)["d"])

    def test_la_coda_e_la_risposta(self) -> None:
        self._concedi()
        coda = self._coda("?stato=IN_ATTESA")
        self.assertEqual([r["riga_id"] for r in coda["results"]], self.righe)
        self.assertIsNone(coda["results"][0]["risposta_blocco_reason"])

        fatto = self._http("post", f"{_URL}{self.righe[0]}/rispondi/", {"prezzo": 80.5, "valido_fino": self._domani()})
        self.assertEqual(fatto.status_code, 200, fatto.content)
        self.assertEqual([r["riga_id"] for r in self._coda("?stato=IN_ATTESA")["results"]], self.righe[1:])
        (decisa,) = self._coda("?stato=RISPOSTA")["results"]
        self.assertEqual((float(decisa["risposta_prezzo"]), decisa["avviso_stato"]), (80.5, "DA_FARE"))
        self.assertTrue(decisa["risposta_da"])
        self.assertEqual(decisa["risposta_blocco_reason_key"], "shop.richieste_prezzo.azione_reason.non_in_attesa")

        rifiutata = self._http("post", f"{_URL}{self.righe[1]}/rifiuta/", {"motivo": "Fuori produzione"})
        self.assertEqual(rifiutata.status_code, 200, rifiutata.content)
        self.assertEqual(self._coda("?stato=RIFIUTATA")["results"][0]["rifiuto_motivo"], "Fuori produzione")

    def test_i_rifiuti_del_verbo_portano_il_campo(self) -> None:
        self._concedi()
        riga = self.righe[0]
        for gesto, corpo, codice, campo in (
            ("rispondi", {"prezzo": 0, "valido_fino": self._domani()}, "E_SHOP_PREZZO_RISPOSTA_NON_VALIDO", "prezzo"),
            ("rispondi", {"prezzo": 1e13, "valido_fino": self._domani()}, "E_VALIDATION_INPUT", "prezzo"),
            ("rispondi", {"valido_fino": self._domani()}, "E_SHOP_PREZZO_RISPOSTA_NON_VALIDO", "prezzo"),
            ("rispondi", {"prezzo": 5, "valido_fino": self._domani(-1)}, "E_SHOP_SCADENZA_NON_VALIDA", "valido_fino"),
            ("rispondi", {"prezzo": 5}, "E_SHOP_SCADENZA_NON_VALIDA", "valido_fino"),
            ("rifiuta", {"motivo": "  "}, "E_SHOP_MOTIVO_OBBLIGATORIO", "motivo"),
        ):
            with self.subTest(gesto=gesto, corpo=corpo):
                risposta = self._http("post", f"{_URL}{riga}/{gesto}/", corpo, rifiutata=True)
                errore = risposta.json()["error"]
                self.assertEqual((risposta.status_code, errore["code"], errore["fields"]), (400, codice, [campo]))
        self._http("post", f"{_URL}{riga}/rifiuta/", {"motivo": "no"})
        di_nuovo = self._http("post", f"{_URL}{riga}/rifiuta/", {"motivo": "no"}, rifiutata=True)
        self.assertEqual((di_nuovo.status_code, di_nuovo.json()["error"]["code"]), (409, "E_SHOP_RICHIESTA_NON_APERTA"))

    def test_ordinamento_e_ricerca_reggono_sul_db(self) -> None:
        for colonna in RICHIESTE_PREZZO_ORDER_COLS:
            with self.subTest(colonna=colonna):
                self.assertEqual(self._coda(f"?order_by={colonna}&order_dir=desc")["count"], 2)
        codice = self._coda()["results"][0]["articolo_codice"]
        self.assertEqual(self._coda(f"?search={codice}")["count"], 1)
        self.assertEqual(self._http("get", f"{_URL}?stato=BOH").status_code, 400)

    def test_senza_l_azione_si_legge_e_non_si_decide(self) -> None:
        self.assertEqual(self._coda()["count"], 2)
        risposta = self._http(
            "post", f"{_URL}{self.righe[0]}/rispondi/", {"prezzo": 5, "valido_fino": self._domani()}, rifiutata=True,
        )
        self.assertEqual(risposta.status_code, 403)

    def test_l_avviso_non_fallito_non_riparte(self) -> None:
        self._concedi()
        risposta = self._http("post", f"{_URL}{self.righe[0]}/riparti-avviso/", {}, rifiutata=True)
        self.assertEqual((risposta.status_code, risposta.json()["error"]["code"]), (409, "E_SHOP_AVVISO_NON_FALLITO"))
