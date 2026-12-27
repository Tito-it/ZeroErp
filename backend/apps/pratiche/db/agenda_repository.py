# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Accesso dati dell'agenda dell'operatore (`pratiche.fn_agenda_voci`,
#        `pratiche.fn_agenda_conteggi`). Chi guarda lo dice la sessione, non un
#        parametro: voci, fasce, soglie e permessi li decide il database.
# ------------------------------------------------------------

from typing import Any

from django.db import connection

from apps.core.db._helpers import lista_paginata, rows_to_list


class AgendaRepository:

    # Scopo: Le voci della vista, con quante sono in tutto. L'ordine e' della
    #        funzione: lo conserva l'ordinale.
    def list_voci(
        self, vista: str, *, limit: int, offset: int,
    ) -> tuple[list[dict[str, Any]], int]:
        return lista_paginata(
            select_sql="SELECT v.* FROM pratiche.fn_agenda_voci(%s) WITH ORDINALITY v",
            params=[vista],
            order_clause="ordinality",
            limit=limit,
            offset=offset,
        )

    # Scopo: Quante voci per fascia, sull'insieme intero e non sulla pagina.
    def list_conteggi(self, vista: str) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT fascia, giorni, numero"
                "  FROM pratiche.fn_agenda_conteggi(%s) WITH ORDINALITY ORDER BY ordinality",
                [vista],
            )
            return rows_to_list(cursor)

    # Scopo: Vero se l'utente ha un reparto: senza, la vista del reparto e' vuota.
    def ha_reparto(self, auth_user_id: int) -> bool:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT script.fn_get_uo_id_for_user(%s) IS NOT NULL", [auth_user_id],
            )
            riga = cursor.fetchone()
        return bool(riga and riga[0])
