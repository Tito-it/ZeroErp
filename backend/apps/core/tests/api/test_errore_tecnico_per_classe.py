# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Che cosa il client vede di un errore TECNICO, deciso dalla CLASSE del
#        catalogo (`config.codici_errore.classe`) e non da un elenco di codici.
#
# ⭐ Il difetto che pinna (R-D-3 di brief-db-codici-errore-doppioni-e-orfani,
#    D-5 di Tid, 2026-12-14): `ErrorTranslator.is_technical_code` era un insieme
#    scritto a mano di tre codici. Un codice di classe `TECNICO` fuori dai tre
#    (per esempio `E_UI_EXPORT_FAILED`) usciva col `detail` grezzo al client e
#    con un warning senza stack nel log.
# ⚠️ Due regole, un test per ramo:
#    · per classe `TECNICO`: `detail` mascherato dietro il request_id, `message`
#      dal ripiego, log ERROR con lo stack;
#    · per i soli ripieghi generici (`E_DATABASE`, `E_DATABASE_RETRYABLE`,
#      `E_GENERICO`): il testo e' di PostgreSQL, quindi `message`, `detail` e
#      `hint` non escono (D-6, 2026-12-14). Il presidio dell'`hint` resta
#      `test_error_translator_soluzione`.
# ⛔ Le premesse sul catalogo si ASSERISCONO: il catalogo lo scrive il team DB,
#    e un codice che cambiasse classe lascerebbe il test verde senza provare
#    piu' il caso.
#
# Gira SENZA database.
# ------------------------------------------------------------

"""Indice test eseguiti:
 1) test_un_tecnico_di_catalogo_non_mostra_il_dettaglio — fuori dai vecchi tre
 2) test_un_tecnico_di_catalogo_prende_il_messaggio_del_ripiego
 3) test_un_tecnico_di_catalogo_va_nel_log_con_lo_stack
 4) test_un_codice_non_tecnico_mostra_il_dettaglio — il verso opposto
 5) test_un_codice_non_tecnico_va_nel_log_come_warning
 6) test_database_e_pipeline_sono_tecnici — la premessa di R-D sul catalogo
 7) test_un_codice_non_registrato_non_e_tecnico
 8) test_il_conflitto_ritentabile_non_mostra_il_testo_di_postgres — D-6
 9) test_il_conflitto_ritentabile_resta_un_409_da_warning — D-6, il verso opposto
10) test_il_testo_di_un_vincolo_violato_resta_nel_log — B-10
11) test_un_type_error_e_un_guasto_non_un_dato_errato — B-10
"""

from __future__ import annotations

import json

from django.db import IntegrityError
from django.test import SimpleTestCase, override_settings

from apps.core.api.error_responses import exception_to_error_response
from apps.core.services.error_policies import ErrorPolicyRegistry
from apps.core.services.error_translator import ErrorTranslator
from apps.core.services.request_context import (
    clear_request_context,
    set_request_context,
)
from apps.core.services.service_errors import ServiceError

# Un codice di classe TECNICO che non e' mai stato fra i tre scritti a mano.
_TECNICO = "E_UI_EXPORT_FAILED"
# Un codice registrato e non tecnico.
_NON_TECNICO = "E_CORE_VALIDATION"

_REQUEST_ID = "req-test-tecnico"
_DETTAGLIO = "RuntimeError: cella non serializzabile"


