# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le rotte delle fatture dell'area clienti sul DB vero, dalla sessione
#        di una veste CLIENTE: la giuntura fra le funzioni `shop.fn_*` e
#        l'envelope.
# Note: ⭐ CASI COSTRUITI, in transazione annullata: il mondo dei pgTAP, le
#       fatture da `dbops.fn_pgtap_crea_fattura`, inviate con
#       `dbops.fn_pgtap_fattura_inviata`. Le regole (residui, scaduto, stato
#       del pagamento, i rifiuti della mail) le provano i pgTAP
#       `shop/test-area-clienti-fatture-v1` e `-fattura-mail-v1`: qui si prova
#       cio' che loro non vedono, cioe' firme, tipi, status e forma della
#       risposta.
# ------------------------------------------------------------

"""Indice test (opt-in `ZEROERP_TEST_DB_E2E=1`).

1. test_le_letture_del_cliente — totali, elenco (ogni filtro del vocabolario, periodo,
   pagina oltre l'ultima), dettaglio con le sue liste
2. test_cio_che_non_e_suo_non_esiste — la fattura non inviata, quella di un altro cliente e
   quella che non esiste: assenti dall'elenco, 404 su dettaglio, PDF e mail, mai 403; un
   filtro fuori vocabolario 400
3. test_il_pdf_e_la_mail — senza stampa il PDF e la mail sono rifiutati col loro motivo; con
   la stampa il file esce, la richiesta parte e la seconda e' rifiutata
"""

from __future__ import annotations

from datetime import date, timedelta
from typing import Any

from apps.portale.services.fatture_service import FILTRI_FATTURE
from apps.portale.tests.db._base import MondoNegozioDbTest

_BASE = "/api/v1/portale/fatture"
_CHIAVI_ELENCO = {
    "fattura_id", "numero", "data", "natura", "totale", "residuo", "scaduto", "scadenza",
    "stato_pagamento", "modalita_pagamento", "valuta_codice", "pdf_disponibile", "pdf_motivo_key",
    "mail_richiedibile", "mail_motivo_key", "mail_stato", "mail_data",
}
_CHIAVI_DETTAGLIO = {"rate", "pagamenti", "altri_regolamenti", "riepilogo_iva", "imponibile", "imposta"}


