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
   regole di Django rifiutano e' un 400 col campo del corpo (`new_password`), e il link resta buono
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
8) IscrizioneDaSeDbTests.test_societa_porta_la_provincia_rea — la societa' italiana coi dati societari:
   la provincia REA del corpo (`id_prov_iscri_rea`, il nome dei dati societari) arriva al verbo come
   `p_provincia_rea_id` (§5.15.19), sta nella domanda e, confermata, nei dati societari del soggetto
9) IscrizioneDaSeDbTests.test_operatore_approva_la_richiesta — R-B6-1: una seconda domanda sullo stesso
   soggetto, ancora da verificare, arriva all'operatore (`RICHIESTA`); la coda la porta col filtro di
   partenza e la chiave del motivo, il dettaglio coi dati dichiarati e gli indirizzi decodificati;
   l'approvazione e' `CONFERMATA` e manda l'invito della veste (Q-BE-B6-1) dalla porta dell'azienda.
   R-B6-2: in `RICHIESTA` i motivi delle due azioni sono vuoti, decisa portano `NON_IN_RICHIESTA`
10) IscrizioneDaSeDbTests.test_operatore_rifiuta_col_motivo — senza testo `E_ISCRIZIONE_MOTIVO_OBBLIGATORIO`
   col campo; col testo `RIFIUTATA`, il codice del sistema resta in `motivo` e il testo in `motivo_rifiuto`;
   gia' chiusa e senza testo `E_ISCRIZIONE_NON_IN_RICHIESTA` (R-B6-2: prima lo stato, poi il motivo);
   uno stato fuori vocabolario nel filtro e' un 400
11) IscrizioneDaSeDbTests.test_luogo_che_non_torna_sul_campo_della_domanda — V-1 (/verifica del
   2026-12-09): la prova della nascita rifiuta il luogo col campo che il guard nomina (`comune_id`), e il
   rifiuto accende la chiave della domanda, `comune_nascita_id`; nessuna email parte
12) IscrizioneDaSeDbTests.test_natura_spenta_per_il_cliente — R-A-2: la matrice del cliente
   costruita con la macro-tipologia del privato spenta e le altre accese. Il modulo non propone piu'
   il privato (le nature dal BB del DB), e la domanda col privato e' `E_RUOLO_NATURA_NON_AMMESSA`
   sul campo della domanda `tipo_soggetto_dettaglio_id`; nessuna email parte
13) IscrizioneDaSeDbTests.test_nessuna_natura_ammessa — R-A-2: le righe del cliente tutte spente.
   Il ruolo resta vincolato: il modulo rende zero nature (la pagina dice «iscrizione chiusa»,
   decisione di Tid 2026-12-09), mai il ripiego «tutte»
