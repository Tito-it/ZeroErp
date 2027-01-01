# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le rotte del negozio sul DB vero, dalla sessione di una veste CLIENTE:
#        la giuntura fra le funzioni `shop.fn_*` e l'envelope.
# Note: ⭐ CASI COSTRUITI, in transazione annullata, col mondo dei pgTAP
#       (`dbops.fn_pgtap_crea_mondo_negozio`). Le regole del negozio le provano
#       i pgTAP `shop/test-negozio-*`: qui si prova cio' che loro non vedono,
#       cioe' firme, tipi, status e forma della risposta.
#       ⚠️ Il cliente del mondo e' una societa', che senza secondo fattore il
#       cancello degli obblighi ferma prima della view: il cancello ha i suoi
#       test, e qui si toglie.
# ------------------------------------------------------------

"""Indice test (opt-in `ZEROERP_TEST_DB_E2E=1`).

1. test_le_letture_del_cliente — clienti, categorie, catalogo (pagina, ricerca, oltre
   l'ultima pagina), scheda, indirizzi, carrello vuoto
2. test_dal_carrello_all_ordine — metti, consegna, conferma, «I miei ordini»; la seconda
   conferma rende lo stesso ordine
3. test_il_prezzo_da_chiedere — la richiesta ferma la quantita', e la conferma
4. test_i_rifiuti_hanno_il_loro_status — cliente di un altro 404, versione e totale non
   visti 409, corpo sbagliato 400 col campo
5. test_gli_ordini_per_periodo — gli estremi compresi; il totale di una pagina oltre
   l'ultima e' quello del periodo; una data che non e' una data 400
6. test_le_forniture_e_la_consegna_abituale — la fornitura, la scelta, il carrello che
   nasce con quella consegna; l'indirizzo non ammesso
7. test_il_pdf_dell_ordine — senza stampa il dettaglio lo dice e lo scarico e' rifiutato;
   con la stampa esce il file, col suo nome
8. test_l_immagine_di_un_articolo — miniatura, file conservato, 304; l'immagine di un
   articolo fuori dalla vetrina non c'e', nemmeno con l'ETag giusto
"""

from __future__ import annotations

import hashlib
import tempfile
import unittest
from datetime import timedelta
from io import BytesIO
from pathlib import Path
from typing import Any
from unittest.mock import patch
from uuid import uuid4

from django.contrib.auth.models import User
from django.db import connection, transaction
from PIL import Image
from rest_framework.test import APIClient

from apps.core.api.multi_veste_token_serializer import emetti_refresh_veste
from apps.core.db._helpers import row_to_dict
from apps.core.services.storage.filesystem import build_filesystem_storage
from apps.core.tests.db_e2e import (
    apri_contesto_su,
    apri_transazione_annullata,
    richiedi_db_provvisto,
)

_BASE = "/api/v1/portale/negozio"


class NegozioDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto()

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        cancello = patch("apps.core.api.jwt_audit_authentication.verifica_obblighi", return_value=None)
        cancello.start()
        self.addCleanup(cancello.stop)
        with connection.cursor() as cur:
            cur.execute("SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio(%s)", ["negozio be"])
            mondo = row_to_dict(cur)
        assert mondo is not None
        self.mondo = mondo
        self.cliente = f"{_BASE}/clienti/{mondo['cliente_id']}"
        utente = User.objects.get(id=mondo["cliente_auth_user_id"])
        access = emetti_refresh_veste(
            utente, {"id": mondo["cliente_identita_id"], "ruolo_applicativo": "CLIENTE"},
        ).access_token
        self.http = APIClient()
        self.http.credentials(HTTP_AUTHORIZATION=f"Bearer {access}")
        # Lo storage dei file che il cliente scarica: una cartella del test.
        cartella = tempfile.TemporaryDirectory()
        self.addCleanup(cartella.cleanup)
        self.storage = build_filesystem_storage(root=Path(cartella.name), prefix="documenti")
        deposito = patch("apps.portale.services.negozio_service.get_storage", return_value=self.storage)
        deposito.start()
        self.addCleanup(deposito.stop)

    # Scopo: un gesto dell'operatore del mondo sul DB, fuori dalle rotte. La
    #        chiamata HTTP successiva riapre il contesto del cliente.
    def _da_operatore(self, sql: str, params: list[Any]) -> Any:
        with connection.cursor() as cur:
            apri_contesto_su(cur, self.mondo["operatore_auth_user_id"])
            cur.execute(sql, params)
            return cur.fetchone()

    def _ordine_confermato(self) -> dict[str, Any]:
        self._metti("articolo_s_id", 2)
        carrello = self._scegli_consegna()
        return self._ok("post", f"{self.cliente}/carrello/conferma/", self._visto(carrello))

    # Scopo: una chiamata che deve riuscire; ne rende il `data`.
    def _ok(self, metodo: str, url: str, corpo: dict[str, Any] | None = None) -> Any:
        risposta = self._chiama(metodo, url, corpo)
        self.assertEqual(risposta.status_code, 200, risposta.content)
        return risposta.json()["data"]

    def _chiama(self, metodo: str, url: str, corpo: dict[str, Any] | None = None):
        extra = {"HTTP_IDEMPOTENCY_KEY": f"test-{uuid4()}"} if metodo == "post" else {}
        return getattr(self.http, metodo)(url, corpo, format="json" if corpo is not None else None, **extra)

    # Scopo: una chiamata che il negozio rifiuta con quello status e quel codice.
    # ⚠️ In un savepoint suo: l'errore del DB interrompe la transazione che lo
    #    contiene, e qui e' quella di tutto il test.
    def _rifiuto(self, status: int, codice: str, metodo: str, url: str, corpo=None) -> dict[str, Any]:
        with transaction.atomic():
            risposta = self._chiama(metodo, url, corpo)
            transaction.set_rollback(True)
        errore = risposta.json()["error"]
        self.assertEqual((risposta.status_code, errore["code"]), (status, codice), risposta.content)
        return errore

    def _metti(self, articolo: str, quantita: Any) -> dict[str, Any]:
        return self._ok("put", f"{self.cliente}/carrello/articoli/{self.mondo[articolo]}/", {"quantita": quantita})

    def _scegli_consegna(self) -> dict[str, Any]:
        primo = self._ok("get", f"{self.cliente}/indirizzi-consegna/")["results"][0]
        return self._ok("put", f"{self.cliente}/carrello/consegna/", {
            "origine": primo["origine"], "indirizzo_id": primo["indirizzo_id"],
        })

    @staticmethod
    def _visto(carrello: dict[str, Any]) -> dict[str, Any]:
        return {
            "carrello_id": carrello["carrello_id"], "versione": carrello["versione"],
            "totale_visto": carrello["totale_con_iva"],
        }

    def test_le_letture_del_cliente(self) -> None:
        clienti = self._ok("get", f"{_BASE}/clienti/")
        self.assertEqual([c["cliente_id"] for c in clienti["results"]], [self.mondo["cliente_id"]])
        self.assertIs(clienti["results"][0]["prezzi_iva_inclusa"], False)
        self.assertEqual(self._ok("get", f"{self.cliente}/categorie/"), {"count": 0, "results": []})

        catalogo = self._ok("get", f"{self.cliente}/articoli/")
        # F e' in vendita ma fuori da ogni listino: non si vede.
        self.assertEqual(catalogo["count"], 4)
        per_id = {r["articolo_id"]: r for r in catalogo["results"]}
        semplice = per_id[str(self.mondo["articolo_s_id"])]
        self.assertEqual(float(semplice["imponibile"]), 95.0)
        self.assertNotIn("total_count", semplice)
        self.assertEqual(per_id[str(self.mondo["articolo_z_id"])]["motivo_key"], "zero_non_omaggio")

        pagina = self._ok("get", f"{self.cliente}/articoli/?limit=1&offset=1")
        self.assertEqual((pagina["count"], len(pagina["results"])), (4, 1))
        oltre = self._ok("get", f"{self.cliente}/articoli/?limit=10&offset=50")
        self.assertEqual((oltre["count"], oltre["results"]), (4, []))
        cercato = self._ok("get", f"{self.cliente}/articoli/?search={semplice['codice'].lower()}")
        self.assertEqual([r["codice"] for r in cercato["results"]], [semplice["codice"]])

        scheda = self._ok("get", f"{self.cliente}/articoli/{self.mondo['articolo_k_id']}/")
        self.assertTrue(scheda["e_kit"])
        self.assertEqual(scheda["unita"][0]["imponibile"], 30)
        self.assertTrue(self._ok("get", f"{self.cliente}/indirizzi-consegna/")["count"])

        carrello = self._ok("get", f"{self.cliente}/carrello/")
        self.assertIsNone(carrello["carrello_id"])
        self.assertEqual(carrello["motivi"][0]["codice"], "E_SHOP_CARRELLO_VUOTO")

    def test_dal_carrello_all_ordine(self) -> None:
        self._metti("articolo_s_id", 2)
        self._metti("articolo_t_id", 1)
        carrello = self._metti("articolo_t_id", 0)
        self.assertEqual([r["quantita"] for r in carrello["righe"]], [2])
        carrello = self._scegli_consegna()
        self.assertTrue(carrello["confermabile"], carrello["motivi"])

        ordine = self._ok("post", f"{self.cliente}/carrello/conferma/", self._visto(carrello))
        self.assertEqual(ordine["totale_con_iva"], carrello["totale_con_iva"])
        di_nuovo = self._ok("post", f"{self.cliente}/carrello/conferma/", self._visto(carrello))
        self.assertEqual(di_nuovo["ordine_id"], ordine["ordine_id"])

        ordini = self._ok("get", f"{_BASE}/ordini/")
        self.assertEqual((ordini["count"], ordini["results"][0]["ordine_id"]), (1, ordine["ordine_id"]))
        # Da dove e' nato (R-15): il canale arriva in elenco, nel dettaglio e
        # nella risposta della conferma.
        self.assertEqual((ordini["results"][0]["canale_origine"], ordine["canale_origine"]), ("SHOP", "SHOP"))
        self.assertEqual(self._ok("get", f"{_BASE}/ordini/{ordine['ordine_id']}/"), ordine)
        self.assertEqual(self._ok("get", f"{self.cliente}/carrello/")["righe"], [])

    def test_il_prezzo_da_chiedere(self) -> None:
        # Senza il listino della categoria l'articolo si vede e non ha un prezzo.
        with connection.cursor() as cur:
            apri_contesto_su(cur, self.mondo["operatore_auth_user_id"])
            cur.execute(
                "DELETE FROM anagrafiche.categorie_clienti_listini WHERE listino_id = %s", [self.mondo["listino_id"]],
            )
            self.assertEqual(cur.rowcount, 1)
        riga = self._metti("articolo_s_id", 3)["righe"][0]
        self.assertEqual((riga["stato"], riga["richiedibile"]), ("SENZA_PREZZO", True))
        carrello = self._ok("post", f"{self.cliente}/carrello/righe/{riga['riga_id']}/chiedi-prezzo/", {})
        riga = carrello["righe"][0]
        self.assertEqual((riga["stato"], riga["modificabile"]), ("IN_ATTESA", False))
        self.assertTrue(riga["prezzo_chiesto_at"])
        articolo = f"{self.cliente}/carrello/articoli/{self.mondo['articolo_s_id']}/"
        self._rifiuto(409, "E_SHOP_RIGA_FERMA", "put", articolo, {"quantita": 4})
        carrello = self._scegli_consegna()
        self._rifiuto(
            409, "E_SHOP_RIGA_IN_ATTESA", "post", f"{self.cliente}/carrello/conferma/", self._visto(carrello),
        )

    def test_i_rifiuti_hanno_il_loro_status(self) -> None:
        altrui = f"{_BASE}/clienti/999999999"
        self._rifiuto(404, "E_CLIENTE_NON_TROVATO", "get", f"{altrui}/articoli/")
        self._rifiuto(404, "E_CLIENTE_NON_TROVATO", "get", f"{altrui}/carrello/")
        self._rifiuto(404, "E_SHOP_ARTICOLO_NON_TROVATO", "get", f"{self.cliente}/articoli/{uuid4()}/")
        self._rifiuto(404, "E_ORD_NOT_FOUND", "get", f"{_BASE}/ordini/999999999/")

        articolo = f"{self.cliente}/carrello/articoli/{self.mondo['articolo_s_id']}/"
        self.assertEqual(self._rifiuto(400, "E_VALIDATION_INPUT", "put", articolo, {})["fields"], ["quantita"])
        self._rifiuto(400, "E_VALIDATION_INPUT", "put", articolo, {"quantita": 1, "prezzo": 1})
        # Oltre la colonna: un rifiuto sul campo, non un errore tecnico.
        troppa = self._rifiuto(400, "E_VALIDATION_INPUT", "put", articolo, {"quantita": 1e13})
        self.assertEqual(troppa["fields"], ["quantita"])
        self._rifiuto(400, "E_SHOP_UOM_NON_AMMESSA", "put", articolo, {"quantita": 1, "uom_id": 999999999})

        self._metti("articolo_s_id", 1)
        carrello = self._scegli_consegna()
        conferma = f"{self.cliente}/carrello/conferma/"
        visto = self._visto(carrello)
        self._rifiuto(409, "E_SHOP_CARRELLO_CAMBIATO", "post", conferma, {**visto, "versione": visto["versione"] + 1})
        self._rifiuto(409, "E_SHOP_TOTALE_CAMBIATO", "post", conferma, {**visto, "totale_visto": 1})
        self._rifiuto(400, "E_VALIDATION_INPUT", "post", conferma, {**visto, "versione": 3_000_000_000})

    def test_gli_ordini_per_periodo(self) -> None:
        ordine = self._ordine_confermato()
        giorno = self._da_operatore("SELECT data FROM vendite.ordini WHERE id = %s", [ordine["ordine_id"]])[0]
        ieri, domani = giorno - timedelta(days=1), giorno + timedelta(days=1)
        for query, attesi in (
            (f"?data_da={giorno}&data_a={giorno}", 1),
            (f"?data_da={ieri}", 1),
            (f"?data_a={domani}", 1),
            (f"?data_a={ieri}", 0),
            (f"?data_da={domani}", 0),
            # Oltre l'ultima pagina il totale lo da' il conteggio di ripiego.
            (f"?data_da={giorno}&limit=10&offset=50", 1),
            (f"?data_a={ieri}&limit=10&offset=50", 0),
        ):
            with self.subTest(query=query):
                self.assertEqual(self._ok("get", f"{_BASE}/ordini/{query}")["count"], attesi)
        risposta = self._chiama("get", f"{_BASE}/ordini/?data_da=ieri")
        self.assertEqual(risposta.status_code, 400, risposta.content)

    def test_le_forniture_e_la_consegna_abituale(self) -> None:
        (fornitura,) = self._ok("get", f"{_BASE}/forniture/")["results"]
        self.assertEqual(fornitura["cliente_id"], self.mondo["cliente_id"])
        self.assertTrue(fornitura["consegna_modificabile"])
        self.assertFalse(fornitura["consegna_scelta"])

        candidati = self._ok("get", f"{self.cliente}/indirizzi-consegna/")["results"]
        scelto = candidati[-1]
        chiave = {"origine": scelto["origine"], "indirizzo_id": scelto["indirizzo_id"]}
        riletta = self._ok("put", f"{self.cliente}/consegna-abituale/", chiave)
        self.assertEqual(
            (riletta["consegna_scelta"], riletta["consegna_origine"], riletta["consegna_indirizzo_id"]),
            (True, scelto["origine"], scelto["indirizzo_id"]),
        )
        self.assertEqual(self._ok("get", f"{_BASE}/forniture/")["results"], [riletta])
        # Il carrello nuovo nasce con la consegna abituale gia' scelta.
        consegna = self._metti("articolo_s_id", 1)["consegna"]
        self.assertEqual((consegna["origine"], consegna["indirizzo_id"]), (scelto["origine"], scelto["indirizzo_id"]))

        consegna_abituale = f"{self.cliente}/consegna-abituale/"
        self._rifiuto(
            400, "E_SHOP_INDIRIZZO_NON_AMMESSO", "put", consegna_abituale, {**chiave, "indirizzo_id": 999999999},
        )
        errore = self._rifiuto(400, "E_VALIDATION_INPUT", "put", consegna_abituale, {**chiave, "origine": "ALTRO"})
        self.assertEqual(errore["fields"], ["origine"])
        self._rifiuto(
            404, "E_CLIENTE_NON_TROVATO", "put", f"{_BASE}/clienti/999999999/consegna-abituale/", chiave,
        )

    def test_il_pdf_dell_ordine(self) -> None:
        ordine = self._ordine_confermato()
        pdf = f"{_BASE}/ordini/{ordine['ordine_id']}/pdf/"
        self.assertEqual(
            (ordine["pdf_disponibile"], ordine["pdf_motivo_key"]),
            (False, "shop.documenti.pdf_reason.non_disponibile"),
        )
        self._rifiuto(409, "E_SHOP_PDF_NON_DISPONIBILE", "get", pdf)
        self._rifiuto(404, "E_ORD_NOT_FOUND", "get", f"{_BASE}/ordini/999999999/pdf/")
        self._rifiuto(404, "E_FATTURA_NON_TROVATA", "get", "/api/v1/portale/fatture/999999999/pdf/")

        # La stampa dell'ordine, come la lascia il processo delle mail.
        file_id = self._da_operatore(
            "SELECT file_id FROM dbops.fn_pgtap_crea_stampa('ORDINE_VENDITA', %s, NULL, %s, 'ORDINE_VENDITA')",
            [ordine["ordine_id"], self.mondo["emittente_fiscale_id"]],
        )[0]
        chiave, nome = self._da_operatore(
            "SELECT storage_key, file_name FROM documenti.documenti_generati_file WHERE id = %s", [file_id],
        )
        contenuto = b"%PDF-1.4 ordine di prova"
        self.storage.write(chiave, contenuto, content_type="application/pdf")

        self.assertIs(self._ok("get", f"{_BASE}/ordini/{ordine['ordine_id']}/")["pdf_disponibile"], True)
        risposta = self._chiama("get", pdf)
        self.assertEqual(risposta.status_code, 200, risposta.content)
        self.assertEqual(risposta.content, contenuto)
        self.assertEqual(risposta["Content-Type"], "application/pdf")
        self.assertIn("attachment", risposta["Content-Disposition"])
        self.assertIn(nome, risposta["Content-Disposition"])

    def test_l_immagine_di_un_articolo(self) -> None:
        uscita = BytesIO()
        Image.new("RGB", (900, 600), "red").save(uscita, format="PNG")
        contenuto = uscita.getvalue()
        sha = hashlib.sha256(contenuto).hexdigest()

        # Una sull'articolo in vetrina, una su quello fuori da ogni listino.
        def carica(articolo: str) -> int:
            chiave = f"articoli/{self.mondo[articolo]}/{uuid4().hex}.png"
            self.storage.write(chiave, contenuto, content_type="image/png")
            return self._da_operatore(
                "SELECT catalogo.fn_aggiungi_immagine_articolo("
                "%s::uuid, 'image/png', 'foto.png', %s::bigint, %s::text, %s::varchar)",
                [self.mondo[articolo], len(contenuto), chiave, sha],
            )[0]

        self._da_operatore(
            "SELECT dbops.fn_pgtap_concedi_livello_area(%s, 'catalogo', 'TUTTO'::config.livello_accesso)",
            [self.mondo["operatore_auth_user_id"]],
        )
        in_vista, fuori = carica("articolo_s_id"), carica("articolo_f_id")

        scheda = self._ok("get", f"{self.cliente}/articoli/{self.mondo['articolo_s_id']}/")
        self.assertEqual([i["immagine_id"] for i in scheda["immagini"]], [in_vista])
        immagine = f"{self.cliente}/immagini/{in_vista}/"

        miniatura = self._chiama("get", f"{immagine}miniatura/")
        self.assertEqual((miniatura.status_code, miniatura["Content-Type"]), (200, "image/png"))
        self.assertEqual(Image.open(BytesIO(miniatura.content)).size, (480, 320))
        self.assertEqual(miniatura["Cache-Control"], "private, no-cache")
        nota = self.http.get(f"{immagine}miniatura/", HTTP_IF_NONE_MATCH=miniatura["ETag"])
        self.assertEqual((nota.status_code, nota.content), (304, b""))

        intera = self._chiama("get", immagine)
        self.assertEqual((intera.status_code, intera.content), (200, contenuto))
        self.assertEqual(intera["ETag"], f'"{sha}"')

        # Fuori dalla vetrina, di un altro cliente, o inesistente: uguale. E
        # l'ETag giusto non basta: il DB si chiede prima.
        for url in (f"{self.cliente}/immagini/{fuori}/", f"{self.cliente}/immagini/{fuori}/miniatura/",
                    f"{self.cliente}/immagini/999999999/"):
            self._rifiuto(404, "E_ARTICOLO_IMMAGINE_NON_TROVATA", "get", url)
        with transaction.atomic():
            negata = self.http.get(f"{self.cliente}/immagini/{fuori}/", HTTP_IF_NONE_MATCH=f'"{sha}"')
            transaction.set_rollback(True)
        self.assertEqual(negata.status_code, 404)
        self._rifiuto(404, "E_CLIENTE_NON_TROVATO", "get", f"{_BASE}/clienti/999999999/immagini/{in_vista}/")
