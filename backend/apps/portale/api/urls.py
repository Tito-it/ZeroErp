# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: URL namespace `/api/v1/portale/*` — endpoint flussi auth portale
#        + il negozio dell'area clienti (`negozio/`, views_negozio.py).
# ------------------------------------------------------------

from __future__ import annotations

from django.urls import path

from apps.portale.api.views import (
    AttivazionePortaleValidateView,
    AttivazionePortaleView,
)
from apps.portale.api.views_azienda import AziendaDellAreaLogoView, AziendaDellAreaView
from apps.portale.api.views_negozio import (
    NegozioArticoloView,
    NegozioCarrelloArticoloView,
    NegozioCarrelloChiediPrezzoView,
    NegozioCarrelloConfermaView,
    NegozioCarrelloConsegnaView,
    NegozioCarrelloView,
    NegozioCatalogoView,
    NegozioCategorieView,
    NegozioClientiView,
    NegozioIndirizziConsegnaView,
    NegozioOrdineView,
    NegozioOrdiniView,
)

# Tutto cio' che si fa per UN cliente: il DB lo controlla contro la veste.
_CLIENTE = "negozio/clienti/<int:cliente_id>"

urlpatterns = [
    # Flussi auth portale (pubblici, no JWT richiesto).
    path(
        "attivazione/validate/",
        AttivazionePortaleValidateView.as_view(),
        name="portale-attivazione-validate",
    ),
    path(
        "attivazione/conferma/",
        AttivazionePortaleView.as_view(),
        name="portale-attivazione-conferma",
    ),
    # Il negozio, per la veste CLIENTE.
    path("azienda/", AziendaDellAreaView.as_view(), name="portale-azienda"),
    path("azienda/logo/", AziendaDellAreaLogoView.as_view(), name="portale-azienda-logo"),
    path("negozio/clienti/", NegozioClientiView.as_view(), name="portale-negozio-clienti-list"),
    path(f"{_CLIENTE}/categorie/", NegozioCategorieView.as_view(), name="portale-negozio-categorie-list"),
    path(f"{_CLIENTE}/articoli/", NegozioCatalogoView.as_view(), name="portale-negozio-articoli-list"),
    path(
        f"{_CLIENTE}/articoli/<uuid:articolo_id>/",
        NegozioArticoloView.as_view(),
        name="portale-negozio-articoli-detail",
    ),
    path(
        f"{_CLIENTE}/indirizzi-consegna/",
        NegozioIndirizziConsegnaView.as_view(),
        name="portale-negozio-indirizzi-consegna-list",
    ),
    path(f"{_CLIENTE}/carrello/", NegozioCarrelloView.as_view(), name="portale-negozio-carrello"),
    path(
        f"{_CLIENTE}/carrello/articoli/<uuid:articolo_id>/",
        NegozioCarrelloArticoloView.as_view(),
        name="portale-negozio-carrello-articolo",
    ),
    path(
        f"{_CLIENTE}/carrello/consegna/",
        NegozioCarrelloConsegnaView.as_view(),
        name="portale-negozio-carrello-consegna",
    ),
    path(
        f"{_CLIENTE}/carrello/righe/<int:riga_id>/chiedi-prezzo/",
        NegozioCarrelloChiediPrezzoView.as_view(),
        name="portale-negozio-carrello-chiedi-prezzo",
    ),
    path(
        f"{_CLIENTE}/carrello/conferma/",
        NegozioCarrelloConfermaView.as_view(),
        name="portale-negozio-carrello-conferma",
    ),
    path("negozio/ordini/", NegozioOrdiniView.as_view(), name="portale-negozio-ordini-list"),
    path("negozio/ordini/<int:ordine_id>/", NegozioOrdineView.as_view(), name="portale-negozio-ordini-detail"),
]
