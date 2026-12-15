# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test degli endpoint HTTP del dominio `pagamenti`.
# Note: Il service e' mockato: qui si prova il CONTRATTO — che le rotte
#       esistano, che chiedano il JWT, che i filtri arrivino tradotti e che
#       le scritture pretendano la chiave di idempotenza.
# ------------------------------------------------------------

"""
Indice test eseguiti:
1)  PagamentiRotteTests.test_le_rotte_esistono
2)  PagamentiAuthTests.test_lista_richiede_jwt
3)  PagamentiAuthTests.test_dettaglio_richiede_jwt
4)  PagamentiAuthTests.test_registra_richiede_jwt
5)  DistinteListApiTests.test_lista_ok
6)  DistinteListApiTests.test_filtri_arrivano_tradotti
7)  DistinteListApiTests.test_stato_e_origine_normalizzati_maiuscoli
8)  DistinteListApiTests.test_data_malformata_400
9)  DistinteListApiTests.test_creazione_senza_idempotency_key_rifiutata
10) DistinteListApiTests.test_creazione_con_idempotency_key_ok
11) DistintaDetailApiTests.test_dettaglio_ok
12) DistintaDetailApiTests.test_patch_passa_il_payload_al_service
13) RegistrazioneApiTests.test_anteprima_ok
14) RegistrazioneApiTests.test_registrazione_restituisce_la_ricevuta_intatta
15) Slice3RotteTests.test_le_rotte_della_slice_3_esistono
16) Slice3ApiTests.test_abbina_senza_idempotency_key_rifiutato
17) Slice3ApiTests.test_abbina_ok
17a) Slice3ApiTests.test_elimina_senza_idempotency_key_rifiutato
17b) Slice3ApiTests.test_elimina_ok
17c) Slice3ApiTests.test_crea_riga_con_destinazione_passa_al_service
18) Slice3ApiTests.test_coda_filtri_tradotti
19) Slice3ApiTests.test_saldo_rata_ok
20) Slice3ApiTests.test_saldo_fattura_ok
20a) Slice3ApiTests.test_saldo_fattura_escludi_riga_arriva_al_service
20b) Slice3ApiTests.test_saldo_fattura_escludi_riga_non_numerico_400
21) Slice5RotteTests.test_le_rotte_delle_sistemazioni_esistono
22) Slice5ApiTests.test_eccedenze_filtri_tradotti
23) Slice5ApiTests.test_registrazione_senza_idempotency_key_rifiutata
24) Slice5ApiTests.test_conferma_ok
25) Slice5ApiTests.test_annulla_ok
26) RipensamentoApiTests.test_la_rotta_esiste_e_non_e_intercettata
27) RipensamentoApiTests.test_senza_idempotency_key_rifiutata
28) RipensamentoApiTests.test_il_payload_arriva_al_service_e_la_distinta_nuova_risale
29) RipensamentoApiTests.test_le_rotte_ritirate_non_esistono
29a) RipensamentoApiTests.test_la_lettura_della_capienza_non_chiede_la_chiave
30) ChiudiScartoApiTests.test_la_rotta_esiste_e_non_e_intercettata
31) ChiudiScartoApiTests.test_senza_idempotency_key_rifiutata
32) ChiudiScartoApiTests.test_il_payload_arriva_al_service
33) ChiudiScartoApiTests.test_lo_stesso_cancello_della_registrazione
34) IncassiDaRisolvereApiTests.test_la_rotta_esiste
35) IncassiDaRisolvereApiTests.test_i_parametri_arrivano_al_service
36) IncassiDaRisolvereApiTests.test_la_lista_dichiara_il_suo_codice
"""

from datetime import date
from unittest.mock import Mock, patch

from django.core.cache import cache
from django.test import Client
from django.urls import reverse

from apps.core.tests._helpers.jwt_mock import JwtMockedApiTest

_AUTH = patch(
    "rest_framework_simplejwt.authentication.JWTAuthentication.authenticate",
    return_value=(Mock(), None),
)

_LISTA = {
    "count": 1,
    "results": [{"id": 7, "codice": "CNT-0001", "origine": "MANUALE"}],
}

# ⚠️ Niente `righe` (dal 2026-09-18): sono una lista con la sua pagina.
_DETTAGLIO = {
    "distinta": {"id": 7, "codice": "CNT-0001", "righe_totali": 0},
    "stati_distinta": [],
    "stati_riga": [],
    "stati_richiedibili": ["VALIDATA", "BOZZA", "ANNULLATA"],
}


