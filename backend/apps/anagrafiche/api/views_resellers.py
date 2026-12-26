# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: API dei RESELLER (`anagrafiche.resellers`): lista, nascita, dettaglio,
#        PATCH di descrizione, attivo e ritiro (`obsoleto_dal`), export. Le basi
#        e la logica sono del BB delle specializzazioni; qui le dichiarazioni
#        del dominio.
# Note: punto 4 di brief-db-reseller §6.5. Il reseller e' una riga per soggetto
#       e azienda (D-R-25): nasce per l'azienda di lavoro di chi lo crea, e la
#       lista mostra quelli delle aziende del perimetro (RLS della tabella).
#       Il modello dei permessi e' `anagrafiche/reseller` (§6.6.5).
# ------------------------------------------------------------

from __future__ import annotations

from apps.anagrafiche.api.views_specializzazioni import (
    SpecializzazioneDettaglioView,
    SpecializzazioneExportView,
    SpecializzazioneListaView,
)
from apps.anagrafiche.services.specializzazioni_service import SPEC_RESELLER


class ResellersView(SpecializzazioneListaView):
    """GET lista paginata, POST nascita di un reseller."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "reseller")
    lista_codice = "anagrafiche.resellers"
    spec = SPEC_RESELLER


class ResellersDetailView(SpecializzazioneDettaglioView):
    """GET dettaglio, PATCH di descrizione, attivo e obsoleto_dal."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "reseller")
    spec = SPEC_RESELLER


class ResellersExportView(SpecializzazioneExportView):
    """GET /api/v1/anagrafiche/resellers/export/?formato=csv|xlsx"""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "reseller")
    lista_codice = "anagrafiche.resellers"
    spec = SPEC_RESELLER
