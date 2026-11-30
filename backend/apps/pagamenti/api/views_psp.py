# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: API dei PSP (`anagrafiche.psp`): lista, nascita, dettaglio, PATCH di
#        descrizione e attivo, export. Le basi e la logica sono del BB delle
#        specializzazioni di `anagrafiche`; qui le dichiarazioni del dominio.
# Note: T13 di brief-db-revisione-anagrafiche (D-T13-2: i PSP in Pagamenti,
#       accanto ai canali d'incasso; D-T13-10: il modello `pagamenti/psp`).
#       ⚠️ Il PSP con canali accesi non si spegne: lo rifiuta il DB
#       (`E_PSP_ENTI_INCASSO_ATTIVI`), che li conta tutti; la colonna «Canali
#       accesi» conta quelli che chi guarda vede.
# ------------------------------------------------------------

from __future__ import annotations

from apps.anagrafiche.api.views_specializzazioni import (
    SpecializzazioneDettaglioView,
    SpecializzazioneExportView,
    SpecializzazioneListaView,
)
from apps.anagrafiche.services.specializzazioni_service import SPEC_PSP


class ApiPspList(SpecializzazioneListaView):
    """GET lista paginata, POST nascita di un PSP."""
    area_funzionale = "pagamenti"
    model_permission = ("pagamenti", "psp")
    lista_codice = "pagamenti.psp"
    spec = SPEC_PSP


class ApiPspDetail(SpecializzazioneDettaglioView):
    """GET dettaglio, PATCH di descrizione e attivo."""
    area_funzionale = "pagamenti"
    model_permission = ("pagamenti", "psp")
    spec = SPEC_PSP


class ApiPspExport(SpecializzazioneExportView):
    """GET /api/v1/pagamenti/psp/export/?formato=csv|xlsx"""
    area_funzionale = "pagamenti"
    model_permission = ("pagamenti", "psp")
    lista_codice = "pagamenti.psp"
    spec = SPEC_PSP
