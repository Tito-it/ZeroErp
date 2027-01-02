# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le due forme con cui l'area clienti legge una funzione `shop.fn_*`: una
#        riga, o un oggetto `jsonb`. Le usano i repository del negozio e delle
#        fatture.
# ------------------------------------------------------------

from __future__ import annotations

from typing import Any

from django.db import connection

from apps.core.db._helpers import jsonb_out, row_to_dict
from apps.core.db.sql_write_helpers import esegui_verbo


# Scopo: una funzione che rende UNA riga: risponde o solleva.
def una_riga(sql: str, params: list[Any]) -> dict[str, Any]:
    with connection.cursor() as cursor:
        cursor.execute(sql, params)
        riga = row_to_dict(cursor)
    assert riga is not None, "una funzione a una riga risponde o solleva"
    return riga


# Scopo: una funzione che rende un oggetto `jsonb`: risponde o solleva.
def un_oggetto(sql: str, params: list[Any]) -> dict[str, Any]:
    return jsonb_out(esegui_verbo(sql, params))
