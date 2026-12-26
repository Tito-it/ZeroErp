# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: CF e P.IVA gia' scritti di un soggetto, dal service vero al DATABASE
#        VERO (S-BE-3 di brief-db-revisione-dbops §32): la lista dei campi non
#        modificabili del dettaglio li porta dal DB (`fn_non_editable_fields`
#        sul record), e la PATCH che li cambia riceve
#        `E_SOGGETTO_ID_FISCALE_IMMUTABILE` col campo acceso.
# Note: ⛔ Il backend NON tiene la regola: fino al 2026-11-09 era un gap del
#       service («valorizzato → bloccato»), che bloccava anche il SUPER_ADMIN.
#       La sede e' `anagrafiche.fn_soggetto_id_fiscale_bloccato`: scritto e chi
#       agisce non e' SUPER_ADMIN. Per questo i due ruoli si COSTRUISCONO
#       (`dbops.fn_pgtap_crea_operatore_umano`): l'helper `apri_contesto_operatore`
#       sceglie un `is_superuser`, che puo' essere anche SUPER_ADMIN, e allora
#       niente risulterebbe bloccato — verde a vuoto.
#       Transazione ANNULLATA, ogni rifiuto in un SAVEPOINT.
#       Opt-in `ZEROERP_TEST_DB_E2E=1` (acceso in CI).
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) SoggettiIdFiscaleImmutabileDbTests.test_operatore_vede_bloccati_i_dati_scritti
2) SoggettiIdFiscaleImmutabileDbTests.test_super_admin_li_puo_correggere
3) SoggettiIdFiscaleImmutabileDbTests.test_patch_che_cambia_un_dato_scritto_accende_il_campo
La finestra di correzione nel dettaglio (brief-db-accessi-area-clienti §5.15.16 punto 8,
2026-12-08): lo stato, e il motivo della finestra chiusa.
4) FinestraCorrezioneDbTests.test_finestra_aperta_operatore_tutto — soggetto di nessuna azienda,
   operatore col livello TUTTO: il dettaglio porta lo stato, CF, P.IVA e stato accesi,
   `can_correggere_id_fiscale`; la PATCH della P.IVA passa, quella dello stato passa il lucchetto
5) FinestraCorrezioneDbTests.test_finestra_chiusa_altra_azienda — l'azienda di un altro
   perimetro: i tre campi spenti e il motivo generico `E_MODIFICA_RISERVATA_AMMINISTRATORE`
   con la sua chiave, che non dice che c'entra un'altra azienda
6) FinestraCorrezioneDbTests.test_stato_null_rifiutato — `stato_id: null` e' un 400 che lo
   nomina, prima del DB
