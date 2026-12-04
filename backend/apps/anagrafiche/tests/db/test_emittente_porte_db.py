# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le porte di un'azienda dal service VERO sul DB vero
#        (brief-db-accessi-area-clienti §5.10.5, punto 3): la porta nuova coi
#        verbi del super admin, l'indirizzo nella forma canonica del DB, i due
#        rifiuti col loro codice, la correzione e lo spegnimento, la porta di
#        un'altra azienda che qui non esiste.
# Note: ⭐ PERCHE' SUL DB. La forma dell'indirizzo e i rifiuti sono dei verbi
#       (`anagrafiche.fn_crea_porta_emittente`, `fn_modifica_porta_emittente`):
#       un mock proverebbe solo che il service li chiama. Qui si prova che il
#       codice del DB arriva nell'errore, e che il controllo «porta di questa
#       azienda» precede il verbo (che su un id sconosciuto risponde come a una
#       chiamata sbagliata). Il mondo si COSTRUISCE: due aziende da
#       `dbops.fn_pgtap_crea_emittente_operatore`, SUPER_ADMIN col contesto
#       aperto. Transazione annullata. Opt-in `ZEROERP_TEST_DB_E2E=1`.
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) EmittentePorteDbTests.test_nuova_porta_in_forma_canonica — chiave senza schema, `www.` e barra
   finale; l'url com'e' scritto; la prima porta e' la principale
2) EmittentePorteDbTests.test_indirizzo_occupato — anche da una porta spenta, campo `indirizzo`
3) EmittentePorteDbTests.test_indirizzo_non_valido
4) EmittentePorteDbTests.test_spegne_e_corregge — la chiave assente resta com'era
5) EmittentePorteDbTests.test_porta_di_un_altra_azienda_404 — prima del verbo
6) EmittentePorteDbTests.test_spegnere_lascia_l_url_com_era — `www.` e porta TCP restano
7) EmittentePorteDbTests.test_principale_passa_e_si_perde_spegnendo
8) EmittentePorteDbTests.test_principale_spenta_rifiutata — `E_ANAG_VALIDAZIONE` sul campo
9) EmittentePorteDbTests.test_lista_cerca_e_ordina — ricerca, ordine, totale, ordine ignoto rifiutato
10) EmittentePorteDbTests.test_url_oltre_la_misura_della_chiave — url di 272 caratteri, chiave di 255:
   la misura e' quella dell'url (300), creazione e correzione
