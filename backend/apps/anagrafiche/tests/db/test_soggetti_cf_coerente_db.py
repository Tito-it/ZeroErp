# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il codice fiscale coerente con la persona, dal service vero al
#        DATABASE VERO (D15 di brief-db-accessi-area-clienti §5.15.16): il
#        backend non lo giudica piu' (la copia `_valida_cf_congruenza` e'
#        ritirata il 2026-12-07), quindi il rifiuto deve arrivare dal guard
#        `trgfn_soggetti_guard_cf_coerente`, col codice del catalogo e il campo
#        del dato da accendere, passando da `ErrorTranslator.to_api_error` (lo
#        stesso punto del middleware).
# Note: ⛔ La regola ha una sede sola, `script.fn_check_codice_fiscale_coerente`
#       (guida soggetti-e-ruoli-anagrafici). Qui si prova la STRADA, non la
#       regola: i casi della regola (omocodia, luogo, sesso X) li prova il pgTAP
#       del lotto L1.
#       ⚠️ Il mondo si COSTRUISCE (CF libero e coerente dal builder
#       `dbops.fn_pgtap_cf_libero`), in transazione ANNULLATA; ogni rifiuto in
#       un SAVEPOINT. Opt-in `ZEROERP_TEST_DB_E2E=1` (acceso in CI).
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) SoggettiCfCoerenteDbTests.test_cognome_diverso_rifiutato_col_campo — E_CF_INCOERENTE_COGNOME, campo cognome
2) SoggettiCfCoerenteDbTests.test_sesso_diverso_rifiutato_col_campo — il sesso normalizzato
   (« f ») arriva al guard: E_CF_INCOERENTE_SESSO, campo sesso
3) SoggettiCfCoerenteDbTests.test_codice_coerente_accettato — il codice composto dai dati nasce
4) SoggettiCfCoerenteDbTests.test_referto_dal_db_col_campo — `valida_cf_piva` legge i motivi da
   `script.fn_check_codice_fiscale_coerente` (binding per nome e tipi): cognome e sesso che non
   tornano, due errori col codice e il campo; il codice coerente, nessuno
5) SoggettiCfCoerenteDbTests.test_genera_cf_dal_db — «Genera CF» calcola nel DB
   (`script.fn_codice_fiscale_calcolato`, 8-bis): il codice d'esempio di Mario Rossi nato a Roma, e il
   codice proposto e' coerente coi dati da cui nasce (il referto non ha errori)
6) SoggettiCfCoerenteDbTests.test_genera_cf_rifiuti_col_campo — il sesso X e il comune che manca:
   `E_CF_CALCOLO_*` col campo, e il luogo sulla chiave del corpo (`comune_nascita_id`, non la
   colonna `comune_id` che il DB nomina)
7) SoggettiCfCoerenteDbTests.test_luogo_diverso_sul_campo_del_form — V-1 (/verifica del 2026-12-09):
   il guard nomina `comune_id`, alla creazione e alla modifica il rifiuto accende `comune_nascita_id`
   (BB `campi_db_sul_corpo`), col codice e la classe del DB
