# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Repository della matrice config.listini_tipologie_utilities: quali
#        tipi di listino ammette ogni utility. Legge TUTTE le coppie possibili
#        (ammesse, spente, mai scritte) e scrive dal verbo del DB
#        `config.fn_imposta_tipo_listino_utility`.
# Note: ⛔ La tabella e' in sola lettura per l'applicazione: nessun INSERT o
#       UPDATE diretto (brief-db-be-fe-tipi-di-listino-per-utility, Q-2).
# ------------------------------------------------------------

from __future__ import annotations

from typing import Any

from django.db import connection

from apps.core.db._helpers import row_to_dict, rows_to_list
from apps.core.db.sql_write_helpers import esegui_verbo

# Una riga per coppia (utility, tipo di listino), scritta o no: `attivo` e'
# falso anche quando la riga non c'e' (`id` NULL), perche' per il guard dei
# listini le due cose sono la stessa: tipo non ammesso.
# ⚠️ `listini_count` lo conta la RLS di `vendite.listini`: con un'azienda di
#    lavoro scelta sono i soli listini di quell'azienda.
_SELECT_COPPIE = """
    SELECT u.id            AS utility_id,
           u.codice        AS utility_codice,
           u.descrizione   AS utility_descrizione,
           lt.id           AS tipologia_id,
           lt.codice       AS tipologia_codice,
           lt.descrizione  AS tipologia_descrizione,
           m.id            AS id,
           COALESCE(m.attivo, false)          AS attivo,
           COALESCE(seed.nata_dal_seed, false) AS nata_dal_seed,
           (SELECT COUNT(*)
              FROM vendite.listini l
             WHERE l.utility_id = u.id
               AND l.tipologia_id = lt.id)    AS listini_count
      FROM config.utilities u
     CROSS JOIN config.listini_tipologie lt
      LEFT JOIN config.listini_tipologie_utilities m
        ON m.utility_id = u.id
       AND m.tipologia_id = lt.id
      LEFT JOIN config.vw_listini_tipologie_utilities_seed seed
        ON seed.listini_tipologie_utilities_id = m.id
"""


class UtilitiesTipiListinoRepository:
    """Accesso DB alla matrice utilities x tipi di listino."""

    # Scopo: Tutte le coppie dei tipi in uso, per utility e poi nell'ordine dei
    #        tipi. Un tipo ritirato non compare: il DB non lo lascia ritirare
    #        finche' un'utility lo ammette, e poi non lo lascia piu' ammettere.
    def list_coppie(self) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute(
                f"""
                {_SELECT_COPPIE}
                 WHERE lt.attivo
                 ORDER BY u.descrizione, u.id, lt.ordinamento, lt.descrizione, lt.id
                """,
            )
            return rows_to_list(cursor)

    # Scopo: Una coppia, scritta o no. None se l'utility o il tipo non esistono.
    def get_coppia(self, utility_id: int, tipologia_id: int) -> dict[str, Any] | None:
        with connection.cursor() as cursor:
            cursor.execute(
                f"{_SELECT_COPPIE} WHERE u.id = %s AND lt.id = %s",
                [utility_id, tipologia_id],
            )
            return row_to_dict(cursor)

    # Scopo: Ammette o spegne la coppia dal verbo del DB, che la crea se manca.
    #        L'utente lo legge il verbo dalla sessione, e chiede il SUPER_ADMIN.
    def imposta_coppia(self, utility_id: int, tipologia_id: int, attivo: bool) -> int:
        return int(esegui_verbo(
            "SELECT config.fn_imposta_tipo_listino_utility(%s::integer, %s::smallint, %s::boolean)",
            [utility_id, tipologia_id, attivo],
        ))
