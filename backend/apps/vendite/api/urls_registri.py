# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Rotte del CRUD dei registri di numerazione, montate da `urls_v1.py`
#        sotto `registri/`. Brief: brief-be-fe-crud-registri-di-numerazione §10.
# ------------------------------------------------------------

from django.urls import path

from apps.vendite.api.views_registri import (
    ApiRegistriList,
    ApiRegistroAttivo,
    ApiRegistroDetail,
)
from apps.vendite.api.views_recupero_numeri import (
    ApiRecuperiNumeriExport,
    ApiRecuperiNumeriList,
    ApiRecuperoNumeri,
    ApiRecuperoNumeriInsieme,
    ApiRecuperoNumeriPunti,
)

urlpatterns = [
    path("", ApiRegistriList.as_view(), name="vendite-registri-list"),
    # ⭐ I recuperi di numeri fatti (K-20): la traccia è di tutti i registri
    #    dell'azienda, quindi sta accanto alla lista e non sotto un registro.
    path(
        "recuperi-numeri/",
        ApiRecuperiNumeriList.as_view(),
        name="vendite-registri-recuperi-numeri-list",
    ),
    path(
        "recuperi-numeri/export/",
        ApiRecuperiNumeriExport.as_view(),
        name="vendite-registri-recuperi-numeri-export",
    ),
    path(
        "<int:registro_id>/",
        ApiRegistroDetail.as_view(),
        name="vendite-registri-detail",
    ),
    # ⭐ Verbo suo e non un PATCH su `attivo`: e' l'azione che riattiva un
    #    registro spento al posto di crearne un altro sulla stessa terna (§0).
    path(
        "<int:registro_id>/attivo/",
        ApiRegistroAttivo.as_view(),
        name="vendite-registri-attivo",
    ),
    # ⭐ Il recupero dei numeri di fatture non inviate (brief-db-fattura-
    #    numerata-non-inviata §13.2): sta sotto il registro perche' la domanda
    #    si fa su un suo contatore. Due letture e il verbo.
    path(
        "<int:registro_id>/recupero-numeri/punti/",
        ApiRecuperoNumeriPunti.as_view(),
        name="vendite-registri-recupero-numeri-punti",
    ),
    path(
        "<int:registro_id>/recupero-numeri/insieme/",
        ApiRecuperoNumeriInsieme.as_view(),
        name="vendite-registri-recupero-numeri-insieme",
    ),
    path(
        "<int:registro_id>/recupero-numeri/",
        ApiRecuperoNumeri.as_view(),
        name="vendite-registri-recupero-numeri",
    ),
]
