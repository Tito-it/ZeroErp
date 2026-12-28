# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Accesso dati dell'agenda dell'operatore (`pratiche.fn_agenda_voci`,
#        `pratiche.fn_agenda_conteggi`). Chi guarda lo dice la sessione, non un
#        parametro: voci, fasce, soglie e permessi li decide il database.
# ------------------------------------------------------------

from datetime import date
from typing import Any

from django.db import connection

from apps.core.db._helpers import lista_paginata, rows_to_list


# I gruppi fuori dalle scadenze (Q-AG-3, Q-AG-4, Q-AG-8): possono portare una
# data, ma chi guarda non ha un lavoro da fare quel giorno.
FASCE_FUORI_SCADENZA: tuple[str, ...] = ("RISPOSTA", "IN_ATTESA", "SOSPESA")


class AgendaRepository:

    # Scopo: Le voci della vista, con quante sono in tutto. L'ordine e' della
    #        funzione: lo conserva l'ordinale.
    # Params:
    #   - fascia: solo quella fascia.
    #   - dal, al: solo il lavoro che scade in quei giorni, estremi compresi
    #     (il calendario): senza i gruppi fuori dalle scadenze.
    def list_voci(
        self, vista: str, *, limit: int, offset: int,
        fascia: str | None = None, dal: date | None = None, al: date | None = None,
    ) -> tuple[list[dict[str, Any]], int]:
        condizioni: list[str] = []
        params: list[Any] = [vista]
        if fascia is not None:
            condizioni.append("v.fascia = %s")
            params.append(fascia)
        if dal is not None and al is not None:
            condizioni.append("v.data_scadenza BETWEEN %s AND %s AND v.fascia <> ALL(%s)")
            params += [dal, al, list(FASCE_FUORI_SCADENZA)]
        dove = f" WHERE {' AND '.join(condizioni)}" if condizioni else ""
        return lista_paginata(
            select_sql=f"SELECT v.* FROM pratiche.fn_agenda_voci(%s) WITH ORDINALITY v{dove}",  # noqa: S608 — condizioni da costanti, valori come parametri
            params=params,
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
