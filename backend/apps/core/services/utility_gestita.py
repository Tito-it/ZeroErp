# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: «Un'azienda tratta solo le utility che gestisce», lato Python: i nomi
#        delle sette FK composte `*_utility_gestita` (verso
#        anagrafiche.emittenti_fiscali_utilities (emittente_soggetto_ruolo_id,
#        utility_id)) e la voce che ne traduce il rifiuto lato FIGLIO in
#        `E_UTILITY_NON_GESTITA`, col campo `utility_id`.
# Note: ⭐ Il giudice e' la FK, non questo modulo (D-U-12 di
#       brief-db-utility-gestite-dall-emittente): il codice NON lo solleva
#       nessuna funzione DB, lo produce questa traduzione del 23503 per nome
#       del vincolo (D-BE-1, §12.6 e §13.4 del brief, ok Tid 2026-11-29).
#       ⚠️ Le FK sono DIFFERITE: il rifiuto arriva al COMMIT. Fuori da un
#       `transaction.atomic()` (autocommit, api.md §Atomicita') arriva alla
#       fine dell'istruzione; dentro, all'uscita del blocco: la traduzione deve
#       avvolgere il blocco intero, non la sola istruzione.
# ------------------------------------------------------------

from __future__ import annotations

from collections.abc import Iterator
from contextlib import contextmanager
from typing import Any

from django.db import IntegrityError

from apps.core.services.error_manager import ErrorManager
from apps.core.services.error_messages_fallback import USER_MESSAGE_FALLBACK
from apps.core.services.payload_helpers import vincolo_violato
from apps.core.services.service_errors import ServiceError

E_UTILITY_NON_GESTITA = "E_UTILITY_NON_GESTITA"

# ⭐ I sette nomi, in UNA sede (regola del 2): li leggono le mappe dei figli
#    (questa voce), la mappa del lato PADRE (la riga dell'azienda cancellata
#    mentre e' usata, `emittenti_fiscali_service`) e la pipeline di
#    fatturazione. Un vincolo rinominato a DB si corregge qui.
VINCOLI_UTILITY_GESTITA: tuple[str, ...] = (
    "fk_emittenti_fiscali_ba_utility_gestita",
    "fk_categorie_clienti_listini_utility_gestita",
    "fk_listini_utility_gestita",
    "fk_commesse_utility_gestita",
    "fk_fatture_utility_gestita",
    "fk_registri_fatturazione_utility_gestita",
    "fk_fatturazione_lotti_utility_gestita",
)

# Voce `(codice, messaggio, campo)` per le mappe `fk_constraints` di
# `map_integrity_error` / `translate_db_errors`. Il messaggio e' quello a
# catalogo del codice (`USER_MESSAGE_FALLBACK`), non una frase scritta qui.
# ⚠️ Il campo e' `utility_id`: la scelta che l'operatore corregge (cambiare
#    utility, o farla attivare all'azienda).
FK_UTILITY_NON_GESTITA: tuple[str, str, str] = (
    E_UTILITY_NON_GESTITA,
    USER_MESSAGE_FALLBACK[E_UTILITY_NON_GESTITA],
    "utility_id",
)


# Scopo: le voci della mappa `fk_constraints` di un service figlio, per i
#        vincoli della SUA tabella. Un nome che non e' fra i sette e' un errore
#        di programmazione (ValueError all'import), non una voce che non
#        scatterebbe mai.
def voci_utility_non_gestita(*vincoli: str) -> dict[str, tuple[str, str, str]]:
    ignoti = [v for v in vincoli if v not in VINCOLI_UTILITY_GESTITA]
    if ignoti or not vincoli:
        raise ValueError(f"vincoli_utility_gestita_ignoti: {ignoti or 'nessuno'}")
    return dict.fromkeys(vincoli, FK_UTILITY_NON_GESTITA)


# Scopo: il `ServiceError` di `E_UTILITY_NON_GESTITA` se `exc` e' il rifiuto di
#        una delle sette FK, altrimenti None. Per chi NON traduce con una mappa
#        (la pipeline di fatturazione, che decide da se' cosa fare di un errore
#        non riconosciuto).
def errore_utility_non_gestita(
    exc: BaseException,
    *,
    context: dict[str, Any] | None = None,
    function_name: str = "django_service",
) -> ServiceError | None:
    if not isinstance(exc, IntegrityError):
        return None
    if vincolo_violato(exc, VINCOLI_UTILITY_GESTITA) is None:
        return None
    codice, messaggio, campo = FK_UTILITY_NON_GESTITA
    try:
        ErrorManager.raise_error(
            code=codice,
            message=messaggio,
            detail=str(exc),
            context={**(context or {}), "field": campo},
            function_name=function_name,
            cause=exc,
        )
    except ServiceError as errore:
        return errore
    # Irraggiungibile: `raise_error` solleva sempre.
    return None


# Scopo: il blocco di scrittura il cui 23503 su una delle sette FK esce come
#        `E_UTILITY_NON_GESTITA`; ogni altro `IntegrityError` passa intatto, a
#        chi lo traduce dopo (o al middleware). Per i chiamanti la cui mappa
#        non e' di FK (`create_with_constraint_mapping`, di soli UNIQUE).
# ⚠️ Dentro un `transaction.atomic()` il `with` va messo FUORI dal blocco: il
#    rifiuto della FK differita arriva al COMMIT, cioe' all'uscita dell'atomic.
@contextmanager
def utility_gestita_tradotta(
    *,
    context: dict[str, Any] | None = None,
    function_name: str = "django_service",
) -> Iterator[None]:
    try:
        yield
    except IntegrityError as exc:
        errore = errore_utility_non_gestita(exc, context=context, function_name=function_name)
        if errore is None:
            raise
        raise errore from exc