class PagamentiRotteTests(JwtMockedApiTest):
    # Scopo: Le otto rotte del dominio esistono e sono montate sotto
    #        /api/v1/pagamenti/. ⚠️ Fino al 2026-08-24 quel prefisso era un 404
    #        secco: questo test e' cio' che impedisce di tornarci.
    def test_le_rotte_esistono(self):
        self.assertEqual(
            reverse("pagamenti-distinte-list"), "/api/v1/pagamenti/distinte/"
        )
        self.assertEqual(
            reverse("pagamenti-distinta-detail", args=[7]),
            "/api/v1/pagamenti/distinte/7/",
        )
        self.assertEqual(
            reverse("pagamenti-distinta-righe", args=[7]),
            "/api/v1/pagamenti/distinte/7/righe/",
        )
        self.assertEqual(
            reverse("pagamenti-distinta-stato", args=[7]),
            "/api/v1/pagamenti/distinte/7/stato/",
        )
        self.assertEqual(
            reverse("pagamenti-distinta-anteprima-registrazione", args=[7]),
            "/api/v1/pagamenti/distinte/7/anteprima-registrazione/",
        )
        self.assertEqual(
            reverse("pagamenti-distinta-registra", args=[7]),
            "/api/v1/pagamenti/distinte/7/registra/",
        )
        self.assertEqual(
            reverse("pagamenti-riga-detail", args=[11]), "/api/v1/pagamenti/righe/11/"
        )
        self.assertEqual(
            reverse("pagamenti-riga-stato", args=[11]),
            "/api/v1/pagamenti/righe/11/stato/",
        )


class PagamentiAuthTests(JwtMockedApiTest):
    # Scopo: Prepara il contesto comune del test.
    def setUp(self) -> None:
        super().setUp()
        cache.clear()
        self.client = Client()

    # Scopo: Nessun endpoint del dominio e' pubblico.
    def test_lista_richiede_jwt(self):
        self.assertEqual(self.client.get("/api/v1/pagamenti/distinte/").status_code, 401)

    def test_dettaglio_richiede_jwt(self):
        self.assertEqual(
            self.client.get("/api/v1/pagamenti/distinte/7/").status_code, 401
        )

    # Scopo: ⚠️ Il gesto irreversibile per primo: un 401 qui e' l'ultima cosa
    #        che si vorrebbe scoprire mancante.
    def test_registra_richiede_jwt(self):
        self.assertEqual(
            self.client.post("/api/v1/pagamenti/distinte/7/registra/").status_code, 401
        )


