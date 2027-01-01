# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La vetrina del negozio sul DB vero, con la sessione dell'operatore:
#        gli articoli in vendita, le categorie, le righe comuni a tutte le
#        aziende, e chi non puo' scrivere.
# Note: ⭐ CASI COSTRUITI, in transazione annullata, col mondo dei pgTAP. Le
#       regole dei verbi le provano `shop/test-negozio-letture-e-prezzo-v1` e
#       `shop/test-negozio-liste-operatore-v1`.
# ------------------------------------------------------------

"""Indice test (opt-in `ZEROERP_TEST_DB_E2E=1`).

1. test_la_vetrina_e_le_sue_categorie — la categoria nasce, la riga la prende, si toglie
   dalla vendita; la categoria spenta non si sceglie piu'
2. test_ordinamento_e_ricerca_reggono_sul_db — ogni colonna delle due whitelist, la ricerca
3. test_le_righe_comuni_si_vedono_e_non_si_scrivono — la riga e la categoria del super
   admin stanno nella lista dell'operatore; lui non le scrive
4. test_i_rifiuti_portano_il_campo — doppione, articolo che non c'e', categoria che non
   c'e', corpo sbagliato
5. test_con_la_sola_lettura_si_legge_e_non_si_scrive
6. test_il_picker_e_il_verbo_dicono_lo_stesso — «Metti in vendita» (R-16): dalla rotta del
   picker, senza `documento_id`, la merce e' ammessa e il servizio resta in elenco col suo
   motivo; il verbo rifiuta lo stesso articolo. Un articolo ritirato non entra con una riga
   nuova (`E_ARTICOLO_OBSOLETO`, sul campo)
"""

from __future__ import annotations

import unittest
from typing import Any
from unittest.mock import patch
from uuid import uuid4

from django.contrib.auth.models import User
from django.db import connection, transaction
from rest_framework.test import APIClient

from apps.core.api.multi_veste_token_serializer import emetti_refresh_veste
from apps.core.db._helpers import row_to_dict
from apps.core.tests.db_e2e import (
    apri_contesto_su,
    apri_super_admin_costruito,
    apri_transazione_annullata,
    richiedi_db_provvisto,
)
from apps.shop.db.vetrina_repository import CATEGORIE_ORDER_COLS, VENDIBILI_ORDER_COLS

_VETRINA = "/api/v1/negozio/vetrina/"
_CATEGORIE = "/api/v1/negozio/categorie/"


class VetrinaDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto()

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        cancello = patch("apps.core.api.jwt_audit_authentication.verifica_obblighi", return_value=None)
        cancello.start()
        self.addCleanup(cancello.stop)
        self.mondo = self._uno("SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('vetrina be')")
        self.operatore = self.mondo["operatore_auth_user_id"]
        self.azienda = self.mondo["emittente_soggetto_ruolo_id"]

    @staticmethod
    def _uno(sql: str, *params: Any) -> dict[str, Any]:
        with connection.cursor() as cur:
            cur.execute(sql, list(params))
            riga = row_to_dict(cur)
        assert riga is not None
        return riga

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
            risposta = getattr(http, metodo)(url, corpo, **({} if metodo == "get" else {"format": "json"}))
            transaction.set_rollback(rifiutata)
        return risposta

    def _ok(self, metodo: str, url: str, corpo: Any = None) -> dict[str, Any]:
        risposta = self._http(metodo, url, corpo)
        self.assertEqual(risposta.status_code, 200, risposta.content)
        return risposta.json()["data"]

    def _rifiuto(self, status: int, codice: str, metodo: str, url: str, corpo: Any = None) -> dict[str, Any]:
        risposta = self._http(metodo, url, corpo, rifiutata=True)
        errore = risposta.json()["error"]
        self.assertEqual((risposta.status_code, errore["code"]), (status, codice), risposta.content)
        return errore

    def _riga(self, articolo: str, query: str = "") -> dict[str, Any]:
        righe = self._ok("get", f"{_VETRINA}{query}")["results"]
        return next(r for r in righe if r["articolo_id"] == str(self.mondo[articolo]))

    def _categoria(self, codice: str, **extra: Any) -> int:
        return self._ok("post", _CATEGORIE, {"codice": codice, "descrizione": f"Nome {codice}", **extra})["categoria_id"]

    def test_la_vetrina_e_le_sue_categorie(self) -> None:
        vetrina = self._ok("get", _VETRINA)
        self.assertEqual(vetrina["count"], 5)
        riga = self._riga("articolo_s_id")
        self.assertEqual(
            (riga["vendibile"], riga["generale"], riga["categoria_ids"], riga["emittente_soggetto_ruolo_id"]),
            (True, False, [], self.azienda),
        )
        self.assertEqual(riga["id"], riga["articolo_vendibile_id"])

        # Il codice si scrive in maiuscolo; l'azienda e' quella di chi agisce.
        tubi = self._categoria("tubi", ordine=2)
        valvole = self._categoria("VALVOLE", ordine=1)
        categorie = self._ok("get", _CATEGORIE)["results"]
        self.assertEqual([(c["codice"], c["emittente_soggetto_ruolo_id"]) for c in categorie],
                         [("VALVOLE", self.azienda), ("TUBI", self.azienda)])

        articolo = str(self.mondo["articolo_s_id"])
        scritta = self._ok("put", _VETRINA, {
            "articolo_id": articolo, "vendibile": True, "omaggio": True, "categoria_ids": [tubi, valvole],
        })
        riga = self._riga("articolo_s_id")
        self.assertEqual(scritta["articolo_vendibile_id"], riga["articolo_vendibile_id"])
        self.assertEqual((riga["omaggio"], riga["categorie"], sorted(riga["categoria_ids"])),
                         (True, "Nome VALVOLE, Nome tubi", sorted([tubi, valvole])))
        self.assertEqual(self._ok("get", f"{_CATEGORIE}?search=tubi")["results"][0]["articoli_numero"], 1)

        # Senza `categoria_ids` le categorie restano; la lista vuota le toglie.
        self._ok("put", _VETRINA, {"articolo_id": articolo, "vendibile": False})
        riga = self._riga("articolo_s_id")
        self.assertEqual((riga["vendibile"], len(riga["categoria_ids"])), (False, 2))
        self.assertEqual(self._ok("get", f"{_VETRINA}?vendibile=true")["count"], 4)
        self._ok("put", _VETRINA, {"articolo_id": articolo, "vendibile": True, "categoria_ids": []})
        self.assertEqual(self._riga("articolo_s_id")["categoria_ids"], [])

        # La categoria spenta resta in lista e non si sceglie piu'.
        self._ok("put", f"{_CATEGORIE}{tubi}/", {"codice": "TUBI", "descrizione": "Tubi e raccordi", "attivo": False})
        self.assertEqual(self._ok("get", f"{_CATEGORIE}?attivo=true")["count"], 1)
        spenta = next(c for c in self._ok("get", _CATEGORIE)["results"] if c["categoria_id"] == tubi)
        self.assertEqual((spenta["descrizione"], spenta["attivo"], spenta["ordine"]), ("Tubi e raccordi", False, 2))
        sceglibili = self._ok("get", f"{_CATEGORIE}sceglibili/")
        self.assertEqual([c["categoria_id"] for c in sceglibili["results"]], [valvole])

    def test_ordinamento_e_ricerca_reggono_sul_db(self) -> None:
        self._categoria("UNA")
        for url, colonne, attese in ((_VETRINA, VENDIBILI_ORDER_COLS, 5), (_CATEGORIE, CATEGORIE_ORDER_COLS, 1)):
            for colonna in colonne:
                with self.subTest(url=url, colonna=colonna):
                    self.assertEqual(self._ok("get", f"{url}?order_by={colonna}&order_dir=desc")["count"], attese)
        codice = self._riga("articolo_s_id")["articolo_codice"]
        self.assertEqual(self._ok("get", f"{_VETRINA}?search={codice}")["count"], 1)
        self.assertEqual(self._ok("get", f"{_CATEGORIE}?search=una")["count"], 1)
        self.assertEqual(self._http("get", f"{_VETRINA}?order_by=boh").status_code, 400)

    def test_le_righe_comuni_si_vedono_e_non_si_scrivono(self) -> None:
        articolo = str(self.mondo["articolo_s_id"])
        mia = self._categoria("MIA")
        with connection.cursor() as cur:
            apri_super_admin_costruito(cur, etichetta="vetrina comune")
            cur.execute("SELECT shop.fn_categoria_scrivi(NULL, NULL, 'COMUNE', 'Per tutti', 0, true)")
            comune = cur.fetchone()[0]
            cur.execute(
                "SELECT shop.fn_vendibile_scrivi(%s::uuid, NULL, true, false, ARRAY[%s]::bigint[])", [articolo, comune],
            )
            riga_comune = cur.fetchone()[0]
            apri_contesto_su(cur, self.operatore)

        # La riga comune sta accanto a quella dell'azienda, non al suo posto.
        righe = [r for r in self._ok("get", _VETRINA)["results"] if r["articolo_id"] == articolo]
        self.assertEqual(
            sorted((r["generale"], r["emittente_soggetto_ruolo_id"]) for r in righe),
            [(False, self.azienda), (True, None)],
        )
        self.assertEqual(next(r for r in righe if r["generale"])["articolo_vendibile_id"], riga_comune)
        self.assertEqual(self._ok("get", f"{_VETRINA}?search=Per tutti")["count"], 1)

        def sceglibili(query: str = "") -> list[int]:
            return [c["categoria_id"] for c in self._ok("get", f"{_CATEGORIE}sceglibili/{query}")["results"]]

        # Una riga d'azienda sceglie fra le sue e le comuni; una riga comune fra le sole comuni.
        self.assertEqual(sorted(sceglibili()), sorted([mia, comune]))
        self.assertEqual(sorted(sceglibili(f"?emittente_soggetto_ruolo_id={self.azienda}")), sorted([mia, comune]))
        self.assertEqual(sceglibili("?generale=true"), [comune])
        self._ok("put", _VETRINA, {"articolo_id": articolo, "vendibile": True, "categoria_ids": [mia, comune]})

        # Le righe comuni le scrive il solo super admin.
        scritta = {"articolo_id": articolo, "vendibile": False, "generale": True}
        self._rifiuto(403, "E_MODIFICA_RISERVATA_AMMINISTRATORE", "put", _VETRINA, scritta)
        self._rifiuto(
            403, "E_MODIFICA_RISERVATA_AMMINISTRATORE", "post", _CATEGORIE,
            {"codice": "X", "descrizione": "x", "generale": True},
        )
        self._rifiuto(
            403, "E_MODIFICA_RISERVATA_AMMINISTRATORE", "put", f"{_CATEGORIE}{comune}/",
            {"codice": "COMUNE", "descrizione": "Mia"},
        )
        # L'azienda di un altro: la stessa porta dello scope.
        self._rifiuto(403, "E_SCOPE_EMITTENTE", "put", _VETRINA, {**scritta, "generale": False, "emittente_soggetto_ruolo_id": 999999999})

    def test_i_rifiuti_portano_il_campo(self) -> None:
        self._categoria("DOPPIA")
        doppione = self._rifiuto(400, "E_VALIDATION_INPUT", "post", _CATEGORIE, {"codice": "doppia", "descrizione": "x"})
        self.assertEqual(doppione["fields"], ["codice"])
        articolo = str(self.mondo["articolo_s_id"])
        for metodo, url, corpo, status, codice, campo in (
            ("put", _VETRINA, {"articolo_id": str(uuid4()), "vendibile": True}, 400, "E_SHOP_ARTICOLO_NON_MERCE", "articolo_id"),
            ("put", _VETRINA, {"articolo_id": articolo}, 400, "E_VALIDATION_INPUT", "vendibile"),
            ("put", _VETRINA, {"articolo_id": "boh", "vendibile": True}, 400, "E_VALIDATION_INPUT", "articolo_id"),
            ("put", _VETRINA, {"articolo_id": articolo, "vendibile": True, "categoria_ids": [0]}, 400, "E_VALIDATION_INPUT", "categoria_ids"),
            ("put", _VETRINA, {"articolo_id": articolo, "vendibile": True, "categoria_ids": [999999999]}, 404, "E_SHOP_CATEGORIA_NON_TROVATA", "categoria_ids"),
            ("post", _CATEGORIE, {"descrizione": "senza codice"}, 400, "E_VALIDATION_INPUT", "codice"),
            ("post", _CATEGORIE, {"codice": "C" * 31, "descrizione": "x"}, 400, "E_VALIDATION_INPUT", "codice"),
            ("put", f"{_CATEGORIE}999999999/", {"codice": "X", "descrizione": "x"}, 404, "E_SHOP_CATEGORIA_NON_TROVATA", "categoria_id"),
        ):
            with self.subTest(url=url, corpo=corpo):
                self.assertEqual(self._rifiuto(status, codice, metodo, url, corpo)["fields"], [campo])
        self._rifiuto(400, "E_VALIDATION_INPUT", "put", _VETRINA, {"articolo_id": articolo, "vendibile": True, "prezzo": 1})

    def test_con_la_sola_lettura_si_legge_e_non_si_scrive(self) -> None:
        self._uno(
            "SELECT dbops.fn_pgtap_concedi_livello_area(%s, 'shop', 'LETTURA'::config.livello_accesso)", self.operatore,
        )
        self.assertEqual(self._ok("get", _VETRINA)["count"], 5)
        self.assertEqual(self._ok("get", _CATEGORIE)["count"], 0)
        self._ok("get", f"{_CATEGORIE}sceglibili/")
        for metodo, url, corpo in (
            ("put", _VETRINA, {"articolo_id": str(self.mondo["articolo_s_id"]), "vendibile": False}),
            ("post", _CATEGORIE, {"codice": "X", "descrizione": "x"}),
            ("put", f"{_CATEGORIE}1/", {"codice": "X", "descrizione": "x"}),
        ):
            with self.subTest(url=url, metodo=metodo):
                self.assertEqual(self._http(metodo, url, corpo, rifiutata=True).status_code, 403)

    def test_il_picker_e_il_verbo_dicono_lo_stesso(self) -> None:
        with connection.cursor() as cur:
            apri_contesto_su(cur, self.operatore)
        natura = self._uno("SELECT id FROM config.nature_vendita WHERE codice_interno = 'SERVIZIO_UNA_TANTUM'")["id"]
        servizio = self._uno(
            "SELECT dbops.fn_pgtap_crea_articolo('PICKVETRSRV', p_gestito => false, p_natura_vendita_id => %s) AS id",
            natura,
        )["id"]
        merce = self._uno("SELECT codice FROM catalogo.articoli WHERE id = %s", self.mondo["articolo_s_id"])["codice"]

        def picker(cerca: str) -> dict[str, Any]:
            url = f"/api/v1/catalogo/articoli/lookup/?documento=ARTICOLO_VENDIBILE&search={cerca}"
            return {r["id"]: r for r in self._ok("get", url)["results"]}

        ammesso = picker(merce)[str(self.mondo["articolo_s_id"])]
        self.assertIsNone(ammesso["motivo"])
        escluso = picker("PICKVETRSRV")[str(servizio)]
        self.assertEqual(
            (escluso["motivo"]["reason"], escluso["motivo"]["reason_key"]),
            ("NATURA_NON_MERCE", "shop.vetrina.articolo_reason.natura_non_merce"),
        )
        rifiuto = self._rifiuto(
            400, "E_SHOP_ARTICOLO_NON_MERCE", "put", _VETRINA, {"articolo_id": str(servizio), "vendibile": True},
        )
        self.assertEqual(rifiuto["fields"], ["articolo_id"])

        # Ritirato: non entra con una riga nuova, e il picker lo dice prima.
        ritirato = self._uno("SELECT dbops.fn_pgtap_crea_articolo('PICKVETRRIT') AS id")["id"]
        self._uno(
            "UPDATE catalogo.articoli SET obsoleto_dal = script.fn_data_operativa() WHERE id = %s RETURNING id", ritirato,
        )
        self.assertIsNotNone(picker("PICKVETRRIT")[str(ritirato)]["motivo"])
        rifiuto = self._rifiuto(
            409, "E_ARTICOLO_OBSOLETO", "put", _VETRINA, {"articolo_id": str(ritirato), "vendibile": True},
        )
        self.assertEqual(rifiuto["fields"], ["articolo_id"])

