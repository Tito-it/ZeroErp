# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Un lavoro che parte quando la risposta e' gia' al client: il tempo
#        della richiesta non dice che cosa ha trovato (B-6 di
#        brief-be-fe-db-verifica-sicurezza-2026-12, il reset password).
#
# ⭐ Il server chiama `close()` sulla risposta dopo averne spedito il corpo
#    (contratto WSGI): il lavoro gira li', nello stesso worker.
# ⛔ Non e' una coda: se il worker muore in mezzo il lavoro e' perso, e il suo
#    errore va solo nel log. Vale per cio' che chi ha chiesto puo' richiedere
#    di nuovo; il resto passa da `coda_lavori`.
# ⚠️ Il lavoro gira FUORI dalla richiesta: nessuna transazione aperta, nessun
#    contesto della richiesta tranne il `request_id`, rimesso per i log. Cio'
#    che gli serve della richiesta si legge prima e gli si passa.
# ------------------------------------------------------------

from __future__ import annotations

import logging
from collections.abc import Callable

from django.http import HttpResponseBase

from apps.core.services.request_context import (
    clear_request_context,
    get_request_id,
    set_request_context,
)

logger = logging.getLogger(__name__)


# Scopo: Aggancia `lavoro` alla chiusura di `risposta`; gira una volta sola.
def dopo_la_risposta(risposta: HttpResponseBase, lavoro: Callable[[], None]) -> None:
    request_id = get_request_id()
    chiudi = risposta.close
    da_fare = [lavoro]

    # ⭐ Prima il lavoro e poi la chiusura vera: quella manda
    #    `request_finished`, che lascia andare la connessione al database.
    def _chiudi() -> None:
        try:
            if da_fare:
                set_request_context(request_id=request_id, idempotency_key=None)
                da_fare.pop()()
        except Exception:
            logger.exception("dopo_la_risposta.fallito request_id=%s", request_id)
        finally:
            clear_request_context()
            chiudi()

    setattr(risposta, "close", _chiudi)  # noqa: B010 — assegnato col punto, mypy rifiuta la sostituzione di un metodo
