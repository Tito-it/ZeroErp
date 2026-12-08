# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: L'iscrizione da se' del cliente, dal service vero al DATABASE VERO
#        (brief-db-accessi-area-clienti §5.15.16 A1-A5): la domanda arriva al
#        verbo col token in hash e parte l'email col link della porta; il link
#        dice se serve la password; la conferma crea la credenziale e il
#        soggetto da verificare.
# Note: ⛔ I verbi vogliono la sessione VUOTA: il mondo si costruisce col
#       contesto aperto (le fixture lo aprono) e poi lo si svuota, come il
#       pgTAP `test-iscrizione-percorsi-v1`, di cui si riusa il mondo: l'azienda,
#       la sua utility aperta, la sua porta, il privato italiano del seed.
#       L'email si finge: si legge il link che sarebbe partito.
#       Transazione ANNULLATA, ogni rifiuto in un SAVEPOINT.
#       Opt-in `ZEROERP_TEST_DB_E2E=1` (acceso in CI).
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) IscrizioneDaSeDbTests.test_domanda_link_e_conferma — la domanda risponde la frase di
   sempre e spedisce il link `<url della porta>/iscrizione/<token>`; il link chiede la
   password (l'email non ha una credenziale); la conferma e' `CONFERMATA` e il soggetto
   nasce da verificare
2) IscrizioneDaSeDbTests.test_password_rifiutata_non_brucia_il_link — una password che le
   regole di Django rifiutano e' un 400 col campo, e il link resta buono
3) IscrizioneDaSeDbTests.test_chiave_estranea_rifiutata — una chiave fuori dal verbo e' un 400
   che la nomina, prima del DB
4) IscrizioneDaSeDbTests.test_token_che_non_vale — il link inventato e' `E_TOKEN`
5) IscrizioneDaSeDbTests.test_modulo_della_porta — il modulo, a sessione vuota, rende l'utility aperta
   dell'azienda, le nature del cliente (il privato italiano c'e') coi tipi di indirizzo e le forme
   giuridiche per natura, gli stati e le province
6) IscrizioneDaSeDbTests.test_ricerche_geografiche — comuni, codici postali del comune, stradario e
   stradario generale rispondono a sessione vuota dalla porta
7) IscrizioneDaSeDbTests.test_fuori_dalla_porta — modulo e ricerche da un indirizzo che non e' una
   porta: `E_PORTA_NON_TROVATA`