class DistinteListApiTests(JwtMockedApiTest):
    come_super_admin = True
    # Scopo: Prepara il contesto comune del test.
    def setUp(self) -> None:
        super().setUp()
        cache.clear()
        self.client = Client()

    @_AUTH
    @patch("apps.pagamenti.api.views.pagamenti_service.list_distinte")
    def test_lista_ok(self, mocked, _auth):
        mocked.return_value = _LISTA
        response = self.client.get("/api/v1/pagamenti/distinte/")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["data"]["results"][0]["id"], 7)

    # Scopo: I filtri arrivano al service gia' tipizzati — la view traduce, il
    #        service non riparsa stringhe.
    @_AUTH
    @patch("apps.pagamenti.api.views.pagamenti_service.list_distinte")
    def test_filtri_arrivano_tradotti(self, mocked, _auth):
        mocked.return_value = _LISTA
        self.client.get(
            "/api/v1/pagamenti/distinte/"
            "?centro_riscossione_id=39&ente_incasso_id=4"
            "&data_da=2026-08-01&data_a=2026-08-31&limit=25&offset=25"
        )
        kwargs = mocked.call_args.kwargs
        self.assertEqual(kwargs["centro_riscossione_id"], 39)
        self.assertEqual(kwargs["ente_incasso_id"], 4)
        self.assertEqual(kwargs["data_da"], date(2026, 8, 1))
        self.assertEqual(kwargs["data_a"], date(2026, 8, 31))
        # La finestra arriva come `limit`/`offset` (dal 2026-10-21 un dialetto solo).
        self.assertEqual(kwargs["limit"], 25)
        self.assertEqual(kwargs["offset"], 25)

    # Scopo: I due vocabolari chiusi si confrontano in maiuscolo: `manuale` e
    #        `MANUALE` sono la stessa richiesta, e chiedere all'operatore di
    #        ricordarsene sarebbe una trappola.
    @_AUTH
    @patch("apps.pagamenti.api.views.pagamenti_service.list_distinte")
    def test_stato_e_origine_normalizzati_maiuscoli(self, mocked, _auth):
        mocked.return_value = _LISTA
        self.client.get("/api/v1/pagamenti/distinte/?stato=bozza&origine=manuale")
        kwargs = mocked.call_args.kwargs
        self.assertEqual(kwargs["stato"], "BOZZA")
        self.assertEqual(kwargs["origine"], "MANUALE")

    # Scopo: ⛔ Nessuna coercion silenziosa su una data malformata: un filtro
    #        che si spegne da solo mostra una lista che sembra completa.
    @_AUTH
    @patch("apps.pagamenti.api.views.pagamenti_service.list_distinte")
    def test_data_malformata_400(self, mocked, _auth):
        response = self.client.get("/api/v1/pagamenti/distinte/?data_da=ieri")
        self.assertEqual(response.status_code, 400)
        mocked.assert_not_called()

    # Scopo: ⚠️ Aprire una distinta e' una scrittura: senza chiave di
    #        idempotenza un doppio invio produrrebbe due documenti.
    @_AUTH
    @patch("apps.pagamenti.api.views.pagamenti_service.crea_distinta")
    def test_creazione_senza_idempotency_key_rifiutata(self, mocked, _auth):
        response = self.client.post(
            "/api/v1/pagamenti/distinte/",
            data={"centro_riscossione_id": 39, "data_contabile": "2026-08-24"},
            content_type="application/json",
        )
        self.assertEqual(response.json()["error"]["code"], "E_IDEMPOTENCY_KEY_REQUIRED")
        mocked.assert_not_called()

    @_AUTH
    @patch("apps.pagamenti.api.views.pagamenti_service.crea_distinta")
    def test_creazione_con_idempotency_key_ok(self, mocked, _auth):
        mocked.return_value = {**_DETTAGLIO, "gia_popolata": False}
        response = self.client.post(
            "/api/v1/pagamenti/distinte/",
            data={"centro_riscossione_id": 39, "data_contabile": "2026-08-24"},
            content_type="application/json",
            HTTP_IDEMPOTENCY_KEY="test-key-0001",
        )
        self.assertEqual(response.status_code, 200)
        self.assertFalse(response.json()["data"]["gia_popolata"])


