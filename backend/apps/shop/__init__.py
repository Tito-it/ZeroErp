# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: App dominio Shop B2C. Namespace API: /api/v1/shop/*. Oggi espone la
#        sola attivazione dei link gia' emessi (`views_attivazione`): catalogo,
#        carrello e checkout non ci sono. L'accesso autenticato e' per i ruoli
#        di `RUOLI_SHOP` (⏸️ nessuno dal 2026-12-04: SHOP_CUSTOMER e' confluita
#        in CLIENTE, e che cosa diventa il negozio e' la decisione D2).
#
# Django 4+ autodiscover fa picking della ShopConfig via apps.py senza
# `default_app_config` (deprecato).
# ------------------------------------------------------------