"""
from __future__ import annotations

import json
import unittest
from typing import Any

from django.db import connection, transaction

from apps.anagrafiche.services.iscrizione_service import (
    MESSAGGIO_DOMANDA,
    PERCORSO_LINK,
    IscrizioneService,
)
from apps.core.services.error_translator import ErrorTranslator
from apps.core.tests.db_e2e import apri_transazione_annullata, richiedi_db_provvisto

_PASSWORD = "Iscritto-2026!"


class _EmailFinta:
    def __init__(self) -> None:
        self.spedite: list[dict[str, Any]] = []

    def send_email(self, **kwargs: Any) -> tuple[int, bool]:
        self.spedite.append(kwargs)
        return 0, True


class IscrizioneDaSeDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto("anagrafiche.fn_registra_iscrizione(text,character varying,bigint,character varying,"
                              "inet,integer,character,text,text,text,text,character varying,date,integer,text,"
                              "text,bigint,integer,character varying,numeric,anagrafiche.socio_unico_enum,"
                              "anagrafiche.liquidazione_enum,character varying,character varying,"
                              "character varying,date,jsonb)")

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        with connection.cursor() as cur:
            # L'azienda, la sua utility aperta (senza PDP), la sua porta.
            cur.execute("SELECT soggetto_ruolo_id FROM dbops.fn_pgtap_crea_emittente_operatore('BEISCR')")
            azienda = cur.fetchone()[0]
            cur.execute(
                "INSERT INTO anagrafiche.emittenti_fiscali_utilities"
                "       (emittente_soggetto_ruolo_id, utility_id, aperta_iscrizione)"
                " SELECT %s, u.id, true FROM config.utilities u WHERE NOT u.richiede_pdp ORDER BY u.id LIMIT 1"
                " ON CONFLICT (emittente_soggetto_ruolo_id, utility_id) DO UPDATE SET aperta_iscrizione = true",
                [azienda],
            )
            cur.execute("SELECT dbops.fn_pgtap_crea_porta(%s)", [azienda])
            porta_id = cur.fetchone()[0]
            cur.execute(
                "SELECT indirizzo::text, url::text FROM anagrafiche.emittenti_fiscali_porte WHERE id = %s",
                [porta_id],
            )
            self.indirizzo, self.url = cur.fetchone()
            # Il privato italiano del seed e il suo primo indirizzo obbligatorio.
            cur.execute(
                "SELECT d.id FROM config.tipi_soggetto_dettaglio d"
                " WHERE d.codice_interno = 'PR' AND d.stato_id = script.fn_stato_id_da_iso2('IT')"
            )
            self.natura = cur.fetchone()[0]
            cur.execute(
                """
                SELECT jsonb_strip_nulls(jsonb_build_object(
                           'tipo_indirizzo_id', (SELECT m.tipo_indirizzo_id
                                                   FROM config.tipi_soggetto_dettaglio_tipi_indirizzo m
                                                  WHERE m.tipo_soggetto_dettaglio_id = d.id
                                                    AND anagrafiche.fn_tipo_indirizzo_obbligatorio_per_natura(
                                                            d.id, m.tipo_indirizzo_id, script.fn_data_operativa())
                                                  ORDER BY m.tipo_indirizzo_id LIMIT 1),
                           'indirizzo_libero',  'Via Iscrizione 9',
                           'stato_id',          d.stato_id,
                           'comune_id',         f.comune_id,
                           'codice_postale_id', f.codice_postale_id,
                           'locality',          f.locality,
                           'postal_code',       f.postal_code))
                  FROM config.tipi_soggetto_dettaglio d
                 CROSS JOIN LATERAL dbops.fn_pgtap_indirizzo_libero_forma(d.stato_id::integer) f
                 WHERE d.id = %s
                """,
                [self.natura],
            )
            grezzo = cur.fetchone()[0]
            self.indirizzo_soggetto = json.loads(grezzo) if isinstance(grezzo, str) else grezzo
            cur.execute(
                "SELECT c.id, c.descrizione FROM config.comuni c"
                " WHERE EXISTS (SELECT 1 FROM config.codici_postali cp WHERE cp.comune_id = c.id)"
                " ORDER BY c.id LIMIT 1"
            )
            self.comune_id, self.comune = cur.fetchone()
            cur.execute("SELECT dbops.fn_pgtap_cf_libero('Iscritti', 'Primo', 'M', DATE '1979-03-11')")
            self.cf = cur.fetchone()[0]
            # ⛔ I verbi dell'iscrizione sono anonimi: la sessione si svuota.
            cur.execute("SELECT set_config('app.current_user_id', '', true)")
        self.email = _EmailFinta()
        self.svc = IscrizioneService(email_service=self.email)  # type: ignore[arg-type]

    def _domanda(self, **in_piu: Any) -> dict[str, Any]:
        payload: dict[str, Any] = {
            "email": "iscritto.primo@example.invalid",
            "tipo_soggetto_dettaglio_id": self.natura,
            "stato_iso2": "IT",
            "codice_fiscale": self.cf,
            "cognome": "Iscritti", "nome": "Primo", "sesso": "M", "data_nascita": "1979-03-11",
            "indirizzi": [self.indirizzo_soggetto],
            **in_piu,
        }
        return self.svc.registra(payload, indirizzo=self.indirizzo, provenienza="198.51.100.31")

    # Scopo: il confine fra due richieste: domanda e conferma sono due
    #        chiamate, con un COMMIT in mezzo, e qui stanno nella stessa
    #        transazione annullata.
    # ⚠️ R-A-4 (2026-12-08): `fn_registra_iscrizione` lascia i vincoli
    #    IMMEDIATE a chi la chiama (il `SET CONSTRAINTS ALL IMMEDIATE` della
    #    prova della nascita sopravvive al blocco annullato), e la nascita della
    #    conferma si fermava sull'indirizzo obbligatorio che scrive un attimo
    #    dopo. Si rimette il modo di una transazione nuova; il giorno che il
    #    verbo lo rimette da se', questa riga non cambia niente.
    @staticmethod
    def _richiesta_nuova() -> None:
        with connection.cursor() as cur:
            cur.execute("SET CONSTRAINTS ALL DEFERRED")

    def _token_spedito(self) -> str:
        link = self.email.spedite[-1]["variabili"]["link"]
        prefisso = f"{self.url}{PERCORSO_LINK}/"
        self.assertTrue(link.startswith(prefisso), link)
        return link[len(prefisso):]

    def test_domanda_link_e_conferma(self) -> None:
        self.assertEqual({"message": MESSAGGIO_DOMANDA}, self._domanda())
        self.assertEqual("iscritto.primo@example.invalid", self.email.spedite[-1]["destinatario"])
        token = self._token_spedito()

        self.assertEqual({"valid": True, "requires_password": True}, self.svc.richiede_password(token))
        self._richiesta_nuova()
        esito = self.svc.conferma(token, password=_PASSWORD, password_confirm=_PASSWORD, ip="198.51.100.32")
        self.assertEqual("CONFERMATA", esito["esito"])
        with connection.cursor() as cur:
            cur.execute("SELECT da_verificare FROM anagrafiche.soggetti WHERE codice_fiscale = %s", [self.cf])
            self.assertEqual((True,), cur.fetchone())

    def test_password_rifiutata_non_brucia_il_link(self) -> None:
        self._domanda()
        token = self._token_spedito()
        with self.assertRaises(Exception) as ctx, transaction.atomic():
            self.svc.conferma(token, password="corta", password_confirm="corta", ip=None)
        api = ErrorTranslator.to_api_error(ctx.exception)
        self.assertEqual("E_ISCRIZIONE_PASSWORD_MANCANTE", api.code, api.message)
        # Il link resta buono.
        self.assertEqual({"valid": True, "requires_password": True}, self.svc.richiede_password(token))

    def test_chiave_estranea_rifiutata(self) -> None:
        with self.assertRaises(Exception) as ctx:
            self._domanda(emittente_soggetto_ruolo_id=1)
        api = ErrorTranslator.to_api_error(ctx.exception)
        self.assertEqual("E_ANAG_VALIDAZIONE", api.code)
        self.assertIn("emittente_soggetto_ruolo_id", api.detail or "")
        self.assertEqual([], self.email.spedite)

    def test_token_che_non_vale(self) -> None:
        with self.assertRaises(Exception) as ctx, transaction.atomic():
            self.svc.richiede_password("0" * 64)
        self.assertEqual("E_TOKEN", ErrorTranslator.to_api_error(ctx.exception).code)

    def test_modulo_della_porta(self) -> None:
        modulo = self.svc.modulo(indirizzo=self.indirizzo)
        self.assertEqual(1, len(modulo["utilities"]), modulo["utilities"])
        self.assertIn(self.natura, [n["id"] for n in modulo["nature"]])
        della_natura = modulo["per_natura"][str(self.natura)]
        self.assertTrue(any(t["obbligatorio"] for t in della_natura["tipi_indirizzo"]), della_natura)
        self.assertIsInstance(della_natura["forme_giuridiche"], list)
        self.assertTrue(modulo["stati"])
        self.assertTrue(modulo["province"])

    def test_ricerche_geografiche(self) -> None:
        comuni, totale = self.svc.comuni(indirizzo=self.indirizzo, search=self.comune, limit=20, offset=0)
        self.assertIn(self.comune_id, [c["id"] for c in comuni])
        self.assertGreaterEqual(totale, 1)
        cap, totale = self.svc.codici_postali(indirizzo=self.indirizzo, comune_id=self.comune_id, limit=200)
        self.assertTrue(cap)
        self.assertEqual({self.comune_id}, {c["comune_id"] for c in cap})
        self.assertIsInstance(
            self.svc.stradario(indirizzo=self.indirizzo, comune_id=self.comune_id, search="via", limit=5), list,
        )
        self.assertIsInstance(
            self.svc.stradario_generale(indirizzo=self.indirizzo, search="roma", toponomastica_id=None, limit=5),
            list,
        )

    def test_fuori_dalla_porta(self) -> None:
        fuori = "nessuna-porta.example.invalid/"
        for lettura in (
            lambda: self.svc.modulo(indirizzo=fuori),
            lambda: self.svc.comuni(indirizzo=fuori, search=None, limit=5, offset=0),
            lambda: self.svc.codici_postali(indirizzo=fuori, comune_id=self.comune_id, limit=5),
        ):
            with self.subTest(), self.assertRaises(Exception) as ctx, transaction.atomic():
                lettura()
            self.assertEqual("E_PORTA_NON_TROVATA", ErrorTranslator.to_api_error(ctx.exception).code)