"""
from __future__ import annotations

import unittest

from django.db import connection

from apps.anagrafiche.services.emittenti_fiscali_service import (
    EmittentiFiscaliPorteService,
)
from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import (
    apri_super_admin_costruito,
    apri_transazione_annullata,
    richiedi_db_provvisto,
)


class EmittentePorteDbTests(unittest.TestCase):

    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto("anagrafiche.fn_crea_porta_emittente(bigint, text)")

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        with connection.cursor() as cur:
            cur.execute(
                "SELECT emittente_fiscale_id FROM dbops.fn_pgtap_crea_emittente_operatore('PRT')"
            )
            self.emittente_id = int(cur.fetchone()[0])
            cur.execute(
                "SELECT emittente_fiscale_id FROM dbops.fn_pgtap_crea_emittente_operatore('PRX')"
            )
            self.altra_id = int(cur.fetchone()[0])
            apri_super_admin_costruito(cur, etichetta="porte admin")
        self.svc = EmittentiFiscaliPorteService()

    def _porte(self, emittente_id: int | None = None) -> dict[int, dict]:
        righe, _totale = self.svc.list_porte(emittente_id or self.emittente_id)
        return {p["id"]: p for p in righe}

    def test_nuova_porta_in_forma_canonica(self) -> None:
        porta_id = self.svc.crea_porta(
            self.emittente_id, {"indirizzo": "https://www.prt-porte.example/clienti/"},
        )["id"]
        porta = self._porte()[porta_id]
        self.assertEqual(porta["indirizzo"], "prt-porte.example/clienti")
        # L'url pubblico resta com'e' scritto, meno la barra finale: e' quello
        # che va nei link (§5.14).
        self.assertEqual(porta["url"], "https://www.prt-porte.example/clienti")
        self.assertTrue(porta["attivo"])
        # La prima porta dell'azienda e' la principale (regola del verbo).
        self.assertTrue(porta["principale"])

    def test_indirizzo_occupato(self) -> None:
        porta_id = self.svc.crea_porta(self.emittente_id, {"indirizzo": "prt-occupato.example"})["id"]
        self.svc.modifica_porta(self.emittente_id, porta_id, {"attivo": False})
        with self.assertRaises(ServiceError) as ctx:
            self.svc.crea_porta(self.altra_id, {"indirizzo": "https://prt-occupato.example/"})
        self.assertEqual(ctx.exception.code, "E_PORTA_INDIRIZZO_OCCUPATO")

    def test_indirizzo_non_valido(self) -> None:
        with self.assertRaises(ServiceError) as ctx:
            self.svc.crea_porta(self.emittente_id, {"indirizzo": "non è un indirizzo"})
        self.assertEqual(ctx.exception.code, "E_PORTA_INDIRIZZO_NON_VALIDO")

    def test_spegne_e_corregge(self) -> None:
        porta_id = self.svc.crea_porta(self.emittente_id, {"indirizzo": "prt-uno.example"})["id"]
        self.svc.modifica_porta(self.emittente_id, porta_id, {"attivo": False})
        porta = self._porte()[porta_id]
        self.assertFalse(porta["attivo"])
        self.assertEqual(porta["indirizzo"], "prt-uno.example")
        self.svc.modifica_porta(self.emittente_id, porta_id, {"indirizzo": "prt-due.example"})
        porta = self._porte()[porta_id]
        self.assertEqual(porta["indirizzo"], "prt-due.example")
        self.assertFalse(porta["attivo"])

    def test_porta_di_un_altra_azienda_404(self) -> None:
        porta_id = self.svc.crea_porta(self.altra_id, {"indirizzo": "prt-altra.example"})["id"]
        with self.assertRaises(ServiceError) as ctx:
            self.svc.modifica_porta(self.emittente_id, porta_id, {"attivo": False})
        self.assertEqual(ctx.exception.code, "E_ANAG_NOT_FOUND")
        self.assertTrue(self._porte(self.altra_id)[porta_id]["attivo"])
        self.assertNotIn(porta_id, self._porte())

    # ⛔ Spegnere senza riscrivere l'indirizzo non tocca l'url: il service
    #    rimanda al verbo l'URL, non la chiave (che perderebbe `www.` e la
    #    porta TCP).
    def test_spegnere_lascia_l_url_com_era(self) -> None:
        porta_id = self.svc.crea_porta(
            self.emittente_id, {"indirizzo": "https://www.prt-tcp.example:8443/clienti"},
        )["id"]
        self.svc.modifica_porta(self.emittente_id, porta_id, {"attivo": False})
        porta = self._porte()[porta_id]
        self.assertEqual(porta["url"], "https://www.prt-tcp.example:8443/clienti")
        self.assertFalse(porta["attivo"])

    # Il titolo di principale passa da una porta all'altra nello stesso verbo;
    # spegnere la principale glielo toglie, e riaccenderla non glielo rida'.
    def test_principale_passa_e_si_perde_spegnendo(self) -> None:
        prima = self.svc.crea_porta(self.emittente_id, {"indirizzo": "prt-prima.example"})["id"]
        seconda = self.svc.crea_porta(self.emittente_id, {"indirizzo": "prt-seconda.example"})["id"]
        porte = self._porte()
        self.assertTrue(porte[prima]["principale"])
        self.assertFalse(porte[seconda]["principale"])

        self.svc.modifica_porta(self.emittente_id, seconda, {"principale": True})
        porte = self._porte()
        self.assertFalse(porte[prima]["principale"])
        self.assertTrue(porte[seconda]["principale"])

        self.svc.modifica_porta(self.emittente_id, seconda, {"attivo": False})
        self.svc.modifica_porta(self.emittente_id, seconda, {"attivo": True})
        self.assertFalse(any(p["principale"] for p in self._porte().values()))

    # Una porta spenta non diventa principale: un dato da correggere sul suo
    # campo, prima del verbo.
    def test_principale_spenta_rifiutata(self) -> None:
        porta_id = self.svc.crea_porta(self.emittente_id, {"indirizzo": "prt-spenta.example"})["id"]
        self.svc.modifica_porta(self.emittente_id, porta_id, {"attivo": False})
        with self.assertRaises(ServiceError) as ctx:
            self.svc.modifica_porta(self.emittente_id, porta_id, {"principale": True})
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        self.assertEqual(ctx.exception.context.get("field"), "principale")

    # La lista: ricerca sull'url, ordine dichiarato, totale.
    def test_lista_cerca_e_ordina(self) -> None:
        self.svc.crea_porta(self.emittente_id, {"indirizzo": "prt-bbb.example"})
        self.svc.crea_porta(self.emittente_id, {"indirizzo": "prt-aaa.example"})
        righe, totale = self.svc.list_porte(self.emittente_id, order_by="url", order_dir="asc")
        self.assertEqual(totale, 2)
        self.assertEqual([r["indirizzo"] for r in righe], ["prt-aaa.example", "prt-bbb.example"])
        righe, totale = self.svc.list_porte(self.emittente_id, search="bbb")
        self.assertEqual((totale, [r["indirizzo"] for r in righe]), (1, ["prt-bbb.example"]))
        # Fuori whitelist: il `ValueError` che `ApiExceptionMiddleware` rende 400.
        with self.assertRaisesRegex(ValueError, "order_by_invalid"):
            self.svc.list_porte(self.emittente_id, order_by="data_insert; drop")

    # Il super admin scrive l'URL (`varchar(300)`), non la chiave (255): un url
    # piu' lungo della chiave, con schema, `www.` e porta TCP, e' valido.
    # ⚠️ Fino al 2026-12-04 (verifica) il service lo rifiutava a 255, prima
    #    del DB, con la misura della chiave.
    def test_url_oltre_la_misura_della_chiave(self) -> None:
        percorso = "/" + "/".join(["p" * 39] * 5) + "/" + "q" * 37
        url = f"https://www.prt-lungo.example:8443{percorso}"
        self.assertGreater(len(url), 255)
        porta_id = self.svc.crea_porta(self.emittente_id, {"indirizzo": url})["id"]
        porta = self._porte()[porta_id]
        self.assertEqual(porta["url"], url)
        self.assertLessEqual(len(porta["indirizzo"]), 255)
        corretto = url.replace("q" * 37, "r" * 37)
        self.svc.modifica_porta(self.emittente_id, porta_id, {"indirizzo": corretto})
        self.assertEqual(self._porte()[porta_id]["url"], corretto)