"""
from __future__ import annotations

import unittest

from django.db import connection, transaction

from apps.anagrafiche.services.soggetti_service import SoggettiService
from apps.core.db.lock_columns_repository import LockColumnsRepository
from apps.core.services.error_translator import ErrorTranslator
from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import (
    apri_contesto_su,
    apri_operatore_con_aree,
    apri_transazione_annullata,
    cf_libero,
    piva_libera,
    richiedi_db_provvisto,
)

_COLONNE = ("codice_fiscale", "partita_iva")


class SoggettiIdFiscaleImmutabileDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto("anagrafiche.fn_soggetto_id_fiscale_bloccato(uuid,text)")

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        LockColumnsRepository.cache_clear()
        self.addCleanup(LockColumnsRepository.cache_clear)
        with connection.cursor() as cur:
            cur.execute("SELECT auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('BE-idfisc-SA', true)")
            self.super_admin = cur.fetchone()[0]
            cur.execute("SELECT auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('BE-idfisc-OP', false)")
            self.operatore = cur.fetchone()[0]
            apri_contesto_su(cur, self.operatore)
            cur.execute("SELECT dbops.fn_pgtap_crea_soggetto_pg('BE id fiscale immutabile')::text")
            self.soggetto = cur.fetchone()[0]
            cur.execute(
                "SELECT codice_fiscale, partita_iva FROM anagrafiche.soggetti WHERE id = %s",
                [self.soggetto],
            )
            valori = dict(zip(_COLONNE, cur.fetchone(), strict=True))
        # Il builder scrive almeno uno dei due: e' quello che si prova.
        self.scritte = [c for c in _COLONNE if (valori[c] or "").strip()]
        self.assertTrue(self.scritte, "il builder della PG non ha scritto ne' CF ne' P.IVA")

    def _non_editabili(self) -> list[str]:
        return SoggettiService._compute_non_editable_fields({"id": self.soggetto})

    # 1. Da operatore i dati scritti sono nella lista, insieme a `codice`.
    def test_operatore_vede_bloccati_i_dati_scritti(self) -> None:
        campi = self._non_editabili()
        self.assertIn("codice", campi)
        for colonna in self.scritte:
            self.assertIn(colonna, campi)

    # 2. Il SUPER_ADMIN li corregge: la lista non li spegne.
    def test_super_admin_li_puo_correggere(self) -> None:
        with connection.cursor() as cur:
            apri_contesto_su(cur, self.super_admin)
        campi = self._non_editabili()
        for colonna in self.scritte:
            self.assertNotIn(colonna, campi)

    # 3. La PATCH dell'operatore che cambia un dato scritto con un altro valido
    #    e libero: il rifiuto del guard arriva tradotto come dal middleware,
    #    col campo. (Svuotarlo lo rifiuta prima l'obbligatorieta' della natura,
    #    `E_CF_OBBLIGATORIO`: un'altra regola.)
    def test_patch_che_cambia_un_dato_scritto_accende_il_campo(self) -> None:
        colonna = self.scritte[0]
        # Il soggetto e' una PG: il CF si compone dalla ragione sociale, senza
        # nome. Qui si prova il lucchetto, non la coerenza del CF.
        nuovo = (
            cf_libero("BE id fiscale immutabile", None) if colonna == "codice_fiscale"
            else piva_libera()
        )
        try:
            with transaction.atomic():
                SoggettiService().update_soggetto(self.soggetto, {colonna: nuovo})
        except Exception as exc:  # la strada e' cio' che si prova
            api = ErrorTranslator.to_api_error(exc)
            self.assertEqual(api.code, "E_SOGGETTO_ID_FISCALE_IMMUTABILE", f"{api.message} — {exc!r}")
            self.assertIn(colonna, api.fields or ())
            return
        self.fail("cambiare un dato fiscale scritto e' stato accettato")


class FinestraCorrezioneDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto("anagrafiche.fn_check_correzione_id_fiscale(uuid)")

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        LockColumnsRepository.cache_clear()
        self.addCleanup(LockColumnsRepository.cache_clear)
        with connection.cursor() as cur:
            # L'azienda di un ALTRO perimetro, costruita prima: il suo soggetto
            # e' un'azienda che l'operatore sotto non ha.
            # ⚠️ Il soggetto dell'azienda si legge col contesto del SUO
            #    operatore: i ruoli sono sotto RLS, e senza contesto la riga
            #    non si vede (zero righe, non un dato).
            cur.execute(
                "SELECT soggetto_ruolo_id, auth_user_id"
                "  FROM dbops.fn_pgtap_crea_emittente_operatore('BEFINB')"
            )
            ruolo_azienda, operatore_altrui = cur.fetchone()
            apri_contesto_su(cur, int(operatore_altrui))
            cur.execute(
                "SELECT soggetto_id::text FROM anagrafiche.soggetti_ruoli WHERE id = %s",
                [ruolo_azienda],
            )
            self.azienda_altrui = cur.fetchone()[0]
            self.operatore = apri_operatore_con_aree(cur, aree=("anagrafiche",))
            # Un soggetto senza conti e che non e' un'azienda: di nessuna azienda,
            # quindi la finestra e' aperta a chi ha il livello.
            cur.execute("SELECT dbops.fn_pgtap_crea_soggetto_pg('BE finestra aperta')::text")
            self.soggetto = cur.fetchone()[0]
            cur.execute(
                "SELECT id FROM config.stati"
                " WHERE id <> (SELECT stato_id FROM anagrafiche.soggetti WHERE id = %s)"
                "   AND codice_iso2 IS NOT NULL ORDER BY id LIMIT 1",
                [self.soggetto],
            )
            self.altro_stato = cur.fetchone()[0]
        self.svc = SoggettiService()

    def test_finestra_aperta_operatore_tutto(self) -> None:
        dettaglio = self.svc.get_soggetto(self.soggetto, None, figli_bloccati=frozenset())
        self.assertIsNotNone(dettaglio["stato_id"])
        self.assertTrue(dettaglio["stato_descrizione"])
        self.assertTrue(dettaglio["can_correggere_id_fiscale"])
        self.assertIsNone(dettaglio["can_correggere_id_fiscale_reason"])
        for colonna in ("codice_fiscale", "partita_iva", "stato_id"):
            with self.subTest(colonna=colonna):
                self.assertNotIn(colonna, dettaglio["non_editable_fields"])

        # La correzione della partita IVA passa: la finestra e' aperta.
        nuova_piva = piva_libera()
        self.svc.update_soggetto(self.soggetto, {"partita_iva": nuova_piva})
        self.assertEqual(nuova_piva, self.svc.get_soggetto(self.soggetto, None, figli_bloccati=frozenset())["partita_iva"])
        # Lo stato passa il lucchetto e arriva alla regola del VALORE: la forma
        # giuridica italiana del builder non e' coerente con un altro paese.
        # ⭐ E' la prova che a fermarlo non e' la finestra
        #    (`E_SOGGETTO_ID_FISCALE_IMMUTABILE`), che parlerebbe per prima.
        try:
            with transaction.atomic():
                self.svc.update_soggetto(self.soggetto, {"stato_id": self.altro_stato})
        except Exception as exc:  # la strada e' cio' che si prova
            api = ErrorTranslator.to_api_error(exc)
            self.assertNotEqual("E_SOGGETTO_ID_FISCALE_IMMUTABILE", api.code, api.message)

    def test_finestra_chiusa_altra_azienda(self) -> None:
        dettaglio = self.svc.get_soggetto(self.azienda_altrui, None, figli_bloccati=frozenset())
        self.assertFalse(dettaglio["can_correggere_id_fiscale"])
        self.assertEqual(
            "E_MODIFICA_RISERVATA_AMMINISTRATORE", dettaglio["can_correggere_id_fiscale_reason"])
        self.assertEqual(
            "common.azione_reason.riservata_amministratore",
            dettaglio["can_correggere_id_fiscale_reason_key"],
        )
        self.assertIn("stato_id", dettaglio["non_editable_fields"])

    def test_stato_null_rifiutato(self) -> None:
        with self.assertRaises(ServiceError) as ctx:
            self.svc.update_soggetto(self.soggetto, {"stato_id": None})
        self.assertIn("stato_id", ctx.exception.message)
