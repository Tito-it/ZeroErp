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
    FatturaPdfView,
    NegozioConsegnaAbitualeView,
    NegozioFornitureView,
    NegozioImmagineMiniaturaView,
    NegozioImmagineView,
    NegozioOrdinePdfView,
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
    path(
        f"{_CLIENTE}/immagini/<int:immagine_id>/",
        NegozioImmagineView.as_view(),
        name="portale-negozio-immagine",
    ),
    path(
        f"{_CLIENTE}/immagini/<int:immagine_id>/miniatura/",
        NegozioImmagineMiniaturaView.as_view(),
        name="portale-negozio-immagine-miniatura",
    ),
    path(
        f"{_CLIENTE}/consegna-abituale/",
        NegozioConsegnaAbitualeView.as_view(),
        name="portale-negozio-consegna-abituale",
    ),
    path("negozio/forniture/", NegozioFornitureView.as_view(), name="portale-negozio-forniture-list"),
    path("negozio/ordini/", NegozioOrdiniView.as_view(), name="portale-negozio-ordini-list"),
    path("negozio/ordini/<int:ordine_id>/", NegozioOrdineView.as_view(), name="portale-negozio-ordini-detail"),
    path("negozio/ordini/<int:ordine_id>/pdf/", NegozioOrdinePdfView.as_view(), name="portale-negozio-ordini-pdf"),
    # La fattura non e' del negozio: il suo PDF sta accanto alle altre letture
    # dell'area clienti, e le sue liste arrivano col lavoro delle fatture.
    path("fatture/<int:fattura_id>/pdf/", FatturaPdfView.as_view(), name="portale-fatture-pdf"),
]
