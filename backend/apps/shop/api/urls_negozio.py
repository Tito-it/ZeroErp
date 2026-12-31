# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: URL namespace `/api/v1/negozio/*`: il negozio dell'area clienti dal
#        lato dell'OPERATORE (area funzionale `shop`): la vetrina (gli articoli
#        in vendita e le categorie) e le richieste di prezzo.
# Note: ⛔ Non `/api/v1/shop/*`: quello e' il namespace della porta shop
#       (`urls.py`, i link di attivazione). Il cliente compra da
#       `/api/v1/portale/negozio/*`.
# ------------------------------------------------------------

from __future__ import annotations

from django.urls import path

from apps.shop.api.views_richieste_prezzo import (
    ApiNegozioRichiestaPrezzoRifiuta,
    ApiNegozioRichiestaPrezzoRipartiAvviso,
    ApiNegozioRichiestaPrezzoRispondi,
    ApiNegozioRichiestePrezzoList,
)

from apps.shop.api.views_vetrina import (
    ApiNegozioCategoria,
    ApiNegozioCategorie,
    ApiNegozioCategorieSceglibili,
    ApiNegozioVetrina,
)

urlpatterns = [
    path("vetrina/", ApiNegozioVetrina.as_view(), name="negozio-vetrina"),
    path("categorie/", ApiNegozioCategorie.as_view(), name="negozio-categorie-list"),
    path(
        "categorie/sceglibili/",
        ApiNegozioCategorieSceglibili.as_view(),
        name="negozio-categorie-sceglibili",
    ),
    path(
        "categorie/<int:categoria_id>/",
        ApiNegozioCategoria.as_view(),
        name="negozio-categorie-detail",
    ),
    path(
        "richieste-prezzo/",
        ApiNegozioRichiestePrezzoList.as_view(),
        name="negozio-richieste-prezzo-list",
    ),
    path(
        "richieste-prezzo/<int:riga_id>/rispondi/",
        ApiNegozioRichiestaPrezzoRispondi.as_view(),
        name="negozio-richieste-prezzo-rispondi",
    ),
    path(
        "richieste-prezzo/<int:riga_id>/rifiuta/",
        ApiNegozioRichiestaPrezzoRifiuta.as_view(),
        name="negozio-richieste-prezzo-rifiuta",
    ),
    path(
        "richieste-prezzo/<int:riga_id>/riparti-avviso/",
        ApiNegozioRichiestaPrezzoRipartiAvviso.as_view(),
        name="negozio-richieste-prezzo-riparti-avviso",
    ),
]
