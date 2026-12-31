# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La vetrina del negozio per l'operatore: le liste
#        `shop.articoli_vendibili` (131) e `shop.categorie` (132), e i due
#        verbi che le scrivono (guida negozio-area-clienti §3).
# Note: ⭐ Una riga puo' essere di un'azienda oppure COMUNE a tutte (azienda
#       vuota, colonna `generale`): il perimetro tiene le righe delle aziende di
#       chi guarda e quelle comuni. ⛔ Non `add_emittente_scope_condition`: con
#       `col = ANY(...)` le righe comuni sparirebbero, senza errore.
#       ⛔ Chi puo' scrivere, e quale azienda, lo decidono i verbi del DB.
# ------------------------------------------------------------
from __future__ import annotations

from typing import Any

from apps.core.api.constants import DEFAULT_LIMIT
from apps.core.db._helpers import (
    RicercaFull,
    add_ricerca_full_condition,
    fetch_paged_with_total,
    rows_to_list,
    sql_order_clause,
)
from apps.core.db import emittente_scope_helpers
from apps.core.db.sql_write_helpers import esegui_verbo
from django.db import connection

# Whitelist dell'ORDER BY: le colonne ordinabili del catalogo, col nome fisico.
VENDIBILI_ORDER_COLS: dict[str, str] = {
    c: f"v.{c}"
    for c in (
        "articolo_codice", "articolo_descrizione", "vendibile", "omaggio", "immagini_numero",
        "generale", "emittente_ragione_sociale", "articolo_attivo", "data_update",
    )
}
CATEGORIE_ORDER_COLS: dict[str, str] = {
    c: f"v.{c}"
    for c in (
        "codice", "descrizione", "ordine", "attivo", "articoli_numero", "generale",
        "emittente_ragione_sociale", "data_update",
    )
}

# Cosa si PUO' cercare; cosa si cerca lo dice il catalogo.
_RICERCA_VENDIBILI = RicercaFull(
    "shop.articoli_vendibili", ("articolo_codice", "articolo_descrizione", "categorie"),
)
_RICERCA_CATEGORIE = RicercaFull("shop.categorie", ("codice", "descrizione"))

_COLONNA_AZIENDA = "v.emittente_soggetto_ruolo_id"


# Scopo: il perimetro di una lista con righe comuni: le aziende di chi guarda,
#        piu' le righe senza azienda. `None` dal DB = nessuna restrizione.
def _aggiungi_perimetro(
    conditions: list[str], params: list[Any], auth_user_id: int | None,
) -> None:
    # ⛔ Dal modulo, non con un nome importato: una copia sfugge al patch dei test
    #    (`test_scope_senza_utente`, punto 7).
    aziende = emittente_scope_helpers.fetch_emittenti_scope_ids(auth_user_id, convention="sr")
    if aziende is None:
        return
    conditions.append(f"({_COLONNA_AZIENDA} IS NULL OR {_COLONNA_AZIENDA} = ANY(%s))")
    params.append(aziende)


