# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le richieste di prezzo del negozio per l'operatore: la lista
#        `shop.richieste_prezzo` (130) e i tre verbi che le decidono.
# Note: ⛔ Lo stato e i motivi dei gesti spenti li calcola il DB
#       (`shop.vw_richieste_prezzo_lista`): qui si proiettano. Lo stato e' quello
#       che legge il cliente, compreso `PRONTA` per la richiesta che il listino ha
#       superato.
# ------------------------------------------------------------
from __future__ import annotations

from datetime import date
from decimal import Decimal
from typing import Any

from apps.core.api.constants import DEFAULT_LIMIT
from apps.core.db._helpers import (
    RicercaFull,
    add_ricerca_full_condition,
    fetch_paged_with_total,
    sql_order_clause,
)
from apps.core.db.emittente_scope_helpers import add_emittente_scope_condition
from apps.core.db.sql_write_helpers import esegui_verbo

# Whitelist dell'ORDER BY: le colonne ordinabili del catalogo (lista 130).
RICHIESTE_PREZZO_ORDER_COLS: dict[str, str] = {
    c: f"v.{c}"
    for c in (
        "cliente_ragione_sociale", "articolo_codice", "articolo_descrizione", "quantita",
        "prezzo_chiesto_at", "risposta_prezzo", "risposta_valida_fino", "risposta_at",
        "risposta_da", "emittente_ragione_sociale",
    )
}

# Cosa si PUO' cercare; cosa si cerca lo dice il catalogo.
_RICERCA = RicercaFull(
    "shop.richieste_prezzo",
    ("cliente_ragione_sociale", "articolo_codice", "articolo_descrizione", "rifiuto_motivo"),
)


class NegozioRichiestePrezzoRepository:
    """La lista delle richieste e i verbi dell'operatore."""

    # Scopo: Le richieste dei carrelli ancora aperti, la piu' vecchia per prima.
    def list_richieste(
        self, *, auth_user_id: int | None, stato: str | None = None, search: str | None = None,
        limit: int = DEFAULT_LIMIT, offset: int = 0,
        order_by: str | None = None, order_dir: str | None = None,
    ) -> tuple[list[dict[str, Any]], int]:
        ordinamento = sql_order_clause(
            order_by, order_dir, colonne=RICHIESTE_PREZZO_ORDER_COLS,
            default=RICHIESTE_PREZZO_ORDER_COLS["prezzo_chiesto_at"], tiebreak="v.riga_id",
        )
        conditions: list[str] = ["(%s::text IS NULL OR v.stato = %s)"]
        params: list[Any] = [stato, stato]
        add_emittente_scope_condition(
            conditions, params, auth_user_id=auth_user_id,
            column="v.emittente_soggetto_ruolo_id", convention="sr",
        )
        add_ricerca_full_condition(conditions, params, search, _RICERCA, alias="v")
        sql = f"""
            SELECT v.*, v.riga_id AS id, COUNT(*) OVER () AS total_count
              FROM shop.vw_richieste_prezzo_lista v
             WHERE {" AND ".join(conditions)}
             ORDER BY {ordinamento}
             LIMIT %s OFFSET %s
        """  # noqa: S608 — condizioni e ordinamento dalle whitelist, i valori sono parametri
        return fetch_paged_with_total(sql, [*params, limit, offset])

    # Scopo: Il prezzo senza IVA di una unita' della riga, valido fino a quel giorno.
    def rispondi(self, riga_id: int, *, prezzo: Decimal | None, valido_fino: date | None) -> int:
        return esegui_verbo(
            "SELECT shop.fn_richiesta_prezzo_rispondi(%s::bigint, %s::numeric, %s::date)",
            [riga_id, prezzo, valido_fino],
        )

    # Scopo: Il rifiuto, col motivo che il cliente legge.
    def rifiuta(self, riga_id: int, motivo: str | None) -> int:
        return esegui_verbo(
            "SELECT shop.fn_richiesta_prezzo_rifiuta(%s::bigint, %s::text)", [riga_id, motivo],
        )

    # Scopo: Fa ripartire l'avviso per mail rimasto fallito.
    def riparti_avviso(self, riga_id: int) -> None:
        esegui_verbo("SELECT shop.fn_avviso_prezzo_riparti(%s::bigint)", [riga_id])
