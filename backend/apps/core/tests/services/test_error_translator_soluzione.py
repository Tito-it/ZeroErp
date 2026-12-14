# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: LA SOLUZIONE nell'envelope d'errore — `hint`, cioe' l'unica frase che
#        dice all'operatore *cosa fare adesso*.
#
#        PERCHE' ESISTE, ed e' il gemello esatto di `test_error_translator_campi`.
#        Il team DB scrive la `soluzione` a catalogo per ogni codice;
#        `script.fn_log_and_raise_error` la consegna nel canale `HINT`
#        dell'eccezione; `diagnostica_db` la legge; i cinque punti di traduzione
#        la trasportano. Dal 2026-09-09 il frontend la RENDE, sotto il messaggio
#        — e da quel momento questi test smettono di presidiare un contratto e
#        cominciano a presidiare una cosa che si vede.
#
#        ⚠️ LA DECISIONE CHE QUESTI TEST TENGONO FERMA e' la sola riga
#        `hint=None if is_generic_code(...) else api_error.hint` di
#        `_apply_policy`: su `E_DATABASE` ed `E_GENERICO`, i ripieghi generici,
#        il canale `HINT` non porta la soluzione di nessun catalogo — porta cio'
#        che PostgreSQL scrive per lo sviluppatore, in inglese.
#
#        ⚠️ E la regola NON e' quella del mascheramento, che dal 2026-12-14
#        (R-D-3) guarda la classe `TECNICO`: su un codice di classe `TECNICO`
#        **registrato a catalogo** il `detail` e' mascherato ma la soluzione
#        esce. Un gesto su un 500 non c'e'; una frase che dice «segnala al
#        supporto» si'. Il mascheramento lo presidia
#        `apps/core/tests/api/test_errore_tecnico_per_classe.py`.
#
#        Gira SENZA database.
# ------------------------------------------------------------

"""Indice test previsti.

 1) test_la_soluzione_arriva_nellenvelope
 2) test_senza_soluzione_la_chiave_non_esce           (assenza = chiave assente)
 3) test_la_soluzione_sopravvive_alla_policy          <- il punto dove si perde
 4) test_la_soluzione_del_database_arriva_dal_canale_hint
 5) test_su_un_ripiego_generico_la_soluzione_non_esce <- la decisione, sopra
 6) test_su_un_tecnico_a_catalogo_la_soluzione_esce   <- il verso opposto del 5,
    con la PREMESSA sul catalogo asserita invece che assunta
 7) test_il_messaggio_del_tecnico_resta_quello_della_policy
 8) test_fuori_da_p0001_l_hint_di_postgres_non_esce   <- il codice di DOMINIO
    di ripiego non lo copre piu' `is_generic_code` (2026-12-14)
 9) test_translate_db_errors_non_porta_l_hint_di_postgres <- 46 punti di chiamata
10) test_su_p0001_senza_codice_strutturato_l_hint_esce <- il verso opposto
"""

from __future__ import annotations

import json
from unittest import TestCase

from apps.core.api.error_responses import exception_to_error_response
from apps.core.services.error_manager import ErrorManager
from apps.core.services.error_policies import ErrorPolicyRegistry
from apps.core.services.error_translator import ErrorTranslator
from apps.core.services.payload_helpers import translate_db_errors
from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_error_fakes import make_db_error

# Un codice registrato e non tecnico: il messaggio resta quello del service e
# l'envelope non viene sanitizzato.
_CODICE = "E_CORE_VALIDATION"

# La soluzione com'e' scritta a catalogo: un'ISTRUZIONE, non una spiegazione.
_SOLUZIONE = "Numerare prima i documenti che questo rettifica, poi ripetere."