# ⚠️ Il comportamento di produzione: con `API_EXPOSE_TECHNICAL_DETAILS` acceso
#    (debug) il dettaglio esce apposta, in `technical_message`.
@override_settings(API_EXPOSE_TECHNICAL_DETAILS=False)
class ErroreTecnicoPerClasseTest(SimpleTestCase):

    # Scopo: Il request_id che il dettaglio mascherato cita.
    def setUp(self) -> None:
        set_request_context(request_id=_REQUEST_ID, idempotency_key=None)
        self.addCleanup(clear_request_context)

    # Scopo: La premessa del caso: classe TECNICO e non un ripiego generico.
    def _premessa_tecnico(self) -> None:
        self.assertEqual(
            ErrorPolicyRegistry.classe_di(_TECNICO), "TECNICO",
            "il caso e' un codice di CLASSE tecnica: se il catalogo e' cambiato,"
            " va scelto un altro codice, non tolta l'asserzione",
        )
        self.assertFalse(ErrorTranslator.is_generic_code(_TECNICO))

    def _errore(self, code: str, *, cause: Exception | None = None) -> ServiceError:
        exc = ServiceError(code=code, message="frase del service", detail=_DETTAGLIO)
        if cause is not None:
            exc.__cause__ = cause
        return exc

    # Scopo: ⭐ Il cuore di R-D-3: il dettaglio di un TECNICO di catalogo non
    #        arriva al client, che riceve il request_id da citare.
    def test_un_tecnico_di_catalogo_non_mostra_il_dettaglio(self) -> None:
        self._premessa_tecnico()
        body = json.loads(exception_to_error_response(self._errore(_TECNICO)).content)
        self.assertNotIn("cella non serializzabile", json.dumps(body))
        self.assertIn(_REQUEST_ID, body["error"]["detail"])

    # Scopo: Il messaggio a video e' quello del ripiego del catalogo, senza
    #        segnaposto, non la frase di chi ha sollevato.
    def test_un_tecnico_di_catalogo_prende_il_messaggio_del_ripiego(self) -> None:
        self._premessa_tecnico()
        errore = ErrorTranslator.to_api_error(self._errore(_TECNICO))
        self.assertEqual(errore.message, ErrorPolicyRegistry.resolve(_TECNICO).user_message)

    # Scopo: Il dettaglio va nel log, ERROR e con lo stack: la causa entra
    #        nella catena dell'eccezione registrata.
    def test_un_tecnico_di_catalogo_va_nel_log_con_lo_stack(self) -> None:
        self._premessa_tecnico()
        guasto = RuntimeError("cella non serializzabile")
        with self.assertLogs("api.exception", level="WARNING") as log:
            exception_to_error_response(self._errore(_TECNICO, cause=guasto))
        (record,) = log.records
        self.assertEqual(record.levelname, "ERROR")
        self.assertIsNotNone(record.exc_info)
        self.assertIs(record.exc_info[1].__cause__, guasto)

    # Scopo: ⚠️ Il verso opposto, o i test sopra passerebbero anche se si
    #        mascherasse tutto.
    def test_un_codice_non_tecnico_mostra_il_dettaglio(self) -> None:
        self.assertNotEqual(ErrorPolicyRegistry.classe_di(_NON_TECNICO), "TECNICO")
        body = json.loads(exception_to_error_response(self._errore(_NON_TECNICO)).content)
        self.assertEqual(body["error"]["detail"], _DETTAGLIO)
        self.assertEqual(body["error"]["message"], "frase del service")

    # Scopo: Un rifiuto di dominio non e' un guasto: warning, senza stack.
    def test_un_codice_non_tecnico_va_nel_log_come_warning(self) -> None:
        with self.assertLogs("api.exception", level="WARNING") as log:
            exception_to_error_response(self._errore(_NON_TECNICO))
        (record,) = log.records
        self.assertEqual(record.levelname, "WARNING")
        self.assertIsNone(record.exc_info)

    # Scopo: La premessa di R-D lato DB (R-D-1): i due ripieghi che prima
    #        stavano nell'elenco a mano sono TECNICO a catalogo, quindi restano
    #        mascherati. Se il catalogo tornasse indietro, il testo SQL di
    #        `E_DATABASE` arriverebbe al client: e' questo test a dirlo.
    def test_database_e_pipeline_sono_tecnici(self) -> None:
        for codice in ("E_DATABASE", "E_PIPELINE", "E_GENERICO"):
            with self.subTest(codice=codice):
                self.assertTrue(ErrorTranslator.is_technical_code(codice))
                self.assertEqual(ErrorPolicyRegistry.resolve(codice).http_status, 500)

    # Scopo: Un E_* appena seminato e non ancora rigenerato ripiega a 400 col
    #        messaggio del DB (`ErrorPolicyRegistry.resolve`): non e' tecnico.
    def test_un_codice_non_registrato_non_e_tecnico(self) -> None:
        self.assertIsNone(ErrorPolicyRegistry.classe_di("E_CODICE_INVENTATO_PER_TEST"))
        self.assertFalse(ErrorTranslator.is_technical_code("E_CODICE_INVENTATO_PER_TEST"))

    # Scopo: ⭐ D-6: `E_DATABASE_RETRYABLE` e' un ripiego generico, il suo testo
    #        e' quello grezzo di PostgreSQL. A video la frase del ripiego, il
    #        rimando al request_id, nessun suggerimento.
    def test_il_conflitto_ritentabile_non_mostra_il_testo_di_postgres(self) -> None:
        codice = "E_DATABASE_RETRYABLE"
        self.assertTrue(ErrorTranslator.is_generic_code(codice))
        exc = ServiceError(
            code=codice,
            message="could not serialize access due to concurrent update",
            detail="could not serialize access due to concurrent update",
            hint="The transaction might succeed if retried.",
            retryable=True,
        )
        body = json.loads(exception_to_error_response(exc).content)
        self.assertNotIn("serialize", json.dumps(body))
        self.assertEqual(body["error"]["message"], ErrorPolicyRegistry.resolve(codice).user_message)
        self.assertIn(_REQUEST_ID, body["error"]["detail"])
        self.assertNotIn("hint", body["error"])
        self.assertTrue(body["error"]["retryable"])

    # Scopo: ⚠️ Il testo si nasconde, la classe no: resta un 409 ritentabile,
    #        e nel log un warning senza stack, non un guasto.
    def test_il_conflitto_ritentabile_resta_un_409_da_warning(self) -> None:
        codice = "E_DATABASE_RETRYABLE"
        self.assertEqual(ErrorPolicyRegistry.classe_di(codice), "CONFLITTO_STATO")
        self.assertFalse(ErrorTranslator.is_technical_code(codice))
        exc = ServiceError(code=codice, message="x", retryable=True)
        with self.assertLogs("api.exception", level="WARNING") as log:
            response = exception_to_error_response(exc)
        self.assertEqual(response.status_code, 409)
        (record,) = log.records
        self.assertEqual(record.levelname, "WARNING")

    # Scopo: Chi traduce una violazione di vincolo passa il testo di PostgreSQL
    #        come `detail`: nomina tabelle e valori di altre righe. Al client
    #        restano codice, frase e campo; il testo va nel log.
    def test_il_testo_di_un_vincolo_violato_resta_nel_log(self) -> None:
        testo = 'duplicate key value violates unique constraint "uq_x" DETAIL: Key (codice)=(ACME) already exists.'
        causa = IntegrityError(testo)
        exc = ServiceError(
            code=_NON_TECNICO, message="Codice gia' usato.", detail=testo, context={"field": "codice"},
        )
        exc.__cause__ = causa
        with self.assertLogs("api.exception", level="WARNING") as log:
            errore = json.loads(exception_to_error_response(exc).content)["error"]
        self.assertNotIn("detail", errore)
        self.assertEqual((errore["message"], errore["fields"]), ("Codice gia' usato.", ["codice"]))
        self.assertIn(testo, log.records[0].getMessage())
        # Un `detail` scritto dal service resta, anche con la stessa causa.
        exc.detail = _DETTAGLIO
        self.assertEqual(ErrorTranslator.to_api_error(exc).detail, _DETTAGLIO)

    # Scopo: Un `TypeError` e' un errore del codice: 500 senza il suo testo, non
    #        un 400 che da' la colpa al client.
    def test_un_type_error_e_un_guasto_non_un_dato_errato(self) -> None:
        exc = TypeError("f() got an unexpected keyword argument 'x'")
        response = exception_to_error_response(exc)
        self.assertEqual(response.status_code, 500)
        self.assertEqual(json.loads(response.content)["error"]["code"], "E_GENERICO")
        self.assertNotIn("unexpected keyword", response.content.decode())
