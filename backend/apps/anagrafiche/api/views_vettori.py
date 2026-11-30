# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: API dei VETTORI (`anagrafiche.vettori`): lista, nascita, dettaglio,
#        PATCH di descrizione e attivo, export. Le basi e la logica sono del BB
#        delle specializzazioni; qui le dichiarazioni del dominio.
# Note: T13 di brief-db-revisione-anagrafiche (D-T13-2: i vettori in
#       Anagrafiche; D-T13-10: il modello dei permessi `anagrafiche/vettore`).
# ------------------------------------------------------------

from __future__ import annotations

from apps.anagrafiche.api.views_specializzazioni import (
    SpecializzazioneDettaglioView,
    SpecializzazioneExportView,
    SpecializzazioneListaView,
)
from apps.anagrafiche.services.specializzazioni_service import SPEC_VETTORE


class VettoriView(SpecializzazioneListaView):
    """GET lista paginata, POST nascita di un vettore."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "vettore")
    lista_codice = "anagrafiche.vettori"
    spec = SPEC_VETTORE


class VettoriDetailView(SpecializzazioneDettaglioView):
    """GET dettaglio, PATCH di descrizione e attivo."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "vettore")
    spec = SPEC_VETTORE


class VettoriExportView(SpecializzazioneExportView):
    """GET /api/v1/anagrafiche/vettori/export/?formato=csv|xlsx"""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "vettore")
    lista_codice = "anagrafiche.vettori"
    spec = SPEC_VETTORE