class DistintaDetailApiTests(JwtMockedApiTest):
    come_super_admin = True
    # Scopo: Prepara il contesto comune del test.
    def setUp(self) -> None:
        super().setUp()
        cache.clear()
        self.client = Client()

    @_AUTH
    @patch("apps.pagamenti.api.views.pagamenti_service.get_distinta")
    def test_dettaglio_ok(self, mocked, _auth):
        mocked.return_value = _DETTAGLIO
        response = self.client.get("/api/v1/pagamenti/distinte/7/")
        self.assertEqual(response.status_code, 200)
        # ⭐ I cataloghi viaggiano col dettaglio: il frontend non li cabla.
        self.assertIn("stati_riga", response.json()["data"])

    @_AUTH
    @patch("apps.pagamenti.api.views.pagamenti_service.aggiorna_distinta")
    def test_patch_passa_il_payload_al_service(self, mocked, _auth):
        mocked.return_value = _DETTAGLIO
        response = self.client.patch(
            "/api/v1/pagamenti/distinte/7/",
            data={"importo_dichiarato": "1250.50"},
            content_type="application/json",
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(
            mocked.call_args.args[1], {"importo_dichiarato": "1250.50"}
        )


class RegistrazioneApiTests(JwtMockedApiTest):
    come_super_admin = True
    # Scopo: Prepara il contesto comune del test.
    def setUp(self) -> None:
        super().setUp()
        cache.clear()
        self.client = Client()

    @_AUTH
    @patch("apps.pagamenti.api.views.pagamenti_service.anteprima_registrazione")
    def test_anteprima_ok(self, mocked, _auth):
        mocked.return_value = {
            "contabile_id": 7,
            "righe_abbinate": 2,
            "totale_abbinate": "300.00",
            "righe_sospese": 1,
            "totale_sospese": "50.00",
            "righe_senza_movimento": [],
        }
        response = self.client.get(
            "/api/v1/pagamenti/distinte/7/anteprima-registrazione/"
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["data"]["righe_abbinate"], 2)

    # Scopo: 🔴 La ricevuta risale INTATTA, esito compreso. `NULLA_DA_POSTARE`
    #        non e' un errore e non diventa un 409: il database dice il fatto,
    #        e la frase la sceglie il frontend.
    @_AUTH
    @patch("apps.pagamenti.api.views.pagamenti_service.registra_distinta")
    def test_registrazione_restituisce_la_ricevuta_intatta(self, mocked, _auth):
        mocked.return_value = {
            "movimenti_creati": 0,
            "righe_postate": 0,
            "righe_da_attribuire": 0,
            "righe_scartate": 0,
            "totale_postato": "0.00",
            "totale_da_attribuire": "0.00",
            "esito": "NULLA_DA_POSTARE",
        }
        dichiarazione = {
            "righe_abbinate": 0, "totale_abbinate": "0",
            "righe_sospese": 0, "totale_sospese": "0",
        }
        response = self.client.post(
            "/api/v1/pagamenti/distinte/7/registra/",
            data=dichiarazione,
            content_type="application/json",
            HTTP_IDEMPOTENCY_KEY="test-key-0002",
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["data"]["esito"], "NULLA_DA_POSTARE")
        mocked.assert_called_once_with(7, dichiarazione)


class RipensamentoApiTests(JwtMockedApiTest):
    """Giro 2b — la rotta del ripensamento delle righe registrate."""
    come_super_admin = True

    _PAYLOAD = {
        "ripensamenti": [{
            "contabile_riga_id": 11,
            "destinazioni": [{"tipo": "NON_NOSTRA", "importo": "100.00"}],
        }],
        "motivo": "non era nostro",
    }

    def setUp(self) -> None:
        super().setUp()
        cache.clear()
        self.client = Client()

    # ⛔ La rotta sta PRIMA del pattern con l'id, come tutte le sue sorelle:
    #    `distinte/<id>/` la intercetterebbe e il POST finirebbe sul dettaglio.
    def test_la_rotta_esiste_e_non_e_intercettata(self):
        self.assertEqual(
            reverse("pagamenti-distinta-ripensa", args=[7]),
            "/api/v1/pagamenti/distinte/7/ripensa/",
        )

    # ⚠️ Scrive movimenti e una distinta nuova: senza chiave di idempotenza un
    #    doppio invio ripenserebbe due volte.
    @_AUTH
    @patch("apps.pagamenti.api.views.pagamenti_service.ripensa_righe")
    def test_senza_idempotency_key_rifiutata(self, mocked, _auth):
        response = self.client.post(
            "/api/v1/pagamenti/distinte/7/ripensa/",
            data=self._PAYLOAD,
            content_type="application/json",
        )
        self.assertEqual(response.status_code, 400)
        mocked.assert_not_called()

    # Scopo: il payload arriva al service com'e'; esito e distinta nuova
    #        risalgono nell'envelope.
    @_AUTH
    @patch("apps.pagamenti.api.views.pagamenti_service.ripensa_righe")
    def test_il_payload_arriva_al_service_e_la_distinta_nuova_risale(self, mocked, _auth):
        mocked.return_value = {
            "esito": {"distinta_id": 42, "distinta_codice": "CNT-0042", "esito": "POSTATA"},
            "distinta": {"id": 42, "codice": "CNT-0042"},
        }
        response = self.client.post(
            "/api/v1/pagamenti/distinte/7/ripensa/",
            data=self._PAYLOAD,
            content_type="application/json",
            HTTP_IDEMPOTENCY_KEY="test-key-ripensa-1",
        )
        self.assertEqual(response.status_code, 200)
        mocked.assert_called_once_with(7, self._PAYLOAD)
        self.assertEqual(response.json()["data"]["distinta"]["id"], 42)

    # Scopo: R-V-2 — `ripensa/fuori-capienza/` e' una LETTURA che viaggia in
    #        POST: risponde senza `Idempotency-Key`, e l'elenco risale intero.
    @_AUTH
    @patch("apps.pagamenti.api.views.pagamenti_service.list_ripensamento_fuori_capienza")
    def test_la_lettura_della_capienza_non_chiede_la_chiave(self, mocked, _auth):
        mocked.return_value = {"count": 1, "results": [{"contabile_riga_id": 11, "posizione": 1}]}
        corpo = {"ripensamenti": self._PAYLOAD["ripensamenti"]}
        response = self.client.post(
            "/api/v1/pagamenti/distinte/7/ripensa/fuori-capienza/",
            data=corpo,
            content_type="application/json",
        )
        self.assertEqual(response.status_code, 200)
        mocked.assert_called_once_with(7, corpo)
        self.assertEqual(response.json()["data"]["results"][0]["posizione"], 1)

    # ⛔ Correzione guidata e registrazione tardiva sono uscite col giro 2b:
    #    le loro rotte non esistono piu'.
    def test_le_rotte_ritirate_non_esistono(self):
        from django.urls import NoReverseMatch
        for nome, args in (("pagamenti-distinta-correggi", [7]), ("pagamenti-riga-registra", [11])):
            with self.subTest(nome):
                with self.assertRaises(NoReverseMatch):
                    reverse(nome, args=args)


class Slice3RotteTests(JwtMockedApiTest):
    # Scopo: Le sei rotte della slice 3 esistono e stanno dove il contratto
    #        dice. ⚠️ `rate/fuori-capienza/` deve stare PRIMA del pattern con
    #        l'id: l'ordine e' la regola, non la fortuna.
    def test_le_rotte_della_slice_3_esistono(self):
        self.assertEqual(
            reverse("pagamenti-riga-abbina", args=[11]),
            "/api/v1/pagamenti/righe/11/abbina/",
        )
        self.assertEqual(reverse("pagamenti-righe-coda"), "/api/v1/pagamenti/righe/")
        self.assertEqual(
            reverse("pagamenti-rate-fuori-capienza"),
            "/api/v1/pagamenti/rate/fuori-capienza/",
        )
        self.assertEqual(
            reverse("pagamenti-rata-saldo", args=[900]),
            "/api/v1/pagamenti/rate/900/saldo/",
        )
        self.assertEqual(
            reverse("pagamenti-fattura-saldo", args=[2263]),
            "/api/v1/pagamenti/fatture/2263/saldo/",
        )
        self.assertEqual(
            reverse("pagamenti-fattura-rate", args=[2263]),
            "/api/v1/pagamenti/fatture/2263/rate/",
        )


class Slice3ApiTests(JwtMockedApiTest):
    come_super_admin = True
    # Scopo: Prepara il contesto comune del test.
    def setUp(self) -> None:
        super().setUp()
        cache.clear()
        self.client = Client()

    # Scopo: Abbinare e' una scrittura, e la conferma della forzatura si
    #        ripete: senza chiave di idempotenza un doppio invio la applica due
    #        volte.
    @_AUTH
    @patch("apps.pagamenti.api.views.pagamenti_service.abbina_riga")
    def test_abbina_senza_idempotency_key_rifiutato(self, mocked, _auth):
        response = self.client.post(
            "/api/v1/pagamenti/righe/11/abbina/",
            data={"fattura_id": 2263, "billing_account_id": 41},
            content_type="application/json",
        )
        self.assertEqual(response.json()["error"]["code"], "E_IDEMPOTENCY_KEY_REQUIRED")
        mocked.assert_not_called()

    @_AUTH
    @patch("apps.pagamenti.api.views.pagamenti_service.abbina_riga")
    def test_abbina_ok(self, mocked, _auth):
        mocked.return_value = {"riga": {"id": 11, "stato_codice": "ABBINATA"}}
        response = self.client.post(
            "/api/v1/pagamenti/righe/11/abbina/",
            data={"fattura_id": 2263, "billing_account_id": 41, "forzata": True},
            content_type="application/json",
            HTTP_IDEMPOTENCY_KEY="test-key-0003",
        )
        self.assertEqual(response.status_code, 200)
        self.assertTrue(mocked.call_args.args[1]["forzata"])

    # Scopo: ⭐ D17 — `DELETE /righe/{id}/` e' una scrittura (attivo = false):
    #        senza chiave di idempotenza un doppio invio non e' distinguibile.
    @_AUTH
    @patch("apps.pagamenti.api.views.pagamenti_service.elimina_riga")
    def test_elimina_senza_idempotency_key_rifiutato(self, mocked, _auth):
        response = self.client.delete("/api/v1/pagamenti/righe/11/")
        self.assertEqual(response.json()["error"]["code"], "E_IDEMPOTENCY_KEY_REQUIRED")
        mocked.assert_not_called()

    # Scopo: Il metodo dice il verbo (api.md §Grammatica URL): niente
    #        `/elimina/` nel path, e la risposta risale intatta.
    @_AUTH
    @patch("apps.pagamenti.api.views.pagamenti_service.elimina_riga")
    def test_elimina_ok(self, mocked, _auth):
        mocked.return_value = {"riga_id": 11, "eliminata": True}
        response = self.client.delete(
            "/api/v1/pagamenti/righe/11/",
            HTTP_IDEMPOTENCY_KEY="test-key-0011",
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["data"], {"riga_id": 11, "eliminata": True})
        mocked.assert_called_once_with(11)

    # Scopo: ⭐ D16 — la destinazione viaggia col POST della riga, e arriva al
    #        service INTATTA: e' lui a decidere lo stato di nascita.
    @_AUTH
    @patch("apps.pagamenti.api.views.pagamenti_service.crea_riga")
    def test_crea_riga_con_destinazione_passa_al_service(self, mocked, _auth):
        mocked.return_value = {"riga": {"id": 11, "stato_codice": "ABBINATA"}}
        payload = {
            "importo": "400.00", "data_pagamento": "2026-09-14",
            "fattura_id": 2263, "scadenza_id": 900,
        }
        response = self.client.post(
            "/api/v1/pagamenti/distinte/7/righe/",
            data=payload,
            content_type="application/json",
            HTTP_IDEMPOTENCY_KEY="test-key-0012",
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(mocked.call_args.args[0], 7)
        self.assertEqual(mocked.call_args.args[1]["fattura_id"], 2263)
        self.assertEqual(mocked.call_args.args[1]["scadenza_id"], 900)

    @_AUTH
    @patch("apps.pagamenti.api.views.pagamenti_service.list_coda_righe")
    def test_coda_filtri_tradotti(self, mocked, _auth):
        mocked.return_value = {"count": 0, "results": []}
        self.client.get("/api/v1/pagamenti/righe/?coda=sospese&billing_account_id=41")
        kwargs = mocked.call_args.kwargs
        self.assertEqual(kwargs["coda"], "SOSPESE")
        self.assertEqual(kwargs["billing_account_id"], 41)

    @_AUTH
    @patch("apps.pagamenti.api.views.saldi_service.saldo_rata")
    def test_saldo_rata_ok(self, mocked, _auth):
        mocked.return_value = {"livello": "RATA", "residuo": "1000.00",
                               "in_lavorazione": "0", "incassato": "800.00",
                               "has_movimenti": True}
        response = self.client.get(
            "/api/v1/pagamenti/rate/900/saldo/?escludi_riga_id=11"
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(mocked.call_args.kwargs["escludi_riga_id"], 11)

    # Scopo: ⚠️ Il saldo di un documento sta in `pagamenti` e NON in `vendite`:
    #        le chiamate laterali fra moduli di pari livello non sono ammesse.
    #        Lo consuma il drawer fattura, quindi salta il controllo d'area.
    @_AUTH
    @patch("apps.pagamenti.api.views.saldi_service.saldo_documento")
    def test_saldo_fattura_ok(self, mocked, _auth):
        mocked.return_value = {"livello": "DOCUMENTO", "residuo": "500.00",
                               "in_lavorazione": "100.00", "incassato": None,
                               "has_movimenti": True}
        response = self.client.get("/api/v1/pagamenti/fatture/2263/saldo/")
        self.assertEqual(response.status_code, 200)
        self.assertIsNone(response.json()["data"]["incassato"])
        # Senza il parametro il service riceve `None`, non un'assenza: la firma
        # e' la stessa della rata.
        self.assertIsNone(mocked.call_args.kwargs["escludi_riga_id"])

    # Scopo: ⭐ P-6 (2026-09-18): anche il DOCUMENTO sa il «prima di se'». Il
    #        parametro ha lo stesso nome della rata e arriva al service come
    #        intero — e' cio' che il pannello «Destinazione» in modifica di una
    #        riga SENZA rata (il fondo fattura) chiede.
    @_AUTH
    @patch("apps.pagamenti.api.views.saldi_service.saldo_documento")
    def test_saldo_fattura_escludi_riga_arriva_al_service(self, mocked, _auth):
        mocked.return_value = {"livello": "DOCUMENTO", "residuo": "500.00",
                               "in_lavorazione": "0", "incassato": "300.00",
                               "has_movimenti": True}
        response = self.client.get(
            "/api/v1/pagamenti/fatture/2263/saldo/?escludi_riga_id=11"
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(mocked.call_args.kwargs["escludi_riga_id"], 11)

    # Scopo: ⛔ Un `escludi_riga_id` non numerico e' un 400 col campo, non un
    #        saldo letto SENZA esclusione: ignorarlo in silenzio farebbe leggere
    #        un «in lavorazione» che conta la riga che si sta correggendo — cioe'
    #        esattamente il numero che il parametro esiste per non mostrare.
    @_AUTH
    @patch("apps.pagamenti.api.views.saldi_service.saldo_documento")
    def test_saldo_fattura_escludi_riga_non_numerico_400(self, mocked, _auth):
        response = self.client.get(
            "/api/v1/pagamenti/fatture/2263/saldo/?escludi_riga_id=abc"
        )
        self.assertEqual(response.status_code, 400)
        mocked.assert_not_called()


class Slice5RotteTests(JwtMockedApiTest):
    # Scopo: Le cinque rotte del giro delle sistemazioni. ⚠️ `sistemazioni/<id>/`
    #        sta DOPO i due verbi: il pattern generico se li mangerebbe.
    def test_le_rotte_delle_sistemazioni_esistono(self):
        self.assertEqual(reverse("pagamenti-eccedenze"), "/api/v1/pagamenti/eccedenze/")
        self.assertEqual(
            reverse("pagamenti-sistemazioni"), "/api/v1/pagamenti/sistemazioni/"
        )
        self.assertEqual(
            reverse("pagamenti-sistemazione-conferma", args=[3]),
            "/api/v1/pagamenti/sistemazioni/3/conferma/",
        )
        self.assertEqual(
            reverse("pagamenti-sistemazione-annulla", args=[3]),
            "/api/v1/pagamenti/sistemazioni/3/annulla/",
        )
        self.assertEqual(
            reverse("pagamenti-fattura-sistemazioni", args=[2263]),
            "/api/v1/pagamenti/fatture/2263/sistemazioni/",
        )


class Slice5ApiTests(JwtMockedApiTest):
    come_super_admin = True
    # Scopo: Prepara il contesto comune del test.
    def setUp(self) -> None:
        super().setUp()
        cache.clear()
        self.client = Client()

    @_AUTH
    @patch("apps.pagamenti.api.views.sistemazioni_service.list_eccedenze")
    def test_eccedenze_filtri_tradotti(self, mocked, _auth):
        mocked.return_value = {"count": 0, "results": []}
        self.client.get("/api/v1/pagamenti/eccedenze/?chi_e_in_credito=cliente")
        self.assertEqual(mocked.call_args.kwargs["chi_e_in_credito"], "CLIENTE")

    # Scopo: Registrare una decisione e' una scrittura: senza chiave di
    #        idempotenza un doppio invio registra due atti sullo stesso denaro.
    @_AUTH
    @patch("apps.pagamenti.api.views.sistemazioni_service.crea_sistemazione")
    def test_registrazione_senza_idempotency_key_rifiutata(self, mocked, _auth):
        response = self.client.post(
            "/api/v1/pagamenti/sistemazioni/",
            data={"fattura_origine_id": 2263, "destinazione": "RIMBORSO",
                  "importo": "200.00"},
            content_type="application/json",
        )
        self.assertEqual(response.json()["error"]["code"], "E_IDEMPOTENCY_KEY_REQUIRED")
        mocked.assert_not_called()

    # Scopo: ⚠️ Il canale del rimborso viaggia alla CONFERMA.
    @_AUTH
    @patch("apps.pagamenti.api.views.sistemazioni_service.conferma_sistemazione")
    def test_conferma_ok(self, mocked, _auth):
        mocked.return_value = {"esito": {"contabile_id": 88, "fondo_source_id": None,
                                          "esito": "RIMBORSO"},
                               "sistemazione": {"id": 3, "stato": "CONFERMATA"}}
        response = self.client.post(
            "/api/v1/pagamenti/sistemazioni/3/conferma/",
            data={"ente_incasso_id": 4},
            content_type="application/json",
            HTTP_IDEMPOTENCY_KEY="test-key-0004",
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(mocked.call_args.args[1], {"ente_incasso_id": 4})
        self.assertEqual(response.json()["data"]["esito"]["contabile_id"], 88)

    @_AUTH
    @patch("apps.pagamenti.api.views.sistemazioni_service.annulla_sistemazione")
    def test_annulla_ok(self, mocked, _auth):
        mocked.return_value = {"sistemazione": {"id": 3, "stato": "ANNULLATA"}}
        response = self.client.post(
            "/api/v1/pagamenti/sistemazioni/3/annulla/",
            data={"motivo": "deciso altrimenti"},
            content_type="application/json",
            HTTP_IDEMPOTENCY_KEY="test-key-0005",
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["data"]["sistemazione"]["stato"], "ANNULLATA")


class ChiudiScartoApiTests(JwtMockedApiTest):
    """Giro 2b — la rotta della chiusura dello scarto di una riga."""
    come_super_admin = True

    def setUp(self) -> None:
        super().setUp()
        cache.clear()
        self.client = Client()

    # ⛔ La rotta sta PRIMA di `righe/<id>/`, come `abbina/` e `stato/`.
    def test_la_rotta_esiste_e_non_e_intercettata(self):
        self.assertEqual(
            reverse("pagamenti-riga-chiudi-scarto", args=[11]),
            "/api/v1/pagamenti/righe/11/chiudi-scarto/",
        )

    @_AUTH
    @patch("apps.pagamenti.api.views.pagamenti_service.chiudi_scartata")
    def test_senza_idempotency_key_rifiutata(self, mocked, _auth):
        response = self.client.post(
            "/api/v1/pagamenti/righe/11/chiudi-scarto/",
            data={"esito": "RESTITUITA"},
            content_type="application/json",
        )
        self.assertEqual(response.status_code, 400)
        mocked.assert_not_called()

    @_AUTH
    @patch("apps.pagamenti.api.views.pagamenti_service.chiudi_scartata")
    def test_il_payload_arriva_al_service(self, mocked, _auth):
        mocked.return_value = {"riga": {"id": 11, "esito_scarto": "RESTITUITA"}}
        response = self.client.post(
            "/api/v1/pagamenti/righe/11/chiudi-scarto/",
            data={"esito": "RESTITUITA", "nota": "bonifico di ritorno"},
            content_type="application/json",
            HTTP_IDEMPOTENCY_KEY="test-key-scarto-1",
        )
        self.assertEqual(response.status_code, 200)
        mocked.assert_called_once_with(11, {"esito": "RESTITUITA", "nota": "bonifico di ritorno"})

    # Scopo: 🔴 Ripensare e chiudere lo scarto hanno LO STESSO cancello della
    #        registrazione — non una porta piu' larga.
    def test_lo_stesso_cancello_della_registrazione(self):
        from apps.pagamenti.api.views import (
            ApiDistintaRegistra, ApiDistintaRipensa, ApiDistintaRipensaFuoriCapienza,
            ApiRigaChiudiScarto,
        )
        for vista in (ApiDistintaRipensa, ApiDistintaRipensaFuoriCapienza, ApiRigaChiudiScarto):
            with self.subTest(vista.__name__):
                self.assertEqual(vista.post_permission, ApiDistintaRegistra.post_permission)
        self.assertEqual(ApiDistintaRegistra.post_permission, "registra_distinta")


class IncassiDaRisolvereApiTests(JwtMockedApiTest):
    """Giro 2b, R-G2b-6 — l'elenco degli incassi da risolvere."""
    come_super_admin = True

    def setUp(self) -> None:
        super().setUp()
        cache.clear()
        self.client = Client()

    def test_la_rotta_esiste(self):
        self.assertEqual(
            reverse("pagamenti-incassi-da-risolvere"),
            "/api/v1/pagamenti/incassi-da-risolvere/",
        )

    # Scopo: la situazione arriva in maiuscolo (la normalizza la view, il
    #        vocabolario lo giudica il service), ricerca e ordinamento intatti.
    @_AUTH
    @patch("apps.pagamenti.api.views.pagamenti_service.list_incassi_da_risolvere")
    def test_i_parametri_arrivano_al_service(self, mocked, _auth):
        mocked.return_value = {"count": 0, "results": []}
        response = self.client.get(
            "/api/v1/pagamenti/incassi-da-risolvere/"
            "?situazione=non_nostro&search=CNT&order_by=importo&order_dir=asc"
        )
        self.assertEqual(response.status_code, 200)
        kwargs = mocked.call_args.kwargs
        self.assertEqual(kwargs["situazione"], "NON_NOSTRO")
        self.assertEqual(kwargs["search"], "CNT")
        self.assertEqual((kwargs["order_by"], kwargs["order_dir"]), ("importo", "asc"))

    # Scopo: ⭐ il codice della lista e' quello del catalogo (id 127): e' lui
    #        che accende il cancello del perimetro emittente e la partenza
    #        (ordinamento e misura) dal preset.
    def test_la_lista_dichiara_il_suo_codice(self):
        from apps.pagamenti.api.views import ApiIncassiDaRisolvere
        self.assertEqual(ApiIncassiDaRisolvere.lista_codice, "pagamenti.incassi_da_risolvere")