class SoluzioneNellEnvelopeTest(TestCase):
    """Il caso dritto: la frase esce, e quando non c'e' non lascia una chiave."""

    # Scopo: Verifica il caso `test_la_soluzione_arriva_nellenvelope`.
    def test_la_soluzione_arriva_nellenvelope(self):
        exc = ServiceError(code=_CODICE, message="Non numerabile.", hint=_SOLUZIONE)
        payload = json.loads(exception_to_error_response(exc).content)
        self.assertEqual(payload["error"]["hint"], _SOLUZIONE)

    # Scopo: ⚠️ L'assenza si esprime TOGLIENDO la chiave, non mandandola vuota:
    #        una chiave presente e vuota dice «guardami», e chi la riceve deve
    #        interrogarla prima di usarla. Stessa disciplina di `targets`.
    def test_senza_soluzione_la_chiave_non_esce(self):
        exc = ServiceError(code=_CODICE, message="Non numerabile.")
        payload = json.loads(exception_to_error_response(exc).content)
        self.assertNotIn("hint", payload["error"])

    # Scopo: ⭐ IL PUNTO IN CUI SI PERDE. `_apply_policy` costruisce un `ApiError`
    #        NUOVO: cio' che non viene ricopiato li' sparisce, senza errori e
    #        senza test rossi. E' il difetto che `fields` ha gia' pagato una
    #        volta (§12 del piano) — qui e' presidiato prima.
    def test_la_soluzione_sopravvive_alla_policy(self):
        exc = ServiceError(code=_CODICE, message="x", hint=_SOLUZIONE)
        self.assertEqual(ErrorTranslator.to_api_error(exc).hint, _SOLUZIONE)

    # Scopo: ⭐ La strada VERA: la soluzione nasce nel canale `HINT` che
    #        `script.fn_log_and_raise_error` scrive, non in un parametro Python.
    #        Un test che la costruisse solo a mano proverebbe il trasporto e non
    #        la LETTURA.
    def test_la_soluzione_del_database_arriva_dal_canale_hint(self):
        exc = make_db_error(
            "Non si puo' numerare il documento.",
            codice="E_FATTURA_RETTIFICATA_SENZA_NUMERO",
            hint=_SOLUZIONE,
        )
        self.assertEqual(ErrorTranslator.to_api_error(exc).hint, _SOLUZIONE)


class SoluzioneSuErroreTecnicoTest(TestCase):
    """La decisione: su quali codici la frase NON esce, e su quali si'."""

    # Scopo: ⛔ I ripieghi generici di `is_generic_code`. Li' il canale `HINT`
    #        non porta una soluzione a catalogo: porta il testo che PostgreSQL
    #        (o il runtime) ha scritto per lo sviluppatore. Mostrarlo a video
    #        vorrebbe dire dare all'operatore un'istruzione in inglese su un
    #        oggetto che non conosce — un dato falso al posto di un dato mancante.
    def test_su_un_ripiego_generico_la_soluzione_non_esce(self):
        for codice in ("E_DATABASE", "E_GENERICO"):
            with self.subTest(codice=codice):
                exc = ServiceError(
                    code=codice,
                    message="rotto",
                    hint="Perhaps you meant to reference the column \"t.numero\".",
                )
                self.assertIsNone(ErrorTranslator.to_api_error(exc).hint)

    # Scopo: ⚠️ IL VERSO OPPOSTO, o il test sopra passerebbe anche se la
    #        soluzione non uscisse MAI. E qui la regola DIVERGE da quella del
    #        bersaglio: `E_ALLEGATO_INSERT` e' di classe `TECNICO` (500) e il
    #        bersaglio non esce — la soluzione si', perche' e' scritta a catalogo
    #        per quel codice ed e' l'unica cosa che chi legge un 500 puo' fare.
    #
    #        ⛔ LA PREMESSA SI ASSERISCE, non si assume. Il caso vive su una
    #        proprieta' del CATALOGO — «questo codice e' di classe TECNICO» — e
    #        il catalogo lo scrive il team DB. Il giorno in cui quel codice cambiasse classe, senza le due
    #        righe qui sotto il test resterebbe **verde smettendo di provare il
    #        caso**: e' la forma del «verde per sottrazione» che `AGENTS.md`
    #        insegue, e costa due asserzioni.
    def test_su_un_tecnico_a_catalogo_la_soluzione_esce(self):
        self.assertEqual(
            ErrorPolicyRegistry.classe_di("E_ALLEGATO_INSERT"),
            "TECNICO",
            "il caso di questo test e' un codice di CLASSE tecnica: se il"
            " catalogo e' cambiato, va scelto un altro codice — non tolta"
            " l'asserzione",
        )
        self.assertTrue(
            ErrorTranslator.is_technical_code("E_ALLEGATO_INSERT")
            and not ErrorTranslator.is_generic_code("E_ALLEGATO_INSERT"),
            "e che sia tecnico ma NON un ripiego generico: e' l'intera"
            " differenza fra le due regole",
        )
        exc = ServiceError(
            code="E_ALLEGATO_INSERT",
            message="rotto",
            hint="Segnalare al supporto citando il request_id.",
        )
        errore = ErrorTranslator.to_api_error(exc)
        self.assertEqual(errore.hint, "Segnalare al supporto citando il request_id.")
        # ⚠️ E il gemello resta com'era: due regole diverse sullo stesso codice.
        self.assertIsNone(errore.targets)

    # Scopo: ⚠️ Sul ripiego generico il messaggio a video NON e' piu' quello
    #        dell'errore — lo sostituisce la policy, perche' e' TECNICO.
    def test_il_messaggio_del_tecnico_resta_quello_della_policy(self):
        exc = ServiceError(code="E_DATABASE", message="ERROR: column t.x does not exist")
        errore = ErrorTranslator.to_api_error(exc)
        # ⚠️ Uguale a quello della policy, non «diverso dall'originale»: un
        #    `assertNotIn` passerebbe anche se il messaggio diventasse una
        #    stringa vuota, cioe' proprio il modo in cui questo test smetterebbe
        #    di dire qualcosa.
        self.assertEqual(
            errore.message, ErrorPolicyRegistry.resolve("E_DATABASE").user_message
        )
        self.assertNotIn("column t.x", errore.message)