class VetrinaRepository:
    """Gli articoli in vendita e le categorie del negozio."""

    # =================================================================
    # Articoli in vendita
    # =================================================================

    # Scopo: una pagina delle righe «in vendita». Ogni riga porta anche gli id
    #        delle sue categorie, per il drawer: la vista ne ha i soli nomi.
    def list_vendibili(
        self, *, auth_user_id: int | None, vendibile: bool | None = None, search: str | None = None,
        limit: int = DEFAULT_LIMIT, offset: int = 0,
        order_by: str | None = None, order_dir: str | None = None,
    ) -> tuple[list[dict[str, Any]], int]:
        ordinamento = sql_order_clause(
            order_by, order_dir, colonne=VENDIBILI_ORDER_COLS,
            default=VENDIBILI_ORDER_COLS["articolo_descrizione"], tiebreak="v.articolo_vendibile_id",
        )
        conditions: list[str] = ["(%s::boolean IS NULL OR v.vendibile = %s)"]
        params: list[Any] = [vendibile, vendibile]
        _aggiungi_perimetro(conditions, params, auth_user_id)
        add_ricerca_full_condition(conditions, params, search, _RICERCA_VENDIBILI, alias="v")
        sql = f"""
            SELECT v.*, v.articolo_vendibile_id AS id,
                   ARRAY(SELECT avc.categoria_id
                           FROM shop.articoli_vendibili_categorie avc
                          WHERE avc.articolo_vendibile_id = v.articolo_vendibile_id
                          ORDER BY avc.categoria_id) AS categoria_ids,
                   COUNT(*) OVER () AS total_count
              FROM shop.vw_articoli_vendibili_lista v
             WHERE {" AND ".join(conditions)}
             ORDER BY {ordinamento}
             LIMIT %s OFFSET %s
        """  # noqa: S608 — condizioni e ordinamento dalle whitelist, i valori sono parametri
        return fetch_paged_with_total(sql, [*params, limit, offset])

    # Scopo: scrive se un articolo e' in vendita per un'azienda (o per tutte:
    #        `emittente_sr_id` None), se e' un omaggio, e le sue categorie. La
    #        riga nasce o si aggiorna. `categoria_ids` None non le tocca.
    def scrivi_vendibile(
        self, articolo_id: str, *, emittente_sr_id: int | None, vendibile: bool, omaggio: bool,
        categoria_ids: list[int] | None,
    ) -> int:
        return int(esegui_verbo(
            "SELECT shop.fn_vendibile_scrivi("
            "%s::uuid, %s::bigint, %s::boolean, %s::boolean, %s::bigint[])",
            [articolo_id, emittente_sr_id, vendibile, omaggio, categoria_ids],
        ))

    # =================================================================
    # Categorie
    # =================================================================

    # Scopo: una pagina delle categorie.
    def list_categorie(
        self, *, auth_user_id: int | None, attivo: bool | None = None, search: str | None = None,
        limit: int = DEFAULT_LIMIT, offset: int = 0,
        order_by: str | None = None, order_dir: str | None = None,
    ) -> tuple[list[dict[str, Any]], int]:
        ordinamento = sql_order_clause(
            order_by, order_dir, colonne=CATEGORIE_ORDER_COLS,
            default=CATEGORIE_ORDER_COLS["ordine"], tiebreak="v.categoria_id",
        )
        conditions: list[str] = ["(%s::boolean IS NULL OR v.attivo = %s)"]
        params: list[Any] = [attivo, attivo]
        _aggiungi_perimetro(conditions, params, auth_user_id)
        add_ricerca_full_condition(conditions, params, search, _RICERCA_CATEGORIE, alias="v")
        sql = f"""
            SELECT v.*, v.categoria_id AS id, COUNT(*) OVER () AS total_count
              FROM shop.vw_categorie_lista v
             WHERE {" AND ".join(conditions)}
             ORDER BY {ordinamento}
             LIMIT %s OFFSET %s
        """  # noqa: S608 — condizioni e ordinamento dalle whitelist, i valori sono parametri
        return fetch_paged_with_total(sql, [*params, limit, offset])

    # Scopo: le categorie ACCESE fra cui scegliere per una riga in vendita:
    #        quelle comuni e, se la riga e' di un'azienda, anche le sue. Una
    #        riga comune prende le sole categorie comuni (lo pretende il DB).
    def list_categorie_sceglibili(self, emittente_sr_id: int | None) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT v.categoria_id, v.codice, v.descrizione, v.generale
                  FROM shop.vw_categorie_lista v
                 WHERE v.attivo
                   AND (v.emittente_soggetto_ruolo_id IS NULL
                        OR v.emittente_soggetto_ruolo_id = %s::bigint)
                 ORDER BY v.ordine, v.descrizione, v.categoria_id
                """,
                [emittente_sr_id],
            )
            return rows_to_list(cursor)

    # Scopo: crea una categoria (`categoria_id` None), per un'azienda o comune,
    #        o ne cambia codice, nome, ordine e acceso/spento. In modifica
    #        l'azienda resta quella che ha.
    def scrivi_categoria(
        self, categoria_id: int | None, *, emittente_sr_id: int | None, codice: str,
        descrizione: str, ordine: int | None, attivo: bool | None,
    ) -> int:
        return int(esegui_verbo(
            "SELECT shop.fn_categoria_scrivi("
            "%s::bigint, %s::bigint, %s::varchar, %s::varchar, %s::integer, %s::boolean)",
            [categoria_id, emittente_sr_id, codice, descrizione, ordine, attivo],
        ))
