# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Lo storage dei file: l'interfaccia astratta DocumentStorage, il
#        selector get_storage() che istanzia il provider attivo da
#        config.parameters, la lettura e la pulizia dei file orfani.
# Note: in `core` dal 2026-12-29 (regola del 2): lo usano `documenti`, gli
#       allegati email e l'immagine del soggetto. I codici e i parametri
#       `documenti_storage_*` restano: lo storage e' lo stesso.
# ------------------------------------------------------------

from apps.core.services.storage.base import (
    DocumentStorage,
    cancella_file_orfani,
    leggi_da_storage,
)
from apps.core.services.storage.selector import get_storage

__all__ = ["DocumentStorage", "cancella_file_orfani", "get_storage", "leggi_da_storage"]
