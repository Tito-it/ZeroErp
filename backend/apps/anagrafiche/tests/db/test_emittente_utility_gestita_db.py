# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le utility che un'azienda gestisce, dal service VERO sul DB vero
#        (brief-db-utility-gestite-dall-emittente §10 R-2, R-3, R-4): la lista
#        del drawer «Gestisci utilities» letta dal BB `fn_utilities_emittente`,
#        l'attivazione senza parametri, i parametri riportati a NULL, la
#        cancellazione rifiutata finche' un billing account usa la coppia.
# Note: ⭐ PERCHE' SUL DB. Il rifiuto della cancellazione e' una FK composta
#       DIFFERITA sul figlio: un mock non vede ne' il nome del vincolo che
#       arriva, ne' QUANDO arriva (a fine istruzione in autocommit; al COMMIT
#       dentro un `atomic`, fuori dalla traduzione del service). Qui la
#       transazione del test e' annullata, quindi la cancellazione gira con
#       `SET CONSTRAINTS ALL IMMEDIATE`, come la vedrebbe l'autocommit.
#       Il mondo si COSTRUISCE: azienda da `dbops.fn_pgtap_crea_emittente_operatore`
#       (gestisce ogni utility ammessa per EF), cliente da
#       `dbops.fn_pgtap_crea_cliente_ba` col contesto del suo operatore, SUPER_ADMIN col contesto aperto per
#       ultimo. Opt-in `ZEROERP_TEST_DB_E2E=1`.
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) EmittenteUtilityGestitaDbTests.test_lista_dal_bb — ogni utility ammessa per EF, gestita
   con la sua riga; i valori scritti NULL accanto agli effettivi
2) EmittenteUtilityGestitaDbTests.test_attiva_senza_parametri_e_toglie — tolta la riga
   inutilizzata, l'utility torna attivabile; riattivata con il solo `utility_id`
3) EmittenteUtilityGestitaDbTests.test_parametri_a_null — i parametri scritti e riportati a
   NULL: `personalizzata` segue
4) EmittenteUtilityGestitaDbTests.test_in_uso_non_si_toglie — con un billing account sulla
   coppia la cancellazione e' `E_ANAG_FK` col messaggio parlante, la riga resta
5) EmittenteUtilityGestitaDbTests.test_attivo_rifiutato — `attivo` in una PATCH e' un 400
   che lo nomina, prima del DB
6) EmittenteUtilityGestitaDbTests.test_aperta_iscrizione_senza_pdp — un'utility che non
   chiede il PDP si apre e si richiude; la lista lo dice; il «togli i parametri» non la tocca
7) EmittenteUtilityGestitaDbTests.test_aperta_iscrizione_col_pdp_rifiutata — un'utility che
   chiede il PDP non si apre: `E_UTILITY_PDP_NON_APRIBILE` col campo, dal guard del DB
8) EmittenteUtilityGestitaDbTests.test_aperta_iscrizione_null_rifiutata — `null` sul segno e'
   un 400 che lo nomina, prima del DB (la colonna e' NOT NULL, non ha un «vale il sistema»)
(brief-db-accessi-area-clienti §5.15.16 punto 9, 2026-12-08)
9) EmittenteUtilityGestitaDbTests.test_il_negozio_dell_utility — il negozio si apre e si chiude
   su ogni utility, anche col PDP, senza toccare l'iscrizione ne' i parametri; `null` e' un 400
(brief-negozio-area-clienti §20.6, R-17, 2026-12-31)
10) EmittenteUtilityGestitaDbTests.test_il_negozio_vuole_l_email_dell_azienda — senza un'email
    fra i contatti predefiniti dell'azienda il negozio non si apre, ne' in modifica ne' alla
    nascita della riga: 409 `E_SHOP_NEGOZIO_SENZA_EMAIL_AZIENDA`, campo `aperta_negozio`,
    bersaglio il soggetto dell'azienda. Rimessa l'email, si apre
11) EmittenteUtilityGestitaDbTests.test_a_negozio_aperto_l_email_dell_azienda_resta — togliere
    l'email al contatto, o cancellarlo, e' 409 `E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO`, campo
    `email`, bersaglio il soggetto. Il guard giudica al COMMIT: qui lo si chiama subito
