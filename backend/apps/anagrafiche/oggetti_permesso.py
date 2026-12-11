# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: I sotto-oggetti di soggetto e ruolo nel catalogo dei permessi
#        (`config.area_model_overrides`), per chi ne chiede il livello da una
#        rotta che e' del padre: le nascite (`<metodo>_figli_scritti`) e le
#        letture che li restituiscono (brief-db-be-fe-permessi-sotto-oggetti).
# Note: `indirizzo` copre le due tabelle di indirizzi, del soggetto e del ruolo
#       (D-SO-5). ⛔ Non e' lo stradario (`indirizzi_dettaglio`), che resta
#       sotto la sola area. Le rotte del figlio dichiarano `model_permission`
#       letterale, come tutte le altre.
# ------------------------------------------------------------

from __future__ import annotations

from typing import Final

from apps.core.services.permissions_resolver import Oggetto

OGGETTO_INDIRIZZO: Final[Oggetto] = ("anagrafiche", "indirizzo")
OGGETTO_CONTATTO: Final[Oggetto] = ("anagrafiche", "contatto")
OGGETTO_CONTO_BANCARIO: Final[Oggetto] = ("anagrafiche", "conto_bancario")

# I figli che nascono col soggetto o con un ruolo che ha una specializzazione:
# il soggetto nasce sempre con un contatto, il ruolo con la copia degli
# indirizzi obbligatori.
FIGLI_DELLA_NASCITA: Final[tuple[Oggetto, ...]] = (OGGETTO_INDIRIZZO, OGGETTO_CONTATTO)

# I figli che la scheda del soggetto restituisce.
FIGLI_DEL_SOGGETTO: Final[tuple[Oggetto, ...]] = (
    OGGETTO_INDIRIZZO, OGGETTO_CONTATTO, OGGETTO_CONTO_BANCARIO,
)