"""
from __future__ import annotations

import unittest
from collections.abc import Callable
from typing import Any

from django.db import connection, transaction

from apps.core.services.error_translator import ErrorTranslator
from apps.core.tests.db_e2e import (
    apri_contesto_operatore,
    apri_transazione_annullata,
    cf_libero,
    richiedi_db_provvisto,
)


class SoggettiCfCoerenteDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto()

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        with connection.cursor() as cur:
            apri_contesto_operatore(cur)
            cur.execute(
                "SELECT id FROM config.tipi_soggetto_dettaglio WHERE codice_interno = 'PR'"
            )
            self.tipo_pr = cur.fetchone()[0]
            cur.execute("SELECT id FROM config.tipi_contatti ORDER BY id LIMIT 1")
            self.contatto = {
                "nominativo": "Coerenza CF", "tipo_contatto_id": cur.fetchone()[0],
                "email": "cf.coerente@test.invalid",
            }

    # Scopo: un privato col CF composto da (cognome, nome, sesso) del builder;
    #        `extra` sovrascrive i dati della persona per renderlo incoerente.
    def _privato(self, sesso_del_codice: str, **extra: Any) -> dict[str, Any]:
        return {
            "tipo_soggetto_dettaglio_id": self.tipo_pr,
            "cognome": "Coerente", "nome": "Codice", "sesso": sesso_del_codice,
            "codice_fiscale": cf_libero("Coerente", "Codice", sesso_del_codice),
            "contatto": dict(self.contatto),
            **extra,
        }

    # Scopo: il rifiuto atteso, tradotto come lo traduce il middleware.
    def _rifiuto(self, fn: Callable[[], Any], codice: str, campo: str) -> None:
        try:
            with transaction.atomic():
                fn()
        except Exception as exc:  # la strada e' cio' che si prova
            api = ErrorTranslator.to_api_error(exc)
            self.assertEqual(api.code, codice, f"{api.message} — {exc!r}")
            self.assertIn(campo, api.fields or (), f"campo {campo} non acceso")
            self.assertEqual(ErrorTranslator.get_http_status(api), 400)
            return
        self.fail(f"atteso {codice}, accettato")

    # 1. Il cognome scritto non e' quello del codice: lo rifiuta il guard.
    def test_cognome_diverso_rifiutato_col_campo(self):
        from apps.anagrafiche.services.soggetti_service import SoggettiService

        payload = self._privato("M", cognome="Diverso")
        self._rifiuto(
            lambda: SoggettiService().create_soggetto(payload),
            "E_CF_INCOERENTE_COGNOME", "cognome",
        )

    # 2. Un codice maschile con « f »: il service normalizza il sesso e il
    #    guard lo confronta. Il caso che la copia Python saltava in silenzio
    #    prima del 2026-10 (rileggeva il sesso grezzo).
    def test_sesso_diverso_rifiutato_col_campo(self):
        from apps.anagrafiche.services.soggetti_service import SoggettiService

        payload = self._privato("M", sesso=" f ")
        self._rifiuto(
            lambda: SoggettiService().create_soggetto(payload),
            "E_CF_INCOERENTE_SESSO", "sesso",
        )

    # 3. Il codice composto dai dati della persona nasce.
    def test_codice_coerente_accettato(self):
        from apps.anagrafiche.services.soggetti_service import SoggettiService

        creato = SoggettiService().create_soggetto(self._privato("F"))
        with connection.cursor() as cur:
            cur.execute("SELECT sesso FROM anagrafiche.soggetti WHERE id = %s", [creato["id"]])
            self.assertEqual(cur.fetchone()[0], "F")

    # 4. Il referto del blur: la stessa regola, senza sollevare. Il binding
    #    della chiamata (tipi `date`, `char(1)`, `int`) lo vede solo il DB vero.
    def test_referto_dal_db_col_campo(self):
        from apps.anagrafiche.services.soggetti_service import SoggettiService

        cf = cf_libero("Coerente", "Codice", "M")
        referto = SoggettiService().valida_cf_piva({
            "codice_fiscale": cf.lower(), "cognome": "Diverso", "nome": "Codice", "sesso": "f",
        })
        self.assertEqual(
            [(e["codice"], e["campo"], e["field"]) for e in referto["errors"]],
            [("E_CF_INCOERENTE_COGNOME", "cognome", "codice_fiscale"),
             ("E_CF_INCOERENTE_SESSO", "sesso", "codice_fiscale")],
        )
        self.assertTrue(all(e["message"] for e in referto["errors"]))

        coerente = SoggettiService().valida_cf_piva({
            "codice_fiscale": cf, "cognome": "Coerente", "nome": "Codice", "sesso": "M",
            "data_nascita": None, "comune_nascita_id": None,
        })
        self.assertEqual(coerente["errors"], [])

    # Scopo: l'id di Roma (codice catastale H501, dal seed dei comuni).
    def _roma(self) -> int:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT id FROM config.comuni WHERE extra_country ->> 'codice_catastale' = 'H501'"
            )
            riga = cur.fetchone()
        self.assertIsNotNone(riga, "Roma (H501) non e' nel catalogo dei comuni")
        return int(riga[0])

    # 5. Il calcolo dal DB: il binding per nome e tipi lo vede solo il DB vero.
    #    Il letterale atteso e' calcolato fuori dal DB (lo stesso del pgTAP
    #    `script/test-codice-fiscale-calcolato-v1`).
    def test_genera_cf_dal_db(self):
        from apps.anagrafiche.services.soggetti_service import SoggettiService

        persona = {
            "cognome": " Rossi ", "nome": "Mario", "sesso": " m ",
            "data_nascita": "1980-01-01", "comune_nascita_id": self._roma(),
        }
        cf = SoggettiService().genera_cf(persona)["codice_fiscale"]
        self.assertEqual(cf, "RSSMRA80A01H501U")
        referto = SoggettiService().valida_cf_piva({**persona, "codice_fiscale": cf})
        self.assertEqual(
            [e["codice"] for e in referto["errors"] if e["codice"].startswith("E_CF_INCOERENTE")], [])

    # 6. I rifiuti del calcolo, col campo del form.
    def test_genera_cf_rifiuti_col_campo(self):
        from apps.anagrafiche.services.soggetti_service import SoggettiService

        persona = {
            "cognome": "Rossi", "nome": "Mario", "sesso": "M",
            "data_nascita": "1980-01-01", "comune_nascita_id": self._roma(),
        }
        self._rifiuto(
            lambda: SoggettiService().genera_cf({**persona, "sesso": "X"}),
            "E_CF_CALCOLO_SESSO_NON_VALIDO", "sesso",
        )
        self._rifiuto(
            lambda: SoggettiService().genera_cf({**persona, "comune_nascita_id": None}),
            "E_CF_CALCOLO_COMUNE_MANCANTE", "comune_nascita_id",
        )

    # Scopo: un comune diverso da Roma (il luogo che il builder mette nel
    #        codice quando il soggetto non ha comune).
    def _non_roma(self) -> int:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT id FROM config.comuni WHERE extra_country ->> 'codice_catastale' <> 'H501'"
                " ORDER BY id LIMIT 1"
            )
            riga = cur.fetchone()
        self.assertIsNotNone(riga, "nessun comune diverso da Roma nel catalogo")
        return int(riga[0])

    # 7. Il luogo che non torna: il guard nomina la colonna, il form la chiave.
    def test_luogo_diverso_sul_campo_del_form(self):
        from apps.anagrafiche.services.soggetti_service import SoggettiService

        altrove = self._non_roma()
        self._rifiuto(
            lambda: SoggettiService().create_soggetto(self._privato("M", comune_nascita_id=altrove)),
            "E_CF_INCOERENTE_LUOGO_NASCITA", "comune_nascita_id",
        )
        creato = SoggettiService().create_soggetto(self._privato("M"))
        self._rifiuto(
            lambda: SoggettiService().update_soggetto(creato["id"], {"comune_nascita_id": altrove}),
            "E_CF_INCOERENTE_LUOGO_NASCITA", "comune_nascita_id",
        )
