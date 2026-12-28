# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Accesso dati degli eventi dell'agenda: la lettura per periodo
#        (`pratiche.fn_agenda_eventi`) e i tre verbi. Chi agisce lo dice la
#        sessione: chi legge, chi cambia e le regole le decide il database.
# ------------------------------------------------------------

from datetime import date
from typing import Any

from django.db import connection

from apps.core.db._helpers import fetchone_scalar, rows_to_list


class EventiAgendaRepository:

    # Scopo: Le occorrenze che toccano il periodo, estremi compresi, in ordine.
    def list_eventi(self, dal: date, al: date, vista: str) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT e.* FROM pratiche.fn_agenda_eventi(%s, %s, %s) WITH ORDINALITY e"
                " ORDER BY e.ordinality",
                [dal, al, vista],
            )
            return rows_to_list(cursor)

    # Scopo: Crea l'evento, o riscrive per intero quello indicato. Rende l'uid.
    # Params:
    #   - campi: tutti i campi del verbo, senza il prefisso `p_`.
    # Note: ⚠️ i parametri vanno per nome, e il cast e' esplicito: un NULL non
    #       dice al database di che tipo e'.
    def salva(self, campi: dict[str, Any], *, evento_uid: str | None) -> str:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT pratiche.fn_salva_evento_agenda(
                       p_titolo             := %(titolo)s::text,
                       p_visibilita         := %(visibilita)s::text,
                       p_inizio             := %(inizio)s::timestamptz,
                       p_fine               := %(fine)s::timestamptz,
                       p_giorno_dal         := %(giorno_dal)s::date,
                       p_giorno_al          := %(giorno_al)s::date,
                       p_note               := %(note)s::text,
                       p_ripeti_unita       := %(ripeti_unita)s::text,
                       p_ripeti_ogni        := %(ripeti_ogni)s::integer,
                       p_ripeti_giorni      := %(ripeti_giorni)s::integer[],
                       p_ripeti_fino_al     := %(ripeti_fino_al)s::date,
                       p_billing_account_id := %(billing_account_id)s::bigint,
                       p_pratica_id         := %(pratica_id)s::bigint,
                       p_evento_uid         := %(evento_uid)s::uuid)
                """,
                {**campi, "evento_uid": evento_uid},
            )
            return str(fetchone_scalar(cursor))

    # Scopo: Toglie una data da una serie. Falso: era l'ultima, e l'evento non
    #        c'e' piu'.
    def salta_data(self, evento_uid: str, giorno: date) -> bool:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT pratiche.fn_salta_data_evento_agenda(%s, %s)", [evento_uid, giorno])
            return bool(fetchone_scalar(cursor))

    # Scopo: Elimina l'evento; se si ripete, tutta la serie.
    def elimina(self, evento_uid: str) -> None:
        with connection.cursor() as cursor:
            cursor.execute("SELECT pratiche.fn_elimina_evento_agenda(%s)", [evento_uid])
