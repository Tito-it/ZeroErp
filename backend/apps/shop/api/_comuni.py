# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Cio' che i moduli di view del negozio, lato operatore, condividono.
# Note: Stampo `magazzino/api/_comuni.py`: materiale INTERNO del dominio.
# ------------------------------------------------------------

from __future__ import annotations

# L'area funzionale «Negozio» (`config.aree_funzionali.schema_db`): distinta
# dalle vendite, perche' chi cura la vetrina non per questo emette ordini.
AREA = "shop"