"""
from __future__ import annotations

import unittest

from django.db import DatabaseError, connection, transaction

from apps.anagrafiche.services.emittenti_fiscali_service import (
    EmittentiFiscaliUtilitiesService,
)
from apps.core.services.error_translator import ErrorTranslator
from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import (
    apri_contesto_su,
    apri_super_admin_costruito,
    apri_transazione_annullata,
    richiedi_db_provvisto,
)

# Il guard differito dell'email dell'azienda, chiamato subito: dalle rotte lo
# giudica il COMMIT della richiesta, che in un test annullato non arriva.
_GUARD_EMAIL_AZIENDA_IMMEDIATO = (
    "SET CONSTRAINTS anagrafiche.trg_contatti_def_guard_email_azienda_negozio_upd_dlt IMMEDIATE"
)


class EmittenteUtilityGestitaDbTests(unittest.TestCase):

    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto("anagrafiche.fn_utilities_emittente(bigint, varchar)")

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        with connection.cursor() as cur:
            cur.execute(
                "SELECT emittente_fiscale_id, soggetto_ruolo_id, auth_user_id"
                "  FROM dbops.fn_pgtap_crea_emittente_operatore('UTG')"
            )
            emittente_id, sr_id, operatore = cur.fetchone()
            self.emittente_id, self.sr_id = int(emittente_id), int(sr_id)
            self.operatore = int(operatore)
        self.svc = EmittentiFiscaliUtilitiesService()

    # Scopo: il SUPER_ADMIN col contesto aperto, PER ULTIMO: un cliente si
    #        costruisce prima (il legame del BA lo scriverebbe il trigger verso
    #        l'emittente di chi agisce, e il SUPER_ADMIN non ne ha uno).
    @staticmethod
    def _apri_admin() -> None:
        with connection.cursor() as cur:
            apri_super_admin_costruito(cur, etichetta="utility gestite admin")

    def _righe(self) -> dict[int, dict]:
        return {r["utility_id"]: r for r in self.svc.list_records(self.emittente_id)}

    def _una_gestita(self) -> dict:
        gestite = [r for r in self._righe().values() if r["gestita"]]
        if not gestite:
            self.skipTest("la matrice non ammette nessuna utility per EF su questo DB")
        return gestite[0]

    # Scopo: l'utility della prima riga dell'azienda, letta prima del contesto.
    def _prima_utility(self) -> int:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT min(utility_id) FROM anagrafiche.emittenti_fiscali_utilities"
                " WHERE emittente_soggetto_ruolo_id = %s",
                [self.sr_id],
            )
            utility_id = cur.fetchone()[0]
        if utility_id is None:
            self.skipTest("la matrice non ammette nessuna utility per EF su questo DB")
        return int(utility_id)

    def test_lista_dal_bb(self) -> None:
        self._apri_admin()
        elenco = self.svc.list_records(self.emittente_id)
        # L'ordine lo fissa la query del repository (per descrizione), non il BB.
        chiavi = [(r["utility_descrizione"], r["utility_id"]) for r in elenco]
        self.assertEqual(sorted(chiavi), chiavi)
        righe = self._righe()
        self.assertTrue(righe, "la matrice ammette almeno un'utility per EF")
        for r in righe.values():
            with self.subTest(utility=r["utility_codice"]):
                # L'azienda di prova gestisce ogni utility ammessa, senza parametri.
                self.assertTrue(r["gestita"])
                self.assertIsNotNone(r["record_id"])
                self.assertFalse(r["personalizzata"])
                self.assertIsNone(r["arrotondamento_importi_dec"])
                # Il BB da' comunque i parametri effettivi (azienda, poi sistema).
                self.assertIsNotNone(r["effettivo_arrotondamento_importi_dec"])
                self.assertIsNotNone(r["effettivo_metodo_arrotondamento_importi"])
                self.assertFalse(r["can_attivare"])
                self.assertTrue(r["can_remove"])

    def test_attiva_senza_parametri_e_toglie(self) -> None:
        self._apri_admin()
        riga = self._una_gestita()
        self.assertEqual(
            {"deleted": True}, self.svc.elimina_record(self.emittente_id, riga["record_id"]),
        )
        tolta = self._righe()[riga["utility_id"]]
        self.assertFalse(tolta["gestita"])
        self.assertIsNone(tolta["record_id"])
        self.assertTrue(tolta["can_attivare"])

        nuovo = self.svc.crea_record(self.emittente_id, {"utility_id": riga["utility_id"]})
        riattivata = self._righe()[riga["utility_id"]]
        self.assertEqual(nuovo["id"], riattivata["record_id"])
        self.assertTrue(riattivata["gestita"])

    def test_parametri_a_null(self) -> None:
        self._apri_admin()
        riga = self._una_gestita()
        self.svc.aggiorna_record(
            self.emittente_id, riga["record_id"],
            {"arrotondamento_importi_dec": 0, "metodo_arrotondamento_importi": "HALF_DOWN"},
        )
        scritta = self._righe()[riga["utility_id"]]
        self.assertTrue(scritta["personalizzata"])
        self.assertTrue(scritta["can_reset"])
        self.assertEqual(0, scritta["effettivo_arrotondamento_importi_dec"])

        self.svc.aggiorna_record(
            self.emittente_id, riga["record_id"],
            {"arrotondamento_importi_dec": None, "metodo_arrotondamento_importi": None},
        )
        tornata = self._righe()[riga["utility_id"]]
        self.assertFalse(tornata["personalizzata"])
        self.assertIsNone(tornata["arrotondamento_importi_dec"])
        self.assertTrue(tornata["gestita"], "i parametri a NULL non tolgono l'utility")

    def test_in_uso_non_si_toglie(self) -> None:
        utility_id = self._prima_utility()
        with connection.cursor() as cur:
            # Il cliente lo crea l'operatore dell'azienda (RLS del billing
            # account): il legame lo scrive il trigger verso il suo emittente.
            apri_contesto_su(cur, self.operatore)
            cur.execute(
                "SELECT billing_account_id FROM dbops.fn_pgtap_crea_cliente_ba('UTG uso', %s)",
                [utility_id],
            )
            cur.execute("SET CONSTRAINTS ALL IMMEDIATE")
        self._apri_admin()
        riga = self._righe()[utility_id]
        # Il savepoint tiene viva la transazione del test dopo il rifiuto.
        with self.assertRaises(ServiceError) as ctx, transaction.atomic():
            self.svc.elimina_record(self.emittente_id, riga["record_id"])
        self.assertEqual("E_ANAG_FK", ctx.exception.code)
        self.assertIn("non si puo' togliere", ctx.exception.message)
        self.assertTrue(self._righe()[riga["utility_id"]]["gestita"])

    def test_attivo_rifiutato(self) -> None:
        self._apri_admin()
        riga = self._una_gestita()
        with self.assertRaises(ServiceError) as ctx:
            self.svc.aggiorna_record(self.emittente_id, riga["record_id"], {"attivo": False})
        self.assertEqual("E_ANAG_VALIDAZIONE", ctx.exception.code)

    # Scopo: la riga gestita di un'utility che chiede (o non chiede) il PDP,
    #        letta dal catalogo. ⭐ Si sceglie per `richiede_pdp`, non per codice:
    #        il caso lo decide la colonna (il seed oggi da' TEL senza ed ENE con).
    def _gestita_con_pdp(self, richiede_pdp: bool) -> dict:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT min(e.utility_id)"
                "  FROM anagrafiche.emittenti_fiscali_utilities e"
                "  JOIN config.utilities u ON u.id = e.utility_id"
                " WHERE e.emittente_soggetto_ruolo_id = %s AND u.richiede_pdp = %s",
                [self.sr_id, richiede_pdp],
            )
            utility_id = cur.fetchone()[0]
        if utility_id is None:
            self.skipTest(
                f"nessuna utility ammessa per EF con richiede_pdp = {richiede_pdp}:"
                " il caso non si costruisce senza scrivere il catalogo delle utility")
        self._apri_admin()
        return self._righe()[int(utility_id)]

    def test_aperta_iscrizione_senza_pdp(self) -> None:
        riga = self._gestita_con_pdp(False)
        self.assertFalse(riga["aperta_iscrizione"], "un'azienda nuova non apre niente")

        self.svc.aggiorna_record(
            self.emittente_id, riga["record_id"], {"aperta_iscrizione": True})
        aperta = self._righe()[riga["utility_id"]]
        self.assertTrue(aperta["aperta_iscrizione"])
        # Il segno non e' un parametro: non rende la riga «personalizzata».
        self.assertFalse(aperta["personalizzata"])

        # Il «togli i parametri» (i quattro a NULL) lascia il segno com'e'.
        self.svc.aggiorna_record(self.emittente_id, riga["record_id"], {
            "minimo_soglia_min": None, "minimo_soglia_max": None,
            "arrotondamento_importi_dec": None, "metodo_arrotondamento_importi": None,
        })
        self.assertTrue(self._righe()[riga["utility_id"]]["aperta_iscrizione"])

        self.svc.aggiorna_record(
            self.emittente_id, riga["record_id"], {"aperta_iscrizione": False})
        self.assertFalse(self._righe()[riga["utility_id"]]["aperta_iscrizione"])

    def test_aperta_iscrizione_col_pdp_rifiutata(self) -> None:
        riga = self._gestita_con_pdp(True)
        with self.assertRaises(ServiceError) as ctx, transaction.atomic():
            self.svc.aggiorna_record(
                self.emittente_id, riga["record_id"], {"aperta_iscrizione": True})
        self.assertEqual("E_UTILITY_PDP_NON_APRIBILE", ctx.exception.code)
        self.assertIn("aperta_iscrizione", str(ctx.exception.detail))
        self.assertFalse(self._righe()[riga["utility_id"]]["aperta_iscrizione"])

    def test_aperta_iscrizione_null_rifiutata(self) -> None:
        self._apri_admin()
        riga = self._una_gestita()
        with self.assertRaises(ServiceError) as ctx:
            self.svc.aggiorna_record(
                self.emittente_id, riga["record_id"], {"aperta_iscrizione": None})
        self.assertEqual("E_ANAG_VALIDAZIONE", ctx.exception.code)
        self.assertIn("aperta_iscrizione", ctx.exception.message)

    def test_il_negozio_dell_utility(self) -> None:
        self._apri_admin()
        for riga in self._righe().values():
            with self.subTest(utility=riga["utility_codice"]):
                self.assertFalse(riga["aperta_negozio"], "un'azienda nuova non ha il negozio")
                self.svc.aggiorna_record(self.emittente_id, riga["record_id"], {"aperta_negozio": True})
                aperta = self._righe()[riga["utility_id"]]
                self.assertEqual({**riga, "aperta_negozio": True}, aperta)
                self.svc.aggiorna_record(self.emittente_id, riga["record_id"], {"aperta_negozio": False})
                self.assertFalse(self._righe()[riga["utility_id"]]["aperta_negozio"])
        with self.assertRaises(ServiceError) as ctx:
            self.svc.aggiorna_record(self.emittente_id, riga["record_id"], {"aperta_negozio": None})
        self.assertEqual("E_ANAG_VALIDAZIONE", ctx.exception.code)
        self.assertIn("aperta_negozio", ctx.exception.message)

    # ── R-17: il negozio e l'email dell'azienda ──────────────────

    # Scopo: il soggetto dell'azienda e i suoi contatti con un'email.
    def _contatti_con_email(self) -> tuple[str, list[int]]:
        with connection.cursor() as cur:
            cur.execute("SELECT soggetto_id FROM anagrafiche.soggetti_ruoli WHERE id = %s", [self.sr_id])
            soggetto_id = str(cur.fetchone()[0])
            cur.execute(
                "SELECT id FROM anagrafiche.contatti WHERE soggetto_id = %s::uuid AND email IS NOT NULL ORDER BY id",
                [soggetto_id],
            )
            return soggetto_id, [r[0] for r in cur.fetchall()]

    # Scopo: l'errore come lo vede il client: codice, status, campi, bersagli.
    @staticmethod
    def _envelope(exc: Exception) -> tuple[str, int, tuple[str, ...] | None, list[dict] | None]:
        api = ErrorTranslator.to_api_error(exc)
        return api.code, ErrorTranslator.get_http_status(api), api.fields, api.to_dict().get("targets")

    def test_il_negozio_vuole_l_email_dell_azienda(self) -> None:
        self._apri_admin()
        riga = self._una_gestita()
        soggetto_id, contatti = self._contatti_con_email()
        self.assertTrue(contatti, "l'azienda di prova nasce con un'email")
        with connection.cursor() as cur:
            cur.execute(
                "UPDATE anagrafiche.contatti SET email = NULL, telefono = COALESCE(telefono, '0212345678')"
                " WHERE id = ANY(%s) RETURNING id, email",
                [contatti],
            )
            tolte = dict(cur.fetchall())
        self.assertEqual(sorted(tolte), contatti)
        atteso = (
            "E_SHOP_NEGOZIO_SENZA_EMAIL_AZIENDA", 409, ("aperta_negozio",),
            [{"type": "SOGGETTO", "id": soggetto_id}],
        )

        with self.assertRaises(ServiceError) as ctx, transaction.atomic():
            self.svc.aggiorna_record(self.emittente_id, riga["record_id"], {"aperta_negozio": True})
        self.assertEqual(self._envelope(ctx.exception), atteso)
        self.assertFalse(self._righe()[riga["utility_id"]]["aperta_negozio"])

        # Alla nascita della riga vale lo stesso.
        self.svc.elimina_record(self.emittente_id, riga["record_id"])
        with self.assertRaises(ServiceError) as ctx, transaction.atomic():
            self.svc.crea_record(self.emittente_id, {"utility_id": riga["utility_id"], "aperta_negozio": True})
        self.assertEqual(self._envelope(ctx.exception), atteso)
        nuova = self.svc.crea_record(self.emittente_id, {"utility_id": riga["utility_id"]})

        # Rimessa l'email, il negozio si apre.
        with connection.cursor() as cur:
            cur.execute(
                "UPDATE anagrafiche.contatti SET email = 'azienda.utg@example.invalid' WHERE id = %s", [contatti[0]],
            )
        self.svc.aggiorna_record(self.emittente_id, nuova["id"], {"aperta_negozio": True})
        self.assertTrue(self._righe()[riga["utility_id"]]["aperta_negozio"])

    def test_a_negozio_aperto_l_email_dell_azienda_resta(self) -> None:
        from apps.anagrafiche.services.soggetti_service import SoggettiService

        self._apri_admin()
        riga = self._una_gestita()
        soggetto_id, contatti = self._contatti_con_email()
        self.assertTrue(contatti, "l'azienda di prova nasce con un'email")
        self.svc.aggiorna_record(self.emittente_id, riga["record_id"], {"aperta_negozio": True})
        atteso = (
            "E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO", 409, ("email",),
            [{"type": "SOGGETTO", "id": soggetto_id}],
        )
        gesti = {
            "modifica": lambda c: SoggettiService().update_contatto(
                c, {"email": None, "telefono": "0212345678"}, soggetto_id=soggetto_id),
            "cancellazione": lambda c: SoggettiService().delete_contatto(soggetto_id, c),
        }
        for nome, gesto in gesti.items():
            with self.subTest(gesto=nome):
                with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
                    for contatto in contatti:
                        gesto(contatto)
                    with connection.cursor() as cur:
                        cur.execute(_GUARD_EMAIL_AZIENDA_IMMEDIATO)
                self.assertEqual(self._envelope(ctx.exception), atteso)
        self.assertEqual(self._contatti_con_email()[1], contatti)

        # A negozio chiuso l'email si toglie.
        self.svc.aggiorna_record(self.emittente_id, riga["record_id"], {"aperta_negozio": False})
        with transaction.atomic():
            for contatto in contatti:
                gesti["modifica"](contatto)
            with connection.cursor() as cur:
                cur.execute(_GUARD_EMAIL_AZIENDA_IMMEDIATO)
        self.assertEqual(self._contatti_con_email()[1], [])
