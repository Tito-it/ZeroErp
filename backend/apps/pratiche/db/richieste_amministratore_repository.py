# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Accesso dati della richiesta all'amministratore: i quattro verbi
#        (`pratiche.fn_*_richiesta_amministratore`, `fn_segna_letta_…`) e le due
#        letture. Permessi, stati e perimetro li decide il database.
# ------------------------------------------------------------

from datetime import date, datetime
from typing import Any

from django.db import connection

from apps.core.db._helpers import lista_paginata, row_to_dict
from apps.core.db.sql_write_helpers import esegui_verbo

# «Da seguire»: aspetta una risposta (lo stato della pratica ha ancora
# un'uscita attiva, la regola di `fn_richieste_amministratore_di_tutte_le_aziende`)
# oppure l'ha avuta e chi ha chiesto non l'ha ancora letta.
_DA_SEGUIRE = """
    (v.risposta_da_leggere OR EXISTS (
        SELECT 1
          FROM config.stati_pratiche sp
          JOIN config.transizioni_stati_pratiche t ON t.stato_da_id = sp.id
         WHERE sp.codice_interno = v.stato_pratica
           AND t.attivo))
"""


class RichiesteAmministratoreRepository:

    # Scopo: Invia la richiesta. Rende `pratica_id` e `gia_aperta` (vero: la
    #        stessa richiesta era gia' aperta, ed e' quella).
    def invia(
        self,
        *,
        target_tipo: str,
        target_chiave: str,
        codice_rifiuto: str,
        campo: str | None,
        nota: str | None,
        data_scadenza: date | None,
    ) -> dict[str, Any]:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT pratica_id, gia_aperta
                  FROM pratiche.fn_invia_richiesta_amministratore(
                       p_target_tipo    := %s,
                       p_target_chiave  := %s,
                       p_codice_rifiuto := %s,
                       p_campo          := %s,
                       p_nota           := %s,
                       p_data_scadenza  := %s)
                """,
                [target_tipo, target_chiave, codice_rifiuto, campo, nota, data_scadenza],
            )
            riga = row_to_dict(cursor)
        # Il verbo rende sempre una riga, o solleva.
        assert riga is not None
        return riga

    # Scopo: L'amministratore risponde: esito e risposta, e la pratica si chiude.
    def chiudi(self, pratica_id: int, *, esito: str, risposta: str) -> None:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT pratiche.fn_chiudi_richiesta_amministratore(%s, %s, %s)",
                [pratica_id, esito, risposta],
            )

    # Scopo: Chi ha chiesto ritira la richiesta, finche' nessuno la lavora.
    def ritira(self, pratica_id: int) -> None:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT pratiche.fn_ritira_richiesta_amministratore(%s)", [pratica_id],
            )

    # Scopo: Chi ha chiesto segna letta la risposta. Rende quando.
    def segna_letta(self, pratica_id: int) -> datetime:
        return esegui_verbo(
            "SELECT pratiche.fn_segna_letta_risposta_amministratore(%s)", [pratica_id],
        )

    # Scopo: Le richieste di UN utente, prima le risposte da leggere.
    # ⛔ Il filtro sul richiedente non e' un doppione della RLS: a un
    #    SUPER_ADMIN la vista mostra anche le richieste degli altri.
    def list_di_utente(
        self, auth_user_id: int, *, anche_concluse: bool, limit: int, offset: int,
    ) -> tuple[list[dict[str, Any]], int]:
        filtro = "" if anche_concluse else f"AND {_DA_SEGUIRE}"
        return lista_paginata(
            select_sql=f"""
                SELECT v.*
                  FROM pratiche.vw_richieste_amministratore v
                 WHERE v.richiedente_auth_user_id = %s
                 {filtro}
            """,  # noqa: S608 — filtro da costante di modulo, valori come parametri
            params=[auth_user_id],
            order_clause="risposta_da_leggere DESC, aperta DESC, inviata_il DESC, pratica_id DESC",
            limit=limit,
            offset=offset,
        )

    # Scopo: Le richieste di ogni azienda, per il SUPER_ADMIN. L'ordine e' della
    #        funzione (aperte per scadenza, sospese, concluse): lo conserva
    #        l'ordinale, senza riscriverne qui le chiavi.
    def list_di_tutte_le_aziende(
        self, *, anche_concluse: bool, limit: int, offset: int,
    ) -> tuple[list[dict[str, Any]], int]:
        return lista_paginata(
            select_sql="""
                SELECT v.*
                  FROM pratiche.fn_richieste_amministratore_di_tutte_le_aziende(
                       p_anche_chiuse := %s) WITH ORDINALITY v
            """,
            params=[anche_concluse],
            order_clause="ordinality",
            limit=limit,
            offset=offset,
        )
