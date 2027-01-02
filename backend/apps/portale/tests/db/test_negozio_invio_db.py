# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il processo delle mail del negozio sul DB vero, con la sua identita': la
#        stampa dell'ordine, la bozza col PDF allegato, la conferma sul registro.
# Note: ⭐ CASI COSTRUITI, in transazione annullata, col mondo dei pgTAP e un
#       utente tecnico nuovo. Le regole dei verbi le prova
#       `shop/test-negozio-invio-mail-v1`; qui c'e' cio' che un pgTAP non puo'
#       fare: la stampa, che nasce dal backend.
#       ⛔ I PDF vanno in una cartella temporanea, non nello storage vero. E
#       nessuna mail parte: si guarda la riga del registro.
# ------------------------------------------------------------

"""Indice test (opt-in `ZEROERP_TEST_DB_E2E=1`).

1. test_la_conferma_d_ordine — una riga nel registro, al cliente, col PDF; poi il lavoro
   e' vuoto
2. test_riparte_dalla_bozza_di_un_giro_caduto — nessuna seconda stampa, nessuna seconda
   bozza
3. test_la_stampa_gia_fatta_si_riusa — la bozza non nasce, il giro dopo usa la stessa stampa
4. test_un_cliente_senza_posta — nessuna stampa, il tentativo conta e dice perche'
5. test_l_avviso_della_risposta_e_del_rifiuto — i due testi, coi valori in italiano
6. test_la_stampa_dell_operatore_si_riusa — senza posta il PDF lo fa l'operatore, e la mail
   parte con quello
7. test_la_mail_e_dell_azienda — bozza e registro `AZIENDA`, col «rispondi a» dell'azienda;
   la legge l'operatore dell'azienda, che non l'ha scritta; chi spedisce risponde li'
8. test_l_azienda_senza_indirizzo — la bozza non nasce: un tentativo non riuscito, col
   codice, e il giro non cade
9. test_la_fattura_chiesta_dal_cliente — parte con la stampa che il cliente scaricherebbe,
   senza produrne una; poi il lavoro e' vuoto e la riga dice «inviata» o «in corso»
"""

from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path
from typing import Any
from unittest.mock import patch

from django.contrib.auth.models import User
from django.db import connection

from apps.core.db._helpers import row_to_dict, rows_to_list
from apps.core.db.email_repository import EmailRepository
from apps.core.services.storage.filesystem import build_filesystem_storage
from apps.core.tests.db_e2e import apri_transazione_annullata, richiedi_db_provvisto
from apps.documenti.services.document_generation_service import DocumentGenerationService
from apps.portale.services.negozio_invio_service import NegozioInvioService

_POSTA = "cliente.negozio@example.invalid"


class NegozioInvioDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto()

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        cartella = tempfile.TemporaryDirectory()
        self.addCleanup(cartella.cleanup)
        self.documenti = DocumentGenerationService(
            storage=build_filesystem_storage(root=Path(cartella.name), prefix="test"),
        )
        self.mondo = self._uno("SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('negozio mail be')")
        # Il soggetto dell'utente tecnico e il suo contatto nascono insieme: il
        # guard «almeno un contatto» si giudica alla fine.
        with connection.cursor() as cur:
            cur.execute("SET CONSTRAINTS ALL DEFERRED")
        self.tecnico = self._uno(
            "SELECT dbops.fn_pgtap_fixture_crea_utente_tecnico('invia_conferme_negozio', %s, NULL) AS id",
            self.mondo["emittente_codice"],
        )["id"]
        self._come_al_commit()

    # Scopo: giudica adesso i vincoli di fine transazione, come farebbe il commit
    #        che qui non arriva mai, e li rimanda di nuovo per cio' che segue.
    @staticmethod
    def _come_al_commit() -> None:
        with connection.cursor() as cur:
            cur.execute("SET CONSTRAINTS ALL IMMEDIATE")
            cur.execute("SET CONSTRAINTS ALL DEFERRED")

    # ── Chi e' in sessione ───────────────────────────────────────

    def _operatore(self) -> None:
        self._contesto("OPERATORE", self.mondo["operatore_auth_user_id"], None)

    def _cliente(self) -> None:
        self._contesto("CLIENTE", self.mondo["cliente_auth_user_id"], self.mondo["cliente_identita_id"])

    def _processo(self) -> None:
        self._contesto("OPERATORE", self.tecnico, None)

    def _contesto(self, ruolo: str, utente: int, identita: int | None) -> None:
        self._uno(
            "SELECT set_config('app.ruolo_applicativo', %s, true), set_config('app.current_user_id', %s, true), "
            "set_config('app.current_identita_id', %s, true)",
            ruolo, str(utente), "" if identita is None else str(identita),
        )

    @staticmethod
    def _uno(sql: str, *params: Any) -> dict[str, Any]:
        with connection.cursor() as cur:
            cur.execute(sql, list(params))
            riga = row_to_dict(cur)
        assert riga is not None
        return riga

    @staticmethod
    def _righe(sql: str, *params: Any) -> list[dict[str, Any]]:
        with connection.cursor() as cur:
            cur.execute(sql, list(params))
            return rows_to_list(cur)

    # ── I fatti da cui nasce il lavoro ───────────────────────────

    # Scopo: l'indirizzo dei contatti del cliente (None: ha il solo telefono).
    def _posta_del_cliente(self, email: str | None = _POSTA) -> None:
        self._operatore()
        toccati = self._righe(
            "UPDATE anagrafiche.contatti SET email = %s, telefono = COALESCE(telefono, '0212345678') "
            "WHERE soggetto_id = %s RETURNING id",
            email, self.mondo["cliente_soggetto_id"],
        )
        self.assertTrue(toccati)

    def _ordine_confermato(self) -> int:
        self._cliente()
        cliente, articolo = self.mondo["cliente_id"], self.mondo["articolo_s_id"]
        self._uno("SELECT shop.fn_carrello_metti(%s, %s, NULL, 2)", cliente, articolo)
        dove = self._uno("SELECT origine, indirizzo_id FROM shop.fn_indirizzi_consegna(%s) LIMIT 1", cliente)
        self._uno("SELECT shop.fn_carrello_consegna(%s, %s, %s)", cliente, dove["origine"], dove["indirizzo_id"])
        k = self._json("SELECT shop.fn_carrello(%s) AS v", cliente)
        return self._json(
            "SELECT shop.fn_carrello_conferma(%s, %s, %s, %s) AS v",
            cliente, k["carrello_id"], k["versione"], k["totale_con_iva"],
        )["ordine_id"]

    def _json(self, sql: str, *params: Any) -> dict[str, Any]:
        v = self._uno(sql, *params)["v"]
        return json.loads(v) if isinstance(v, str) else v

    # Scopo: un giro del processo; rende i contatori diversi da zero.
    def _giro(self) -> dict[str, int]:
        self._processo()
        conto = NegozioInvioService(
            utente_tecnico=User.objects.get(id=self.tecnico),
            emittente_soggetto_ruolo_id=self.mondo["emittente_soggetto_ruolo_id"],
            documenti=self.documenti,
        ).lavora()
        self._come_al_commit()
        return {k: v for k, v in conto.items() if v}

    def _registro(self) -> list[dict[str, Any]]:
        self._processo()
        return self._righe(
            "SELECT l.id, l.destinatario, l.oggetto, l.corpo_inviato_testo, l.stato, l.soggetto_ruolo_id, "
            "       l.ambito, l.rispondi_a, "
            "       (SELECT count(*) FROM config.email_allegato a WHERE a.email_log_id = l.id) AS allegati "
            "  FROM config.email_log l WHERE l.creato_da_user_id = %s ORDER BY l.id",
            self.tecnico,
        )

    def _stampe(self, ordine_id: int) -> int:
        return self._uno(
            "SELECT count(*) AS n FROM documenti.documenti_generati d "
            "JOIN config.sorgenti s ON s.id = d.sorgente_tipo_id AND s.codice_interno = 'ORDINE_VENDITA' "
            "WHERE d.sorgente_id = %s OR d.sorgente_uid = (SELECT o.uid FROM vendite.ordini o WHERE o.id = %s)",
            ordine_id, ordine_id,
        )["n"]

    # ── I test ───────────────────────────────────────────────────

    def test_la_conferma_d_ordine(self) -> None:
        self._posta_del_cliente()
        ordine = self._ordine_confermato()
        self.assertEqual(self._giro(), {"lette": 1, "partite": 1})
        (mail,) = self._registro()
        self.assertEqual((mail["destinatario"], mail["stato"], mail["allegati"]), (_POSTA, "PENDING", 1))
        self.assertEqual(mail["soggetto_ruolo_id"], self.mondo["cliente_soggetto_ruolo_id"])
        numero = self._uno("SELECT numero FROM vendite.ordini WHERE id = %s", ordine)["numero"]
        self.assertIn(numero, mail["oggetto"])
        self.assertNotIn("{{", mail["oggetto"] + mail["corpo_inviato_testo"])
        self.assertEqual(self._stampe(ordine), 1)
        self.assertEqual(self._giro(), {})

    # Il cliente senza posta: il processo si ferma prima della stampa, e il PDF lo
    # fa l'operatore (§3.6). Arrivato l'indirizzo, la mail parte con quella.
    def test_la_stampa_dell_operatore_si_riusa(self) -> None:
        self._posta_del_cliente(None)
        ordine = self._ordine_confermato()
        self.assertEqual(self._giro(), {"lette": 1, "da_riprovare": 1})
        self.assertEqual(self._stampe(ordine), 0)
        self._operatore()
        tipo = self._uno("SELECT id FROM config.sorgenti WHERE codice_interno = 'ORDINE_VENDITA'")["id"]
        emittente = self._uno("SELECT emittente_fiscale_id AS id FROM vendite.ordini WHERE id = %s", ordine)["id"]
        self.documenti.genera_documento(
            User.objects.get(id=self.mondo["operatore_auth_user_id"]), emittente_fiscale_id=emittente,
            sorgente_tipo_id=tipo, sorgente_id=ordine,
        )
        self.assertEqual(self._stampe(ordine), 1)
        self._posta_del_cliente()
        self.assertEqual(self._giro(), {"lette": 1, "partite": 1})
        self.assertEqual(self._stampe(ordine), 1)

    def test_riparte_dalla_bozza_di_un_giro_caduto(self) -> None:
        self._posta_del_cliente()
        ordine = self._ordine_confermato()
        with patch.object(EmailRepository, "bozza_conferma", autospec=True, side_effect=RuntimeError("caduto")):
            self.assertEqual(self._giro(), {"lette": 1, "da_riprovare": 1})
        self.assertEqual(self._registro(), [])
        self.assertEqual(self._giro(), {"lette": 1, "partite": 1})
        self.assertEqual(len(self._registro()), 1)
        self.assertEqual(self._stampe(ordine), 1)
        bozze = self._uno("SELECT count(*) AS n FROM config.email_outbox WHERE creato_da_user_id = %s", self.tecnico)
        self.assertEqual(bozze["n"], 1)

    def test_la_stampa_gia_fatta_si_riusa(self) -> None:
        self._posta_del_cliente()
        ordine = self._ordine_confermato()
        with patch.object(EmailRepository, "bozza_da_documento", autospec=True, side_effect=RuntimeError("caduto")):
            self.assertEqual(self._giro(), {"lette": 1, "da_riprovare": 1})
        self.assertEqual(self._giro(), {"lette": 1, "partite": 1})
        self.assertEqual(self._stampe(ordine), 1)

    def test_un_cliente_senza_posta(self) -> None:
        self._posta_del_cliente(None)
        ordine = self._ordine_confermato()
        self.assertEqual(self._giro(), {"lette": 1, "da_riprovare": 1})
        self.assertEqual(self._stampe(ordine), 0)
        self._operatore()
        carrello = self._uno(
            "SELECT conferma_stato, conferma_tentativi, conferma_ultimo_errore FROM shop.carrelli WHERE ordine_id = %s",
            ordine,
        )
        self.assertEqual((carrello["conferma_stato"], carrello["conferma_tentativi"]), ("DA_FARE", 1))
        self.assertIn("contatto predefinito", carrello["conferma_ultimo_errore"])
        # L'indirizzo aggiunto dopo basta: nessuna bozza vecchia lo nasconde.
        self._posta_del_cliente()
        self.assertEqual(self._giro(), {"lette": 1, "partite": 1})

    def test_l_avviso_della_risposta_e_del_rifiuto(self) -> None:
        self._posta_del_cliente()
        self._uno(
            "SELECT dbops.fn_pgtap_concedi_azione(%s, 'rispondi_prezzo_negozio')", self.mondo["operatore_auth_user_id"],
        )
        # Senza il listino della categoria gli articoli si vedono e non hanno un prezzo.
        self._uno(
            "DELETE FROM anagrafiche.categorie_clienti_listini WHERE listino_id = %s RETURNING id",
            self.mondo["listino_id"],
        )
        self._cliente()
        righe = []
        for articolo, quantita in (("articolo_s_id", 3), ("articolo_t_id", 1)):
            k = self._json(
                "SELECT shop.fn_carrello_metti(%s, %s, NULL, %s) AS v",
                self.mondo["cliente_id"], self.mondo[articolo], quantita,
            )
            riga = next(r for r in k["righe"] if r["articolo_id"] == str(self.mondo[articolo]))
            self._uno("SELECT shop.fn_carrello_chiedi_prezzo(%s, %s)", self.mondo["cliente_id"], riga["riga_id"])
            righe.append(riga["riga_id"])
        self._operatore()
        self._uno("SELECT shop.fn_richiesta_prezzo_rispondi(%s, 1250.5, script.fn_data_operativa() + 7)", righe[0])
        self._uno("SELECT shop.fn_richiesta_prezzo_rifiuta(%s, 'Fuori produzione')", righe[1])

        self.assertEqual(self._giro(), {"lette": 2, "partite": 2})
        testi = [m["corpo_inviato_testo"] for m in self._registro()]
        risposta = next(t for t in testi if "1.250,50 €" in t)
        self.assertIn("per 3 ", risposta)
        self.assertTrue(any("Fuori produzione" in t for t in testi))
        self.assertNotIn("{{", "".join(testi))

    # R-17: la mail del negozio e' dell'azienda, non dell'utente tecnico.
    def test_la_mail_e_dell_azienda(self) -> None:
        self._posta_del_cliente()
        self._ordine_confermato()
        azienda = self._uno(
            "SELECT anagrafiche.fn_email_azienda(%s) AS email", self.mondo["emittente_soggetto_ruolo_id"],
        )["email"]
        self.assertTrue(azienda)
        self.assertEqual(self._giro(), {"lette": 1, "partite": 1})
        (mail,) = self._registro()
        self.assertEqual((mail["ambito"], mail["rispondi_a"]), ("AZIENDA", azienda))
        bozza = self._uno(
            "SELECT ambito, rispondi_a FROM config.email_outbox WHERE creato_da_user_id = %s", self.tecnico,
        )
        self.assertEqual((bozza["ambito"], bozza["rispondi_a"]), ("AZIENDA", azienda))
        # La legge chi lavora dentro l'azienda, senza averla scritta: la riga che
        # il repository consegna a chi spedisce porta il «rispondi a».
        self._operatore()
        letta = EmailRepository().get_log(mail["id"])
        assert letta is not None
        self.assertEqual((letta["ambito"], letta["rispondi_a"]), ("AZIENDA", azienda))

    # Un negozio aperto prima che la regola esistesse: l'azienda non ha un'email.
    # ⚠️ Togliere l'email a negozio aperto lo rifiuta un vincolo di fine
    #    transazione: qui resta rimandato, e si guarda il processo prima.
    def test_l_azienda_senza_indirizzo(self) -> None:
        self._posta_del_cliente()
        ordine = self._ordine_confermato()
        self._operatore()
        self._righe(
            "UPDATE anagrafiche.contatti SET email = NULL, telefono = COALESCE(telefono, '0212345678') "
            "WHERE soggetto_id = (SELECT sr.soggetto_id FROM anagrafiche.soggetti_ruoli sr WHERE sr.id = %s) "
            "RETURNING id",
            self.mondo["emittente_soggetto_ruolo_id"],
        )
        self.assertIsNone(self._uno(
            "SELECT anagrafiche.fn_email_azienda(%s) AS email", self.mondo["emittente_soggetto_ruolo_id"],
        )["email"])
        self._processo()
        conto = NegozioInvioService(
            utente_tecnico=User.objects.get(id=self.tecnico),
            emittente_soggetto_ruolo_id=self.mondo["emittente_soggetto_ruolo_id"],
            documenti=self.documenti,
        ).lavora()
        self.assertEqual({k: v for k, v in conto.items() if v}, {"lette": 1, "da_riprovare": 1})
        self.assertEqual(self._registro(), [])
        self._operatore()
        carrello = self._uno(
            "SELECT conferma_stato, conferma_tentativi, conferma_ultimo_errore FROM shop.carrelli WHERE ordine_id = %s",
            ordine,
        )
        self.assertEqual((carrello["conferma_stato"], carrello["conferma_tentativi"]), ("DA_FARE", 1))
        self.assertIn("E_EMAIL_AZIENDA_SENZA_INDIRIZZO", carrello["conferma_ultimo_errore"])

    # La fattura chiesta dall'area clienti (brief-area-clienti-fatture-e-saldi
    # §8 punto 15): il terzo lavoro dello stesso processo.
    def test_la_fattura_chiesta_dal_cliente(self) -> None:
        self._posta_del_cliente()
        self._operatore()
        fattura = self._uno(
            "SELECT f.fattura_id AS id FROM dbops.fn_pgtap_crea_fattura('mail be', 'EMESSA', %s) f",
            self.mondo["billing_account_id"],
        )["id"]
        numero = self._uno("SELECT dbops.fn_pgtap_fattura_inviata(%s) AS numero", fattura)["numero"]
        stampa = self._uno(
            "SELECT documento_generato_id AS id "
            "FROM dbops.fn_pgtap_crea_stampa('FATTURA', %s, NULL, %s, 'FATTURA_VENDITA')",
            fattura, self.mondo["emittente_fiscale_id"],
        )["id"]
        self._cliente()
        richiesta = self._json("SELECT shop.fn_fattura_chiedi_mail(%s) AS v", fattura)
        self.assertEqual(richiesta["mail_stato"], "IN_CORSO")

        self._processo()
        (lavoro,) = self._righe("SELECT * FROM shop.fn_invio_lavoro(10)")
        self.assertEqual(
            (lavoro["tipo"], lavoro["fattura_id"], lavoro["documento_generato_id"], lavoro["destinatario"]),
            ("FATTURA", fattura, stampa, _POSTA),
        )
        with patch.object(DocumentGenerationService, "genera_documento", autospec=True) as genera:
            self.assertEqual(self._giro(), {"lette": 1, "partite": 1})
        genera.assert_not_called()

        (mail,) = self._registro()
        self.assertEqual((mail["destinatario"], mail["stato"], mail["allegati"]), (_POSTA, "PENDING", 1))
        self.assertEqual((mail["soggetto_ruolo_id"], mail["ambito"]), (self.mondo["cliente_soggetto_ruolo_id"], "AZIENDA"))
        self.assertIn(str(numero), mail["oggetto"] + mail["corpo_inviato_testo"])
        self.assertNotIn("{{", mail["oggetto"] + mail["corpo_inviato_testo"])
        self.assertEqual(self._giro(), {})
        # La richiesta e' partita: per il cliente non e' piu' da chiedere, finche'
        # la posta non ne scrive l'esito.
        self._cliente()
        dopo = self._json("SELECT shop.fn_fattura(%s) AS v", fattura)
        self.assertEqual((dopo["mail_stato"], dopo["mail_richiedibile"]), ("IN_CORSO", False))