# L'hint che PostgreSQL scrive per lo SVILUPPATORE, su un errore suo (42703).
_HINT_DI_POSTGRES = 'Perhaps you meant to reference the column "t.codice".'


class HintSoloSuP0001Test(TestCase):
    """⛔ Il canale `HINT` porta la soluzione del catalogo solo su `P0001`.

    Fuori da `P0001` lo scrive PostgreSQL per lo sviluppatore. Finche' l'errore
    arrivava come `E_DATABASE` lo fermava `_apply_policy`; tradotto in un codice
    di DOMINIO (marker, `fallback_code`, `map_integrity_error`) passava a video.
    Il guard sta nel BB `diagnostica_db`, che leggono tutti i punti di traduzione.
    """

    # Scopo: ⭐ Il caso segnalato: errore PG senza codice di dominio, tradotto
    #        nel `fallback_code` del chiamante, che non e' un ripiego generico.
    def test_fuori_da_p0001_l_hint_di_postgres_non_esce(self):
        self.assertFalse(ErrorTranslator.is_generic_code(_CODICE))
        exc = make_db_error(
            'column t.codic does not exist',
            sqlstate="42703",
            hint=_HINT_DI_POSTGRES,
        )
        with self.assertRaises(ServiceError) as cm:
            ErrorManager.raise_from_database_error(
                exc,
                known_markers=(),
                fallback_code=_CODICE,
                message="Salvataggio non riuscito.",
                log_to_db=False,
            )
        self.assertEqual(cm.exception.code, _CODICE)
        self.assertIsNone(cm.exception.hint)
        payload = json.loads(exception_to_error_response(cm.exception).content)
        self.assertNotIn("hint", payload["error"])

    # Scopo: Lo stesso dal context manager dei service: un `DatabaseError` che
    #        non e' un `IntegrityError` prende il `fallback_code` del dominio.
    #        (`map_integrity_error`, il ramo 23xxx, l'hint non lo trasporta.)
    def test_translate_db_errors_non_porta_l_hint_di_postgres(self):
        exc = make_db_error(
            "column t.codic does not exist", sqlstate="42703", hint=_HINT_DI_POSTGRES,
        )
        with self.assertRaises(ServiceError) as cm:
            with translate_db_errors(
                context={}, fallback_code=_CODICE, fallback_message="Salvataggio non riuscito.",
            ):
                raise exc
        self.assertEqual(cm.exception.code, _CODICE)
        self.assertIsNone(cm.exception.hint)

    # Scopo: ⚠️ Il verso opposto, o il test 8 passerebbe anche togliendo l'hint
    #        sempre: un `RAISE` diretto su `P0001`, senza codice strutturato,
    #        porta una frase scritta dal team DB, e quella esce.
    def test_su_p0001_senza_codice_strutturato_l_hint_esce(self):
        exc = make_db_error("E_CORE_VALIDATION: dato non valido", hint=_SOLUZIONE)
        with self.assertRaises(ServiceError) as cm:
            ErrorManager.raise_from_database_error(
                exc,
                known_markers=(),
                fallback_code=_CODICE,
                message="Salvataggio non riuscito.",
                log_to_db=False,
            )
        self.assertEqual(cm.exception.hint, _SOLUZIONE)
