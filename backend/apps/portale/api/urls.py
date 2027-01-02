# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: URL namespace `/api/v1/portale/*` — endpoint flussi auth portale
#        + il negozio dell'area clienti (`negozio/`, views_negozio.py) e le
#        sue fatture (`fatture/`, views_fatture.py).
# ------------------------------------------------------------

from __future__ import annotations

from django.urls import path

from apps.portale.api.views import (
    AttivazionePortaleValidateView,
    AttivazionePortaleView,
)
from apps.portale.api.views_azienda import AziendaDellAreaLogoView, AziendaDellAreaView
from apps.portale.api.views_fatture import (
    FatturaChiediMailView,
    FatturaPdfView,
    FatturaView,
    FattureTotaliView,
    FattureView,
)
from apps.portale.api.views_negozio import (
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
    # Le fatture del cliente: non sono del negozio, e non lo chiedono aperto.
    path("fatture/", FattureView.as_view(), name="portale-fatture-list"),
    path("fatture/totali/", FattureTotaliView.as_view(), name="portale-fatture-totali"),
    path("fatture/<int:fattura_id>/", FatturaView.as_view(), name="portale-fatture-detail"),
    path("fatture/<int:fattura_id>/pdf/", FatturaPdfView.as_view(), name="portale-fatture-pdf"),
    path(
        "fatture/<int:fattura_id>/chiedi-mail/",
        FatturaChiediMailView.as_view(),
        name="portale-fatture-chiedi-mail",
    ),
]