"""
from __future__ import annotations

import json
import unittest
from typing import Any

from django.db import connection, transaction

from apps.anagrafiche.services.iscrizioni_operatore_service import IscrizioniOperatoreService
from apps.anagrafiche.services.iscrizione_service import (
    MESSAGGIO_DOMANDA,
    PERCORSO_LINK,
    IscrizioneService,
)
from apps.core.services.error_translator import ErrorTranslator
from apps.core.tests.db_e2e import (
    apri_contesto_su,
    apri_transazione_annullata,
    piva_libera,
    richiedi_db_provvisto,
)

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
            cur.execute(
                "SELECT soggetto_ruolo_id, auth_user_id FROM dbops.fn_pgtap_crea_emittente_operatore('BEISCR')"
            )
            azienda, self.operatore = cur.fetchone()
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
            cur.execute(
                "SELECT s.ragione_sociale_completa FROM anagrafiche.soggetti_ruoli sr"
                "  JOIN anagrafiche.soggetti s ON s.id = sr.soggetto_id WHERE sr.id = %s",
                [azienda],
            )
            self.nome_azienda = cur.fetchone()[0]
            # Il privato italiano del seed e il suo primo indirizzo obbligatorio.
            cur.execute(
                "SELECT d.id FROM config.tipi_soggetto_dettaglio d"
                " WHERE d.codice_interno = 'PR' AND d.stato_id = script.fn_stato_id_da_iso2('IT')"
            )
            self.natura = cur.fetchone()[0]
            self.indirizzo_soggetto = self._indirizzo_della_natura(cur, self.natura)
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

    # Scopo: il primo indirizzo obbligatorio della natura, nella forma del suo
    #        stato (la nascita copia gli altri tipi).
    @staticmethod
    def _indirizzo_della_natura(cur: Any, natura: int) -> dict[str, Any]:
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
            [natura],
        )
        grezzo = cur.fetchone()[0]
        return json.loads(grezzo) if isinstance(grezzo, str) else grezzo

    # Scopo: una lettura da operatore dell'azienda: le domande sono sotto RLS,
    #        e a sessione vuota non si vedono (zero righe, non un dato). Poi la
    #        sessione torna vuota, come i verbi anonimi la vogliono.
    def _da_operatore(self, sql: str, *params: Any) -> tuple[Any, ...] | None:
        with connection.cursor() as cur:
            apri_contesto_su(cur, self.operatore)
            cur.execute(sql, list(params))
            riga = cur.fetchone()
            cur.execute("SELECT set_config('app.ruolo_applicativo', '', true),"
                        "       set_config('app.current_user_id', '', true)")
        return riga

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
        # Q-RA1-1: la scadenza resa dal verbo arriva al template, formattata.
        self.assertTrue(self.email.spedite[-1]["variabili"]["scadenza"])
        # Q-A-EMAIL-1: l'email nomina l'azienda della porta, letta a sessione
        # vuota, non il prodotto.
        self.assertEqual(self.nome_azienda, self.email.spedite[-1]["variabili"]["azienda"])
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
        # R-A-3: il codice suo, sul campo del corpo `new_password` (V-2).
        self.assertEqual("E_ISCRIZIONE_PASSWORD_NON_VALIDA", api.code, api.message)
        self.assertEqual(("new_password",), tuple(api.fields or ()))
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

    # ⭐ La provincia REA ha due nomi (§5.15.19): il corpo e i dati societari
    #    dicono `id_prov_iscri_rea`, la domanda `provincia_rea_id`. La traduzione
    #    sta nel repository; un parametro sbagliato e' un errore di firma, che
    #    solo una chiamata VERA vede. La si asserisce ai due capi.
    def test_societa_porta_la_provincia_rea(self) -> None:
        with connection.cursor() as cur:
            cur.execute(
                """
                SELECT d.id, m.forma_giuridica_id, fg.rea_policy, fg.capitale_sociale_policy,
                       (SELECT p.id FROM config.province p ORDER BY p.id LIMIT 1)
                  FROM config.tipi_soggetto_dettaglio d
                  JOIN config.forme_giuridiche_tipi_soggetto_dettaglio m ON m.tipo_soggetto_dettaglio_id = d.id
                  JOIN config.forme_giuridiche fg ON fg.id = m.forma_giuridica_id
                 WHERE d.codice_interno = 'SC' AND d.stato_id = script.fn_stato_id_da_iso2('IT')
                   AND fg.attivo AND fg.stato_id = d.stato_id AND fg.rea_policy <> 'NONE'
                   AND anagrafiche.fn_forma_giuridica_ammessa(m.forma_giuridica_id, d.id,
                                                              script.fn_giorno_operativo(now()))
                 ORDER BY m.forma_giuridica_id
                 LIMIT 1
                """
            )
            riga = cur.fetchone()
            self.assertIsNotNone(riga, "nessuna forma giuridica col REA per la societa' italiana del seed")
            natura, forma, _rea, capitale_policy, provincia = riga
            indirizzo = self._indirizzo_della_natura(cur, natura)
        piva = piva_libera()

        payload: dict[str, Any] = {
            "email": "iscritta.societa@example.invalid", "tipo_soggetto_dettaglio_id": natura,
            "stato_iso2": "IT", "codice_fiscale": piva, "partita_iva": piva,
            "ragione_sociale": "Societa' Iscritta BE", "referente": "Nino Referente",
            "forma_giuridica_id": forma, "id_prov_iscri_rea": provincia, "iscrizione_rea": f"REA-{piva}",
            "socio_unico": "SM", "liquidazione": "LN", "indirizzi": [indirizzo],
        }
        if capitale_policy != "NONE":
            payload["capitale_sociale"] = "10000.00"
        self.assertEqual(
            {"message": MESSAGGIO_DOMANDA},
            self.svc.registra(payload, indirizzo=self.indirizzo, provenienza="198.51.100.34"),
        )
        self.assertEqual(
            (provincia,),
            self._da_operatore("SELECT provincia_rea_id FROM anagrafiche.iscrizioni WHERE partita_iva = %s", piva),
        )

        token = self._token_spedito()
        self._richiesta_nuova()
        esito = self.svc.conferma(token, password=_PASSWORD, password_confirm=_PASSWORD, ip="198.51.100.33")
        self.assertEqual("CONFERMATA", esito["esito"])
        self.assertEqual(
            (provincia,),
            self._da_operatore(
                "SELECT ds.id_prov_iscri_rea FROM anagrafiche.dati_societari ds"
                "  JOIN anagrafiche.soggetti s ON s.id = ds.soggetto_id WHERE s.partita_iva = %s",
                piva,
            ),
        )

    # Scopo: una domanda che arriva all'operatore: il soggetto nasce da
    #        verificare dalla prima, e una seconda, con un'altra email, sullo
    #        stesso codice fiscale va in `RICHIESTA`. Poi la sessione e' quella
    #        dell'operatore dell'azienda col livello `TUTTO` sul cliente. Rende
    #        l'id della domanda.
    def _richiesta_all_operatore(self, email: str) -> int:
        self._domanda()
        self._richiesta_nuova()
        self.svc.conferma(self._token_spedito(), password=_PASSWORD, password_confirm=_PASSWORD, ip=None)
        self._domanda(email=email)
        self._richiesta_nuova()
        esito = self.svc.conferma(self._token_spedito(), password=_PASSWORD, password_confirm=_PASSWORD, ip=None)
        self.assertEqual("RICHIESTA", esito["esito"])
        with connection.cursor() as cur:
            cur.execute(
                "SELECT dbops.fn_pgtap_concedi_livello_area("
                "    %s, script.fn_area_di_oggetto('anagrafiche', 'cliente'), 'TUTTO'::config.livello_accesso)",
                [self.operatore],
            )
            apri_contesto_su(cur, self.operatore)
            cur.execute("SELECT id FROM anagrafiche.iscrizioni WHERE email = %s", [email])
            return int(cur.fetchone()[0])

    def test_operatore_approva_la_richiesta(self) -> None:
        email = "iscritto.secondo@example.invalid"
        domanda = self._richiesta_all_operatore(email)
        operatore = IscrizioniOperatoreService(email_service=self.email)  # type: ignore[arg-type]

        righe, totale = operatore.list_iscrizioni(stato="RICHIESTA", order_by="data_insert", order_dir="desc")
        riga = next(r for r in righe if r["id"] == domanda)
        self.assertGreaterEqual(totale, 1)
        self.assertTrue(all(r["stato"] == "RICHIESTA" for r in righe))
        self.assertEqual("anagrafiche.iscrizioni.stato.richiesta", riga["stato_key"])
        self.assertTrue(riga["motivo_key"].startswith("anagrafiche.iscrizioni.motivo."), riga["motivo_key"])
        self.assertEqual(self.url, riga["porta_url"])
        # R-B6-2: la domanda della mia azienda in RICHIESTA si decide, senza motivo.
        self.assertEqual((None, None, None, None), (
            riga["approvazione_blocco_reason"], riga["approvazione_blocco_reason_key"],
            riga["rifiuto_blocco_reason"], riga["rifiuto_blocco_reason_key"]))

        dettaglio = operatore.get_iscrizione(domanda)
        self.assertEqual(("Iscritti", "Primo", self.cf), (dettaglio["cognome"], dettaglio["nome"],
                                                          dettaglio["codice_fiscale"]))
        self.assertEqual(1, len(dettaglio["indirizzi"]))
        self.assertIsNotNone(dettaglio["indirizzi"][0]["tipo_indirizzo_descrizione"])
        self.assertIsNotNone(dettaglio["indirizzi"][0]["stato_descrizione"])

        spedite = len(self.email.spedite)
        esito = operatore.approva(domanda, invitato_da_user_id=self.operatore)
        self.assertEqual("CONFERMATA", esito["esito"])
        self.assertIsNotNone(esito["invito"])
        self.assertTrue(esito["invito"]["inviato"])
        invito = self.email.spedite[spedite]
        self.assertEqual(email, invito["destinatario"])
        self.assertTrue(invito["variabili"]["link"].startswith(self.url), invito["variabili"]["link"])
        self.assertTrue(invito["variabili"]["entita"].startswith("Cliente "))
        decisa = operatore.get_iscrizione(domanda)
        self.assertEqual("CONFERMATA", decisa["stato"])
        # R-B6-2: decisa, i due gesti si spengono col motivo della check.
        self.assertEqual(
            ("NON_IN_RICHIESTA", "anagrafiche.iscrizioni.decisione_blocco.non_in_richiesta"),
            (decisa["approvazione_blocco_reason"], decisa["approvazione_blocco_reason_key"]))
        self.assertEqual("NON_IN_RICHIESTA", decisa["rifiuto_blocco_reason"])

        with self.assertRaises(Exception) as ctx, transaction.atomic():
            operatore.approva(domanda, invitato_da_user_id=self.operatore)
        self.assertEqual("E_ISCRIZIONE_NON_IN_RICHIESTA", ErrorTranslator.to_api_error(ctx.exception).code)

    def test_operatore_rifiuta_col_motivo(self) -> None:
        domanda = self._richiesta_all_operatore("iscritto.terzo@example.invalid")
        operatore = IscrizioniOperatoreService(email_service=self.email)  # type: ignore[arg-type]
        motivo = operatore.get_iscrizione(domanda)["motivo"]

        with self.assertRaises(Exception) as ctx, transaction.atomic():
            operatore.rifiuta(domanda, {"motivo": "   "})
        api = ErrorTranslator.to_api_error(ctx.exception)
        self.assertEqual("E_ISCRIZIONE_MOTIVO_OBBLIGATORIO", api.code, api.message)
        self.assertIn("motivo", api.fields or {})

        with self.assertRaises(Exception) as ctx:
            operatore.rifiuta(domanda, {"motivo": "x", "altro": 1})
        self.assertEqual("E_ANAG_VALIDAZIONE", ErrorTranslator.to_api_error(ctx.exception).code)

        self.assertEqual({"esito": "RIFIUTATA"}, operatore.rifiuta(domanda, {"motivo": "Non e' il titolare"}))
        dettaglio = operatore.get_iscrizione(domanda)
        self.assertEqual(("RIFIUTATA", motivo, "Non e' il titolare"),
                         (dettaglio["stato"], dettaglio["motivo"], dettaglio["motivo_rifiuto"]))

        # R-B6-2, l'ordine nuovo: una domanda gia' chiusa, senza motivo, dice
        # che non aspetta piu' un operatore, non che manca il motivo.
        with self.assertRaises(Exception) as ctx, transaction.atomic():
            operatore.rifiuta(domanda, {})
        self.assertEqual("E_ISCRIZIONE_NON_IN_RICHIESTA", ErrorTranslator.to_api_error(ctx.exception).code)

        with self.assertRaises(Exception) as ctx:
            operatore.list_iscrizioni(stato="BOH")
        self.assertEqual("E_ANAG_VALIDAZIONE", ErrorTranslator.to_api_error(ctx.exception).code)

    def test_luogo_che_non_torna_sul_campo_della_domanda(self) -> None:
        # Il codice della domanda porta Roma (il builder senza comune); il
        # comune dichiarato e' un altro.
        with connection.cursor() as cur:
            cur.execute("SELECT id FROM config.comuni WHERE extra_country ->> 'codice_catastale' <> 'H501'"
                        " ORDER BY id LIMIT 1")
            altrove = cur.fetchone()[0]
        with self.assertRaises(Exception) as ctx, transaction.atomic():
            self._domanda(comune_nascita_id=altrove)
        api = ErrorTranslator.to_api_error(ctx.exception)
        self.assertEqual("E_CF_INCOERENTE_LUOGO_NASCITA", api.code, api.message)
        self.assertEqual(("comune_nascita_id",), tuple(api.fields or ()))
        self.assertEqual([], self.email.spedite)

    # Scopo: la matrice delle nature del cliente (`CL`), costruita nella
    #        transazione: una riga per ogni macro-tipologia, accesa salvo
    #        `spenta` (o tutte spente). Non si appoggia alle righe del seed.
    @staticmethod
    def _matrice_del_cliente(cur: Any, *, spenta: str | None = None, tutte_spente: bool = False) -> None:
        cur.execute(
            "INSERT INTO config.tipi_ruoli_nature_ammesse (tipo_ruolo_id, tipo_soggetto_id, attivo)"
            " SELECT tr.id, ts.id, NOT (%s OR ts.id IS NOT DISTINCT FROM %s)"
            "   FROM config.tipi_ruoli tr CROSS JOIN config.tipi_soggetto ts"
            "  WHERE tr.codice_interno = 'CL'"
            " ON CONFLICT (tipo_ruolo_id, tipo_soggetto_id)"
            " DO UPDATE SET attivo = EXCLUDED.attivo, valido_dal = NULL, valido_al = NULL",
            [tutte_spente, spenta],
        )

    def test_natura_spenta_per_il_cliente(self) -> None:
        with connection.cursor() as cur:
            cur.execute("SELECT tipo_soggetto_id FROM config.tipi_soggetto_dettaglio WHERE id = %s", [self.natura])
            macro = cur.fetchone()[0]
            self._matrice_del_cliente(cur, spenta=macro)
        modulo = self.svc.modulo(indirizzo=self.indirizzo)
        self.assertNotIn(self.natura, [n["id"] for n in modulo["nature"]])
        self.assertTrue(modulo["nature"])
        with self.assertRaises(Exception) as ctx, transaction.atomic():
            self._domanda()
        api = ErrorTranslator.to_api_error(ctx.exception)
        self.assertEqual("E_RUOLO_NATURA_NON_AMMESSA", api.code, api.message)
        self.assertEqual(("tipo_soggetto_dettaglio_id",), tuple(api.fields or ()))
        self.assertEqual([], self.email.spedite)

    def test_nessuna_natura_ammessa(self) -> None:
        with connection.cursor() as cur:
            self._matrice_del_cliente(cur, tutte_spente=True)
        modulo = self.svc.modulo(indirizzo=self.indirizzo)
        self.assertEqual([], modulo["nature"])
        self.assertEqual({}, modulo["per_natura"])
        self.assertTrue(modulo["utilities"])
