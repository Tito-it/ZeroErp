# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: URL namespace `/api/v1/shop/*` — i link di attivazione shop gia'
#        emessi (B1 §13.7). Il cliente si iscrive da se' dalla porta
#        dell'azienda (`/api/v1/auth/iscrizione/`), non da qui.
# ------------------------------------------------------------

from __future__ import annotations

from django.urls import path

from apps.shop.api.views_attivazione import (
    AttivazioneShopValidateView,
    AttivazioneShopView,
)

urlpatterns = [
    # §13.7 B1: attivazione shop customer (INVITO o CROSS).
    path(
        "attivazione/validate/<str:token>/",
        AttivazioneShopValidateView.as_view(),
        name="shop-attivazione-validate",
    ),
    path(
        "attivazione/conferma/",
        AttivazioneShopView.as_view(),
        name="shop-attivazione-conferma",
    ),
]