class FattureDbTests(MondoNegozioDbTest):
    servizi_con_storage = ("apps.portale.services.fatture_service",)
    etichetta_mondo = "fatture be"

    # Scopo: una fattura emessa di un mondo, scritta dal suo operatore;
    #        `inviata` la rende fra quelle che il cliente legge.
    def _fattura(self, etichetta: str, *, inviata: bool, mondo: dict[str, Any] | None = None) -> int:
        mondo = mondo or self.mondo
        fattura_id = self._da_operatore(
            "SELECT f.fattura_id FROM dbops.fn_pgtap_crea_fattura("
            "%s, 'EMESSA', %s, p_totale_a_pagare => 120) f",
            [etichetta, mondo["billing_account_id"]], mondo=mondo,
        )[0]
        if inviata:
            self._da_operatore("SELECT dbops.fn_pgtap_fattura_inviata(%s)", [fattura_id], mondo=mondo)
        return fattura_id

    def test_le_letture_del_cliente(self) -> None:
        fattura_id = self._fattura("be inviata", inviata=True)

        totali = self._ok("get", f"{_BASE}/totali/")
        self.assertEqual(set(totali), {"alla_data", "valute"})
        date.fromisoformat(totali["alla_data"])
        self.assertEqual(
            set(totali["valute"][0]),
            {"valuta_codice", "valuta_simbolo", "da_pagare", "scaduto", "a_credito"},
        )
        self.assertEqual(float(totali["valute"][0]["da_pagare"]), 120.0)

        elenco = self._ok("get", f"{_BASE}/")
        self.assertEqual((elenco["count"], [r["fattura_id"] for r in elenco["results"]]), (1, [fattura_id]))
        riga = elenco["results"][0]
        self.assertLessEqual(_CHIAVI_ELENCO, set(riga))
        self.assertEqual((float(riga["residuo"]), riga["mail_stato"]), (120.0, "NESSUNA"))

        # Ogni valore del vocabolario dichiarato arriva alla funzione vera.
        for filtro in FILTRI_FATTURE:
            with self.subTest(filtro=filtro):
                pagina = self._ok("get", f"{_BASE}/?filtro={filtro.lower()}")
                self.assertEqual(set(pagina), {"count", "results"})
        self.assertEqual(self._ok("get", f"{_BASE}/?filtro=DA_PAGARE")["count"], 1)

        # Il periodo, estremi compresi; oltre l'ultima pagina il conto resta.
        giorno = date.fromisoformat(riga["data"])
        self.assertEqual(self._ok("get", f"{_BASE}/?data_da={giorno}&data_a={giorno}")["count"], 1)
        self.assertEqual(self._ok("get", f"{_BASE}/?data_da={giorno + timedelta(days=1)}")["count"], 0)
        oltre = self._ok("get", f"{_BASE}/?limit=10&offset=50")
        self.assertEqual((oltre["count"], oltre["results"]), (1, []))

        dettaglio = self._ok("get", f"{_BASE}/{fattura_id}/")
        self.assertLessEqual(_CHIAVI_ELENCO | _CHIAVI_DETTAGLIO, set(dettaglio))
        self.assertEqual(dettaglio["fattura_id"], fattura_id)
        for lista in ("rate", "pagamenti", "altri_regolamenti", "riepilogo_iva"):
            self.assertIsInstance(dettaglio[lista], list, lista)

    def test_cio_che_non_e_suo_non_esiste(self) -> None:
        altro = self._crea_mondo("fatture be altro")
        non_sue = {
            "non inviata": self._fattura("be non inviata", inviata=False),
            "di un altro": self._fattura("be altro", inviata=True, mondo=altro),
            "inesistente": 999_999_999,
        }
        # L'altro cliente la sua la legge: il caso e' costruito davvero.
        sua = self._sessione_cliente(altro).get(f"{_BASE}/")
        self.assertEqual(sua.json()["data"]["count"], 1, sua.content)

        self.assertEqual(self._ok("get", f"{_BASE}/"), {"count": 0, "results": []})
        self.assertEqual(self._ok("get", f"{_BASE}/totali/")["valute"], [])
        for caso, fattura_id in non_sue.items():
            with self.subTest(caso=caso):
                self._rifiuto(404, "E_FATTURA_NON_TROVATA", "get", f"{_BASE}/{fattura_id}/")
                self._rifiuto(404, "E_FATTURA_NON_TROVATA", "get", f"{_BASE}/{fattura_id}/pdf/")
                self._rifiuto(404, "E_FATTURA_NON_TROVATA", "post", f"{_BASE}/{fattura_id}/chiedi-mail/", {})
        self._rifiuto(400, "E_VALIDATION_INPUT", "get", f"{_BASE}/?filtro=PAGATE")

    def test_il_pdf_e_la_mail(self) -> None:
        fattura_id = self._fattura("be mail", inviata=True)
        url = f"{_BASE}/{fattura_id}"
        prima = self._ok("get", f"{url}/")
        self.assertEqual(
            (prima["pdf_disponibile"], prima["pdf_motivo_key"], prima["mail_richiedibile"], prima["mail_motivo_key"]),
            (False, "shop.documenti.pdf_reason.non_disponibile", False, "portale.fatture.mail_reason.senza_pdf"),
        )
        self._rifiuto(409, "E_SHOP_PDF_NON_DISPONIBILE", "get", f"{url}/pdf/")
        self._rifiuto(409, "E_PORTALE_MAIL_SENZA_PDF", "post", f"{url}/chiedi-mail/", {})

        file_id = self._da_operatore(
            "SELECT file_id FROM dbops.fn_pgtap_crea_stampa('FATTURA', %s, NULL, %s, 'FATTURA_VENDITA')",
            [fattura_id, self.mondo["emittente_fiscale_id"]],
        )[0]
        chiave, nome = self._da_operatore(
            "SELECT storage_key, file_name FROM documenti.documenti_generati_file WHERE id = %s", [file_id],
        )
        contenuto = b"%PDF-1.4 fattura di prova"
        self.storage.write(chiave, contenuto, content_type="application/pdf")

        pdf = self._chiama("get", f"{url}/pdf/")
        self.assertEqual((pdf.status_code, pdf.content), (200, contenuto))
        self.assertIn(nome, pdf["Content-Disposition"])
        self.assertEqual(pdf["Cache-Control"], "private, no-store")

        dopo = self._ok("get", f"{url}/")
        self.assertEqual((dopo["pdf_disponibile"], dopo["mail_richiedibile"]), (True, True))
        richiesta = self._ok("post", f"{url}/chiedi-mail/", {})
        self.assertEqual(
            set(richiesta), {"fattura_id", "mail_richiedibile", "mail_motivo_key", "mail_stato", "mail_data"},
        )
        self.assertEqual(
            (richiesta["fattura_id"], richiesta["mail_richiedibile"], richiesta["mail_motivo_key"], richiesta["mail_stato"]),
            (fattura_id, False, "portale.fatture.mail_reason.gia_richiesta", "IN_CORSO"),
        )
        self._rifiuto(409, "E_PORTALE_MAIL_GIA_RICHIESTA", "post", f"{url}/chiedi-mail/", {})
