# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Accesso DB specializzato per il sottodominio vendite/listini.
# ------------------------------------------------------------

from __future__ import annotations

import logging
from datetime import date
from decimal import Decimal
from typing import Any
from uuid import UUID

from django.db import connection, transaction

from apps.core.api.constants import DEFAULT_LIMIT
from apps.core.db._helpers import (
    limiti_pagina,
    RicercaFull,
    add_ricerca_full_condition,
    fetch_paged_with_total,
    row_to_dict,
    rows_to_list,
    sql_order_clause,
)
from apps.core.db.sql_write_helpers import execute_dynamic_insert, sql_set_clause

logger = logging.getLogger(__name__)

# La testata della versione di listino nella mappa del modello del documento
# (`script.fn_doc_stato_modello`, giro 12 di brief-modello-documento-vendita
# §16): la leggono la catena dei permessi (`PassaggioDocumento`) e la
# proiezione della riga di versione (`azioni_permesse`).
TESTATA_LISTINI_VERSIONI = "vendite.listini_versioni"

# Lo stato che il verbo dell'attivazione scrive (`vendite.fn_attiva_versione_listino`,
# la sua costante `c_attiva`): la rotta del cambio stato lo instrada al verbo.
# ⚠️ Gli altri confronti coi codici leggono il codice dal vocabolario
#    `config.stati_doc_listino_versioni`, come le funzioni del DB.
# ⛔ Ritirata il 2026-10-31 `STATO_VERSIONE_BOZZA`: la usava solo la query
#    delle scadenze, passata al DB (`_FN_SCADENZA`).
STATO_VERSIONE_ATTIVA = "ATTIVA"

# Lo stato VISIBILE di una versione finita (`codice` di
# `vendite.fn_listino_versione_stato_visibile`): l'unico dei quattro che il
# backend nomina, per non proporre una data a chi riapre una versione finita.
STATO_VISIBILE_VERSIONE_FINITA = "FINITA"

# Le colonne della versione, una volta sola per lista e dettaglio.
# ⭐ Lo stato e' il CODICE del vocabolario (dal 2026-10-28 la colonna e'
#    `stato_doc_listino_versione_id`, L-1): il campo della risposta resta
#    `stato`, il contratto col client non cambia.
# `righe_count` = N standalone + M compositi distinti (modello unificato BoM
# 2026-05-13): un composito vive in `listini_righe_componenti` come N righe
# figlio, ma in UX conta come UNA riga "articolo" della versione.
# ⭐ `azioni_permesse`: i passaggi manuali che QUESTO operatore puo' fare dallo
#    stato della versione (`script.fn_doc_azioni_permesse`, che applica il
#    permesso della riga del passaggio: chi non ha `attiva_listino` non vede
#    «Attiva»). Stato NULL -> nessuna riga -> array vuoto.
# ⭐ `attivazione_blocco_reason` / `_key`: perche' «Attiva» e' spento, dalla
#    superficie dell'azione di riga `ATTIVA_VERSIONE_LISTINO`
#    (`vendite.vw_listini_versioni_azioni`, il primo motivo della stessa
#    `fn_check` con cui il verbo rifiuta). Prima il frontend lo deduceva da
#    `righe_count`.
# ⭐ `eliminazione_blocco_reason` / `_key` e `chiusura_blocco_reason` / `_key`:
#    la stessa cosa per «Elimina» (`ELIMINA_VERSIONE_LISTINO`, §16.11) e per
#    «Chiudi» (`CHIUDI_VERSIONE_LISTINO`, §16.14), dalla stessa vista. Prima il
#    frontend li decideva dal codice dello stato (R-L4 del §16.9).
# ⭐ `aggiunta_riga_blocco_reason` / `_key`: perche' non si aggiunge una riga
#    alla versione (`AGGIUNGI_RIGA_LISTINO`, D-LIST (a) del
#    brief-db-stati-documento-dal-vocabolario §6.27): il primo motivo di
#    `script.fn_check_listino_riga_scrivibile` senza riga, la stessa che il
#    guard di stato delle righe solleva sull'INSERT. NULL = si aggiunge.
# ⭐ `variazione_blocco_*`, `prezzi_bundle_blocco_*`, `periodicita_kit_blocco_*`
#    (giro 6f-ter, §6.28): la stessa check per la variazione percentuale
#    (`VARIA_PREZZI_LISTINO`), i prezzi dei componenti del kit
#    (`PREZZI_BUNDLE_LISTINO`) e la sua periodicita' (`PERIODICITA_KIT_LISTINO`).
#    Attivata VERSIONE_NON_IN_BOZZA, finita VERSIONE_CHIUSA.
# ⭐ `stato_visibile` / `stato_visibile_ordine`: lo stato come lo vede
#    l'operatore (IN_BOZZA, FUTURA, IN_VIGORE, FINITA), calcolato dal DB dalle
#    date in una sede sola (`vendite.fn_listino_versione_stato_visibile`, D-4 di
#    brief-db-listino-versione-chiusa-dalle-date). `stato` resta il codice del
#    documento: lo legge chi chiede il passaggio, non chi mostra la versione.
# ⭐ `chiusura_programmata`: la versione e' attivata, non e' finita e ha la fine
#    scritta. Finita non e' piu' «programmata»: lo dice `stato_visibile`.
#    ⚠️ «Attivata» si scrive `NOT iniziale`, mai col codice: una versione finita
#    resta attivata, la fine la dicono le date (il codice CHIUSA e' ritirato).
_SELECT_VERSIONE = f"""
    SELECT
        v.id,
        v.listino_id,
        v.codice_versione,
        v.valido_dal,
        v.valido_al,
        s.codice_interno AS stato,
        sv.codice AS stato_visibile,
        sv.ordine AS stato_visibile_ordine,
        v.meta,
        v.attivo,
        v.data_insert,
        v.user_insert,
        v.data_update,
        v.user_update,
        (
            SELECT COUNT(*)
              FROM vendite.listini_righe r
             WHERE r.listino_versione_id = v.id
        ) + (
            SELECT COUNT(DISTINCT lrc.articolo_padre_id)
              FROM vendite.listini_righe_componenti lrc
             WHERE lrc.listino_versione_id = v.id
        ) AS righe_count,
        ARRAY(
            SELECT ap.action_key
              FROM script.fn_doc_azioni_permesse(
                       '{TESTATA_LISTINI_VERSIONI}'::regclass, v.stato_doc_listino_versione_id) ap
             ORDER BY ap.action_key
        ) AS azioni_permesse,
        az.attivazione_blocco_reason,
        az.attivazione_blocco_reason_key,
        az.eliminazione_blocco_reason,
        az.eliminazione_blocco_reason_key,
        az.chiusura_blocco_reason,
        az.chiusura_blocco_reason_key,
        az.aggiunta_riga_blocco_reason,
        az.aggiunta_riga_blocco_reason_key,
        az.variazione_blocco_reason,
        az.variazione_blocco_reason_key,
        az.prezzi_bundle_blocco_reason,
        az.prezzi_bundle_blocco_reason_key,
        az.periodicita_kit_blocco_reason,
        az.periodicita_kit_blocco_reason_key,
        (NOT s.iniziale AND v.valido_al IS NOT NULL
            AND NOT script.fn_validita_finita(v.valido_al)) AS chiusura_programmata
      FROM vendite.listini_versioni v
      JOIN config.stati_doc_listino_versioni s ON s.id = v.stato_doc_listino_versione_id
     CROSS JOIN LATERAL vendite.fn_listino_versione_stato_visibile(
                    v.stato_doc_listino_versione_id, v.valido_dal, v.valido_al) sv
      LEFT JOIN vendite.vw_listini_versioni_azioni az ON az.versione_id = v.id
"""  # noqa: S608 — costante di modulo TESTATA_LISTINI_VERSIONI


# `attivo` e' NUCLEO: lo stato ordina sempre. Aggiunta in anticipo sul seed
# della lista listini (passata unica 2026-08-01, richiesta del team DB).
LISTINI_ORDER_COLUMNS: dict[str, str] = {
    "codice": "l.codice",
    "descrizione": "l.descrizione",
    "utility_descrizione": "u.descrizione",
    "tipologia_descrizione": "lt.descrizione",
    "attivo": "l.attivo",
    "data_insert": "l.data_insert",
    "data_update": "l.data_update",
    # Dalla regola del DB (`_FN_SCADENZA`): NULL = non in scadenza, cioe' la
    # scadenza piu' lontana. Il vuoto va come il massimo, e lo dichiara il
    # catalogo (`ui.lista_colonna.vuoto_ordinato_come_massimo`, D-5 di
    # brief-db-lista-colonna-vuoto-in-ordine), non questa whitelist.
    "giorni_alla_scadenza": "s.giorni_rimanenti",
}

# ⭐ «In scadenza senza successore» la dice il DB, una volta per query
#    (`vendite.fn_listini_in_scadenza_senza_successore`, 20261031-27,
#    brief-db-liste-datatable-grezze-secondo-giro §7.2): una riga per versione
#    in vigore che scade entro N giorni, N dal parametro
#    `LISTINI_SCADENZA_PREAVVISO_GIORNI`. La leggono la lista listini (colonna e
#    filtro, che e' anche il conteggio del badge) e la lista versioni.
#    ⛔ Fino al 2026-10-31 la regola era una query di questo repository
#    (`listini_in_scadenza`), con N in DUE default (15 nel FE e nel service):
#    ritirata nello stesso giro.
_FN_SCADENZA = "vendite.fn_listini_in_scadenza_senza_successore()"

# Whitelist ORDER BY della lista versioni di un listino (`vendite.listini_versioni`,
# 112): sulle colonne della subquery `x` (`_SELECT_VERSIONE`) e sulla regola
# della scadenza `sc`. Le chiavi sono i `campo_sorgente` del catalogo.
VERSIONI_ORDER_COLUMNS: dict[str, str] = {
    "codice_versione": "x.codice_versione",
    "valido_dal": "x.valido_dal",
    # Fine vuota = validita' infinita: la versione aperta e' la piu' lontana.
    # Il vuoto va come il massimo, e lo dichiara il catalogo
    # (`ui.lista_colonna.vuoto_ordinato_come_massimo`), non questa whitelist.
    "valido_al": "x.valido_al",
    "righe_count": "x.righe_count",
    # La cella mostra lo stato visibile, quindi si ordina per il suo ordine
    # (in bozza, futura, in vigore, finita).
    "stato_visibile": "x.stato_visibile_ordine",
    # NULL = non in scadenza: come `valido_al`, lo dichiara il catalogo.
    "giorni_alla_scadenza": "sc.giorni_rimanenti",
}

LISTINO_CREATE_COLUMNS: dict[str, str] = {
    "codice": "text",
    "descrizione": "text",
    "utility_id": "int",
    "tipologia_id": "int",
    "emittente_soggetto_ruolo_id": "int",
    "meta": "jsonb",
    "attivo": "bool",
}

LISTINO_UPDATE_COLUMNS: dict[str, str] = {
    key: value for key, value in LISTINO_CREATE_COLUMNS.items() if key != "codice"
}

VERSIONE_CREATE_COLUMNS: dict[str, str] = {
    "codice_versione": "text",
    "valido_dal": "date",
    "valido_al": "date",
    "meta": "jsonb",
    "attivo": "bool",
}

VERSIONE_UPDATE_COLUMNS: dict[str, str] = dict(VERSIONE_CREATE_COLUMNS)

RIGA_CREATE_COLUMNS: dict[str, str] = {
    "articolo_id": "uuid",
    "uom_id": "int",
    "prezzo": "numeric",
    # La periodicita' del canone (G-0-bis, `20261029-11`): FK verso
    # `config.periodicita`. Sulla quota fissa e' la periodicita' con cui si
    # addebita; altrove e' la proposta che l'ADESIONE eredita.
    "periodicita": "text",
    "meta": "jsonb",
    "attivo": "bool",
}

RIGA_UPDATE_COLUMNS: dict[str, str] = {
    key: value for key, value in RIGA_CREATE_COLUMNS.items() if key not in {"articolo_id", "uom_id"}
}

# Whitelist ORDER BY delle righe di versione listino: chiave = `campo_sorgente`
# inviato dal frontend, valore = **alias di output** della SELECT.
#
# ⚠️ Alias di output e non colonne qualificate, perche' `list_righe` e' una
# `UNION ALL` (righe standalone + compositi bundle): dopo una UNION l'ORDER BY
# vede solo i nomi proiettati, non le tabelle delle due gambe.
#
# 🔴 Rimosse il 2026-08-03: `billing_account_codice`, `billing_account_descrizione`
# e `utility_descrizione`. Puntavano agli alias `ba`, `srd_ba` e `cu`, che non
# esistono nel FROM da quando il cleanup v5 (F1-DB-25) ha tolto quelle
# dimensioni da `listini_righe`. Non erano frecce morte che ripiegano in
# silenzio: erano **500** (`elemento FROM per la tabella "ba" mancante`) per
# chiunque le inviasse. Il commento del metodo diceva gia' che i parametri
# erano ignorati; la whitelist non era stata ripulita.
RIGHE_ORDER_COLUMNS: dict[str, str] = {
    "articolo_codice": "articolo_codice",
    "articolo_descrizione": "articolo_descrizione",
    "uom_codice": "uom_codice",
    "prezzo": "prezzo",
    "iva_aliquota": "iva_aliquota",
    "attivo": "attivo",
}


# Cosa si PUO' cercare; cosa si cerca lo dice il catalogo (`add_ricerca_full_condition`).
# ⭐ 2026-09-24 (brief-be-ricerca-full-liste-residue §7-bis, passo 7): le due
#    liste cercavano senza che il catalogo lo dichiarasse; il seed del team DB
#    ha acceso le colonne e la ricerca passa dal BB. ⛔ Ritirato nello stesso
#    giro `_append_ilike_search`, copia identica di quello di catalogo: niente
#    escape di `%`/`_`, niente strip, e un elenco di colonne cablato che il
#    pannello admin non poteva spegnere.
_RICERCA_LISTINI = RicercaFull("vendite.listini", ("codice", "descrizione"))
_RICERCA_VERSIONI = RicercaFull("vendite.listini_versioni", ("codice_versione",))

# ⭐ Forma a tupla sull'alias `unione`, e NON due mappe per le due gambe della
#    `UNION ALL` (`ad.*` e `adc.*`): la condizione si applica ai nomi che la
#    lista MOSTRA (`articolo_codice`, `articolo_descrizione`), sulla CTE, UNA
#    volta. Due dichiarazioni per gamba sarebbero due copie che possono
#    divergere — una riga standalone trovata e il composito con lo stesso
#    articolo no — e due letture del catalogo per ricerca.
_RICERCA_LISTINI_RIGHE = RicercaFull(
    "vendite.listini_righe", ("articolo_codice", "articolo_descrizione"),
)


class ListiniRepository:
    """Repository SQL per listini, versioni, righe (F2-BE-13: rimosso CRUD associazioni)."""

    # Scopo: Restituisce l'elenco listini con filtri opzionali, count e ordinamento whitelist.
    def list_listini(
        self,
        *,
        utility_id: int | None,
        tipologia_id: int | None,
        attivo: bool | None,
        search: str | None,
        order_by: str,
        order_dir: str | None,
        limit: int,
        offset: int,
        in_scadenza: bool | None = None,
    ) -> tuple[list[dict[str, Any]], int]:
        safe_limit, safe_offset = limiti_pagina(limit, offset)
        # BB `sql_order_clause` (NULL come valore minimo, tiebreak `l.id`
        # allineato). Rigido: il service ha gia' validato `order_by`/`order_dir`
        # contro la stessa whitelist, un valore estraneo qui e' un errore.
        ordinamento = sql_order_clause(
            order_by, order_dir,
            colonne=LISTINI_ORDER_COLUMNS, default="l.codice", tiebreak="l.id",
        )

        conditions: list[str] = []
        params: list[Any] = []

        if utility_id is not None:
            conditions.append("l.utility_id = %s")
            params.append(utility_id)
        if tipologia_id is not None:
            conditions.append("l.tipologia_id = %s")
            params.append(tipologia_id)
        if attivo is not None:
            conditions.append("l.attivo = %s")
            params.append(attivo)
        if in_scadenza is not None:
            conditions.append("s.listino_id IS NOT NULL" if in_scadenza else "s.listino_id IS NULL")
        # ⚠️ Una condizione sola per le DUE query (conteggio e pagina): stessi
        #    `conditions`/`params`, quindi il totale non puo' descrivere un
        #    perimetro diverso dalle righe. Il 400 sotto soglia resta nella view
        #    (brief §6, decisione aperta): qui il BB non vede mai un termine corto.
        add_ricerca_full_condition(conditions, params, search, _RICERCA_LISTINI, alias="l")
        where_clause = ("WHERE " + " AND ".join(conditions)) if conditions else ""

        # La regola della scadenza entra nel conteggio solo se la filtra: la
        # pagina la legge comunque (proietta `giorni_alla_scadenza`), il totale
        # senza filtro non ne dipende — la funzione da' al piu' una riga per
        # listino (la sola versione in vigore), il LEFT JOIN non moltiplica.
        join_scadenza_count = (
            f"LEFT JOIN {_FN_SCADENZA} s ON s.listino_id = l.id" if in_scadenza is not None else ""
        )
        count_sql = f"""
            SELECT COUNT(*)
              FROM vendite.listini l
              LEFT JOIN config.utilities u ON u.id = l.utility_id
              LEFT JOIN config.listini_tipologie lt ON lt.id = l.tipologia_id
              {join_scadenza_count}
            {where_clause}
        """  # noqa: S608 — WHERE da clausole letterali/BB add_ricerca_full_condition, ORDER BY da whitelist LISTINI_ORDER_COLUMNS, valori come parametri
        data_sql = f"""
            SELECT
                l.id,
                l.codice,
                l.descrizione,
                l.utility_id,
                u.codice AS utility_codice,
                u.descrizione AS utility_descrizione,
                l.tipologia_id,
                lt.codice AS tipologia_codice,
                lt.descrizione AS tipologia_descrizione,
                l.meta,
                l.attivo,
                l.data_insert,
                l.user_insert,
                l.data_update,
                l.user_update,
                (
                    SELECT COUNT(*)
                      FROM vendite.listini_versioni v
                     WHERE v.listino_id = l.id
                ) AS versioni_count,
                s.giorni_rimanenti AS giorni_alla_scadenza
              FROM vendite.listini l
              LEFT JOIN config.utilities u ON u.id = l.utility_id
              LEFT JOIN config.listini_tipologie lt ON lt.id = l.tipologia_id
              LEFT JOIN {_FN_SCADENZA} s ON s.listino_id = l.id
            {where_clause}
             ORDER BY {ordinamento}
             LIMIT %s OFFSET %s
        """  # noqa: S608 — WHERE da clausole letterali/BB add_ricerca_full_condition, ORDER BY da whitelist LISTINI_ORDER_COLUMNS, valori come parametri

        with connection.cursor() as cursor:
            cursor.execute(count_sql, params)
            row = cursor.fetchone()
            assert row is not None
            total_count = int(row[0])

            cursor.execute(data_sql, params + [safe_limit, safe_offset])
            results = rows_to_list(cursor)

        return results, total_count

    # Scopo: Restituisce il dettaglio singolo del listino con metadati aggregati minimi.
    def get_listino(self, listino_id: int) -> dict[str, Any] | None:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT
                    l.id,
                    l.codice,
                    l.descrizione,
                    l.utility_id,
                    u.codice AS utility_codice,
                    u.descrizione AS utility_descrizione,
                    l.tipologia_id,
                    lt.codice AS tipologia_codice,
                    lt.descrizione AS tipologia_descrizione,
                    l.meta,
                    l.attivo,
                    l.data_insert,
                    l.user_insert,
                    l.data_update,
                    l.user_update,
                    (
                        SELECT COUNT(*)
                          FROM vendite.listini_versioni v
                         WHERE v.listino_id = l.id
                    ) AS versioni_count,
                    -- ⭐ Un listino con storia (una versione attivata)
                    --    non si spegne col flag: si spegne con la fine validita'
                    --    della versione (decisione di Tid, 2026-10-21; il DB
                    --    rifiuta con E_LISTINO_CON_STORIA_NON_SPEGNIBILE). La
                    --    regola e' del DB e si LEGGE da li', non si ricopia qui:
                    --    il drawer mostra il toggle solo se e' falso.
                    vendite.fn_listino_ha_storia(l.id) AS ha_storia
                  FROM vendite.listini l
                  LEFT JOIN config.utilities u ON u.id = l.utility_id
                  LEFT JOIN config.listini_tipologie lt ON lt.id = l.tipologia_id
                 WHERE l.id = %s
                """,
                [listino_id],
            )
            return row_to_dict(cursor)

    # Scopo: I listini che un contratto o un'offerta di questa utility e di
    #        questo emittente (`emittente_fiscale_id`, PK) puo' scegliere, per la
    #        tendina del form: `vendite.fn_listini_selezionabili`, il predicato
    #        del guard del documento (`script.fn_check_listino_documento`),
    #        quindi la tendina non propone cio' che il DB rifiuta (F-2 di
    #        brief-db-offerta-emissione-ed-erogazione). Sui VALORI del form: in
    #        creazione il documento non esiste. Non filtra sulla versione (in
    #        bozza un listino senza versione in vigore si sceglie: lo rifiutano
    #        attivazione ed emissione). Utility o emittente `None`: nessun
    #        listino. Forma `{id, codice, descrizione}`, ordinata dal DB.
    def list_lookup_selezionabili(
        self, utility_id: int | None, emittente_fiscale_id: int | None,
    ) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT id, codice, descrizione
                  FROM vendite.fn_listini_selezionabili(%s, %s)
                """,
                [utility_id, emittente_fiscale_id],
            )
            return [
                {"id": int(row[0]), "codice": row[1], "descrizione": row[2]}
                for row in cursor.fetchall()
            ]

    # Scopo: Inserisce il listino usando solo colonne write ammesse.
    def create_listino(self, data: dict[str, Any]) -> int:
        # BB `execute_dynamic_insert`: whitelist RIGIDA sulle chiavi di
        # LISTINO_CREATE_COLUMNS (payload vuoto o chiave estranea -> ValueError).
        riga = execute_dynamic_insert(
            "vendite.listini", data, allowed=LISTINO_CREATE_COLUMNS,
        )
        return int(riga["id"])

    # Scopo: Aggiorna il listino sui soli campi forniti nel payload.
    def update_listino(self, listino_id: int, data: dict[str, Any]) -> bool:
        if not data:
            return False
        set_clause, params = sql_set_clause(data, allowed=LISTINO_UPDATE_COLUMNS)
        params.append(listino_id)

        with connection.cursor() as cursor:
            cursor.execute(
                f"""
                UPDATE vendite.listini
                   SET {set_clause}
                 WHERE id = %s
                """,  # noqa: S608 — SET dal BB sql_set_clause su whitelist *_UPDATE_COLUMNS, valori come parametri
                params,
            )
            return cursor.rowcount > 0

    # Scopo: Elimina un listino. Usato solo quando il listino non ha figli
    #        (zero versioni): il guard di counts e' nel service.
    def delete_listino(self, listino_id: int) -> bool:
        with connection.cursor() as cursor:
            cursor.execute(
                "DELETE FROM vendite.listini WHERE id = %s",
                [listino_id],
            )
            return cursor.rowcount > 0

    # Scopo: La pagina delle versioni di un listino (lista `vendite.listini_versioni`,
    #        112): colonne di `_SELECT_VERSIONE`, piu' `giorni_alla_scadenza` dalla
    #        regola del DB (`_FN_SCADENZA`, NULL = non in scadenza). Ricerca dal
    #        catalogo, ordinamento dalla whitelist, spareggio sull'id.
    # ⚠️ `_SELECT_VERSIONE` sta in una subquery: il suo alias `s` e' lo stato, e
    #    `righe_count` e' un'espressione che l'ORDER BY vede solo come colonna
    #    di `x`. Fino al 2026-10-31 la lista era la collezione intera
    #    (`list_versioni`, che resta per il dettaglio del listino e i default
    #    della nuova versione).
    def list_versioni_pagina(
        self,
        listino_id: int,
        *,
        search: str | None = None,
        order_by: str | None = None,
        order_dir: str | None = None,
        limit: int = DEFAULT_LIMIT,
        offset: int = 0,
    ) -> tuple[list[dict[str, Any]], int]:
        safe_limit, safe_offset = limiti_pagina(limit, offset)
        conditions: list[str] = ["v.listino_id = %s"]
        params: list[Any] = [listino_id]
        add_ricerca_full_condition(conditions, params, search, _RICERCA_VERSIONI, alias="v")
        ordinamento = sql_order_clause(
            order_by, order_dir,
            colonne=VERSIONI_ORDER_COLUMNS, default="x.valido_dal", default_desc=True,
            tiebreak="x.id",
        )
        data_sql = f"""
            SELECT x.*,
                   sc.giorni_rimanenti AS giorni_alla_scadenza,
                   COUNT(*) OVER () AS total_count
              FROM ({_SELECT_VERSIONE} WHERE {" AND ".join(conditions)}) x
              LEFT JOIN {_FN_SCADENZA} sc ON sc.versione_id = x.id
             ORDER BY {ordinamento}
             LIMIT %s OFFSET %s
        """  # noqa: S608 — WHERE da clausole letterali/BB add_ricerca_full_condition, ORDER BY da whitelist VERSIONI_ORDER_COLUMNS, valori come parametri
        return fetch_paged_with_total(data_sql, [*params, safe_limit, safe_offset])

    # Scopo: Tutte le versioni del listino, dalla piu' recente: per i
    #        consumatori che le leggono intere (dettaglio del listino, bozze
    #        esistenti nei default della nuova versione). Colonne di
    #        `_SELECT_VERSIONE`.
    def list_versioni(self, listino_id: int) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute(
                f"""
                {_SELECT_VERSIONE}
                 WHERE v.listino_id = %s
                 ORDER BY v.valido_dal DESC, v.id DESC
                """,
                [listino_id],
            )
            return rows_to_list(cursor)

    # Scopo: Restituisce il dettaglio singolo della versione verificando
    # l'appartenenza al listino. Stesse colonne di `list_versioni`.
    def get_versione(self, listino_id: int, versione_id: int) -> dict[str, Any] | None:
        with connection.cursor() as cursor:
            cursor.execute(
                f"""
                {_SELECT_VERSIONE}
                 WHERE v.listino_id = %s
                   AND v.id = %s
                """,
                [listino_id, versione_id],
            )
            return row_to_dict(cursor)

    # Scopo: Inserisce una nuova versione nel listino target.
    def create_versione(self, listino_id: int, data: dict[str, Any]) -> int:
        # `listino_id` e' la chiave del padre, fuori dal payload: la whitelist
        # la nomina esplicitamente accanto alle colonne del payload.
        riga = execute_dynamic_insert(
            "vendite.listini_versioni",
            {"listino_id": listino_id, **data},
            allowed={"listino_id", *VERSIONE_CREATE_COLUMNS},
        )
        return int(riga["id"])

    # Scopo: Aggiorna la versione mantenendo il perimetro del listino.
    def update_versione(self, listino_id: int, versione_id: int, data: dict[str, Any]) -> bool:
        if not data:
            return False
        set_clause, params = sql_set_clause(data, allowed=VERSIONE_UPDATE_COLUMNS)
        params.extend([listino_id, versione_id])

        with connection.cursor() as cursor:
            cursor.execute(
                f"""
                UPDATE vendite.listini_versioni
                   SET {set_clause}
                 WHERE listino_id = %s
                   AND id = %s
                """,  # noqa: S608 — SET dal BB sql_set_clause su whitelist *_UPDATE_COLUMNS, valori come parametri
                params,
            )
            return cursor.rowcount > 0

    # Scopo: Clona la versione dal verbo `vendite.fn_clona_versione_listino`
    #        (§16.14, C-1 = a: da qualunque stato): in una transazione la
    #        versione nuova dello stesso listino (nasce BOZZA), le righe attive
    #        della sorgente e i componenti attivi con la validita' ricalcolata
    #        sul periodo comune alla distinta e alla versione nuova. Prima della
    #        copia il primo motivo di `script.fn_check_versione_listino_clonabile`
    #        (D2: la copia non comincia prima della sorgente).
    #        ⛔ Ritirate il 2026-10-29 (BE-C1) le tre INSERT che il backend
    #        faceva da se': la stessa copia, ora nel DB.
    # Ritorna: {versione_id, righe_copiate, componenti_copiati,
    #        componenti_saltati, righe_saltate}.
    #        ⭐ Parametri espliciti e non un dict: attivo, meta e stato non si
    #        clonano, e una chiave in piu' non ha dove andare.
    def clone_versione(
        self,
        src_versione_id: int,
        *,
        codice_versione: str,
        valido_dal: date,
        valido_al: date | None,
    ) -> dict[str, Any]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT * FROM vendite.fn_clona_versione_listino(%s, %s, %s, %s)",
                [src_versione_id, codice_versione, valido_dal, valido_al],
            )
            result = row_to_dict(cursor)
            assert result is not None
            return result

    # Scopo: Elimina la versione dal verbo `vendite.fn_elimina_versione_listino`
    #        (§16.11): in una transazione la versione bloccata, prima il primo
    #        motivo di `script.fn_check_versione_listino_eliminabile` (non in
    #        bozza, citata da un documento), poi componenti, righe e versione.
    #        ⛔ Ritirata il 2026-10-29 (BE-E1) la cascata del backend: tre DELETE
    #        che fuori dalla BOZZA facevano rifiutare per primi i guard delle
    #        righe, col codice di un'altra regola (§16.8).
    # Ritorna: {versione_id, righe_eliminate, componenti_eliminati}.
    def delete_versione(self, versione_id: int) -> dict[str, Any]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT * FROM vendite.fn_elimina_versione_listino(%s)",
                [versione_id],
            )
            result = row_to_dict(cursor)
            assert result is not None
            return result

    # Scopo: Fissa (o toglie, `valido_al` None) la fine di una versione attivata
    #        dal verbo «Chiudi» `vendite.fn_programma_chiusura_versione_listino`
    #        (§16.14, C-2 = a): perimetro, il primo motivo di
    #        `script.fn_check_versione_listino_chiudibile` (in bozza, finita con
    #        una successiva, fine nel passato) sul campo `valido_al`, poi la fine
    #        con la porta aperta. Lo stato non cambia: finita la dicono le date.
    #        ⭐ Sull'ultima versione finita e' il «Prolunga» (D-2 di
    #        brief-db-listino-versione-chiusa-dalle-date): una riga che oggi non
    #        potrebbe starci la ferma, E_LISTINO_VERSIONE_RIAPERTURA_RIGA_NON_AMMESSA.
    #        ⛔ Il PATCH generico della fine di una ATTIVA lo rifiuta il DB
    #        (C-4 = a, E_LISTINO_VERSIONE_FINE_SOLO_DAL_VERBO).
    # Ritorna: {versione_id, valido_al_prima, valido_al_dopo}.
    def programma_chiusura(self, versione_id: int, valido_al: date | None) -> dict[str, Any]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT * FROM vendite.fn_programma_chiusura_versione_listino(%s, %s)",
                [versione_id, valido_al],
            )
            result = row_to_dict(cursor)
            assert result is not None
            return result

    # Scopo: Le versioni che l'attivazione di `versione_id` chiuderebbe, con la
    #        fine che prenderebbero: l'anteprima del dialogo di conferma (`dry_run`).
    #        Il lettore e' lo stesso che il verbo usa per chiuderle
    #        (`vendite.fn_versioni_listino_da_chiudere`, decisione D3 di
    #        sviluppo-listini-v2): quello che si mostra e' quello che si fa.
    #        Prima la regola era qui (`find_versioni_per_autoclose`), ritirata
    #        nel giro 12 (BE-L2).
    # Ritorna: [{versione_id, codice_versione, valido_dal, valido_al_prima, valido_al_dopo}].
    def versioni_da_chiudere(self, versione_id: int) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT * FROM vendite.fn_versioni_listino_da_chiudere(%s)",
                [versione_id],
            )
            return rows_to_list(cursor)

    # Scopo: Attiva la versione dal verbo `vendite.fn_attiva_versione_listino`
    #        (L-3, L-4, giro 12): decide lui, in una transazione — perimetro,
    #        passaggio e azione `attiva_listino`, i motivi che vietano (spenta,
    #        senza prezzi), la chiusura delle precedenti, lo stato attraverso la
    #        porta. Prima tutto questo era nel service (`_plan_versione_state_change`,
    #        `count_active_righe_versione`, `set_versione_valido_al`,
    #        `change_versione_state`), ritirati.
    # Ritorna: {versione_id, stato_precedente, stato_nuovo, versioni_chiuse}.
    def attiva_versione(self, versione_id: int) -> dict[str, Any]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT * FROM vendite.fn_attiva_versione_listino(%s)",
                [versione_id],
            )
            result = row_to_dict(cursor)
            assert result is not None
            return result

    # Scopo: L'anteprima dell'attivazione (`dry_run`): le versioni che il verbo
    #        chiuderebbe, lette PRIMA di chiamarlo, e poi il verbo stesso in un
    #        savepoint che si annulla. Cosi' l'anteprima rifiuta con gli stessi
    #        codici del gesto (spenta, senza prezzi, gia' attiva, azione
    #        `attiva_listino`) e niente resta scritto.
    #        ⚠️ Fino al 2026-10-28 l'anteprima leggeva il solo lettore: proponeva
    #        nel dialogo la chiusura delle precedenti per una versione che il
    #        verbo avrebbe poi rifiutato.
    #        ⭐ `stato_visibile`: lo stato con cui la versione resterebbe,
    #        letto DOPO il verbo e prima dell'annullamento. FINITA = la bozza ha
    #        gia' la fine nel passato, e il dialogo chiede una conferma in piu'
    #        (D-6 di brief-db-listino-versione-chiusa-dalle-date). La regola
    #        resta del DB: qui non si confrontano date.
    #        ⭐ `contratti_senza_prezzi`: chi la fine della versione lascia
    #        scoperto, letto anch'esso dopo il verbo (P-3).
    # Ritorna: {da_chiudere: le righe di `versioni_da_chiudere`, stato_visibile,
    #           contratti_senza_prezzi: {contratti, dal}}.
    def anteprima_attivazione(self, versione_id: int) -> dict[str, Any]:
        with transaction.atomic():
            da_chiudere = self.versioni_da_chiudere(versione_id)
            self.attiva_versione(versione_id)
            stato_visibile = self._stato_visibile(versione_id)
            senza_prezzi = self._contratti_senza_prezzi(versione_id)
            # ⚠️ Ultima istruzione del blocco: dentro un atomic marcato per il
            #    rollback Django vieta altre query.
            transaction.set_rollback(True)
        return {
            "da_chiudere": da_chiudere,
            "stato_visibile": stato_visibile,
            "contratti_senza_prezzi": senza_prezzi,
        }

    # Scopo: L'anteprima di «Chiudi» (`dry_run`), come quella dell'attivazione:
    #        il verbo in un savepoint che si annulla, e in mezzo il conto dei
    #        contratti che la fine nuova lascia senza prezzi (P-3).
    # Ritorna: {contratti, dal}.
    def anteprima_chiusura(self, versione_id: int, valido_al: date | None) -> dict[str, Any]:
        with transaction.atomic():
            self.programma_chiusura(versione_id, valido_al)
            senza_prezzi = self._contratti_senza_prezzi(versione_id)
            transaction.set_rollback(True)  # l'ultima istruzione, come sopra
        return senza_prezzi

    # Scopo: Quanti contratti restano senza prezzi dopo la fine della versione, e
    #        dal quale giorno: lo dice `vendite.fn_listino_contratti_senza_prezzi`
    #        (P-3 di brief-db-listino-versione-chiusa-dalle-date). Si chiama DOPO il
    #        verbo, nel suo savepoint: la fine e' quella che il verbo ha scritto.
    #        ⚠️ Conta i contratti che l'operatore vede (RLS).
    # Ritorna: {contratti, dal}; 0 e None se non ne resta nessuno.
    def _contratti_senza_prezzi(self, versione_id: int) -> dict[str, Any]:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT f.contratti, f.dal
                  FROM vendite.listini_versioni v
                 CROSS JOIN LATERAL vendite.fn_listino_contratti_senza_prezzi(v.id, v.valido_al) f
                 WHERE v.id = %s
                """,
                [versione_id],
            )
            result = row_to_dict(cursor)
        assert result is not None  # la funzione torna sempre una riga
        return result

    # Scopo: Il codice dello stato visibile di una versione, dalla sede del DB.
    def _stato_visibile(self, versione_id: int) -> str:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT sv.codice
                  FROM vendite.listini_versioni v
                 CROSS JOIN LATERAL vendite.fn_listino_versione_stato_visibile(
                                v.stato_doc_listino_versione_id, v.valido_dal, v.valido_al) sv
                 WHERE v.id = %s
                """,
                [versione_id],
            )
            row = cursor.fetchone()
        assert row is not None  # il verbo ha appena attivato questa versione
        return str(row[0])

    # Scopo: Restituisce le righe della versione listino con display fields
    #        articolo/UoM, paginazione server-side e search sull'articolo.
    #
    #        ⚠️ UNA lista sola (decisione Tid 2026-08-02): la SELECT e' una
    #        `UNION ALL` fra le righe standalone di `listini_righe` e i
    #        **compositi con prezzo bundle** aggregati da
    #        `listini_righe_componenti`. Prima i compositi arrivavano da un
    #        endpoint separato e il FE li concatenava DOPO la paginazione: con
    #        righe aggiunte a valle, `total` e numero di pagine mentivano.
    #        Ogni riga porta `is_composito` (discriminatore per il FE) e
    #        `row_key` (chiave stabile della DataTable: l'id per le standalone,
    #        `composito:<uuid>` per i padri, che non hanno un id di testata).
    def list_righe(
        self,
        listino_id: int,
        versione_id: int,
        *,
        search: str | None = None,
        attivo: bool | None = True,
        order_by: str = "articolo_descrizione",
        order_dir: str | None = "asc",
        limit: int = DEFAULT_LIMIT,
        offset: int = 0,
    ) -> tuple[list[dict[str, Any]], int]:
        safe_limit, safe_offset = limiti_pagina(limit, offset)
        # BB `sql_order_clause`, rigido come `list_listini`. Il default e'
        # l'ALIAS di uscita `articolo_descrizione`: dopo la UNION l'ORDER BY
        # vede solo i nomi proiettati — il vecchio ripiego `ad.descrizione`
        # avrebbe fatto fallire la query. Tiebreak `row_key` (chiave univoca
        # della riga, standalone o composito) allineato alla direzione.
        ordinamento = sql_order_clause(
            order_by, order_dir,
            colonne=RIGHE_ORDER_COLUMNS, default="articolo_descrizione",
            tiebreak="row_key",
        )

        conditions: list[str] = ["r.listino_versione_id = %s"]
        params: list[Any] = [versione_id]

        # Join guard: la versione deve appartenere al listino richiesto.
        join_guard_params: list[Any] = [listino_id]

        # ⛔ Niente filtro per billing_account/utility: le colonne sono state
        #    tolte da listini_righe (F1-DB-25), il contesto vive sul listino o
        #    sul contratto. Fino al 2026-10-20 i parametri restavano nella firma
        #    e venivano IGNORATI: un filtro accettato che non filtrava.
        if attivo is not None:
            conditions.append("r.attivo = %s")
            params.append(attivo)

        where_clause = "WHERE " + " AND ".join(conditions)

        from_clause = """
              FROM vendite.listini_righe r
              JOIN vendite.listini_versioni v
                ON v.id = r.listino_versione_id
               AND v.listino_id = %s
              LEFT JOIN catalogo.vw_articoli_dettaglio ad
                ON ad.id = r.articolo_id
              LEFT JOIN catalogo.unita_misura u
                ON u.id = r.uom_id
        """

        # ── Gamba 2: i compositi con prezzo bundle ────────────────────────
        # Stessi filtri della gamba standalone (guard listino↔versione; la
        # ricerca sta FUORI dalle gambe, sulla CTE `unione` — vedi
        # `_RICERCA_LISTINI_RIGHE`); `attivo` non e' una colonna di
        # `listini_righe_componenti` a livello di padre: il composito ESISTE
        # nella lista se ha almeno un componente attivo, quindi il filtro
        # `attivo=False` non ha compositi da mostrare.
        cond_comp: list[str] = ["lrc.listino_versione_id = %s", "lrc.attivo = TRUE"]
        params_comp: list[Any] = [versione_id]
        where_comp = "WHERE " + " AND ".join(cond_comp)
        # `attivo=False` chiede esplicitamente le righe disattivate: i compositi
        # non ne hanno, quindi la gamba si annulla invece di sporcare l'elenco.
        if attivo is False:
            cond_comp.append("FALSE")
            where_comp = "WHERE " + " AND ".join(cond_comp)

        # ── La ricerca libera: sulla UNIONE, cioe' su cio' che la lista mostra ─
        # ⭐ Il `WHERE` sta prima di `COUNT(*) OVER()`, quindi il totale conta
        #    le righe trovate e non l'intera versione. PostgreSQL spinge la
        #    condizione dentro le due gambe della `UNION ALL` (colonne del
        #    `GROUP BY` nella seconda): non si paga una scansione in piu'.
        cond_unione: list[str] = []
        params_unione: list[Any] = []
        add_ricerca_full_condition(
            cond_unione, params_unione, search, _RICERCA_LISTINI_RIGHE, alias="unione",
        )
        where_unione = ("WHERE " + " AND ".join(cond_unione)) if cond_unione else ""

        data_sql = f"""
            WITH unione AS (
                SELECT
                    r.id::text                          AS row_key,
                    FALSE                               AS is_composito,
                    r.id,
                    r.listino_versione_id,
                    r.articolo_id,
                    ad.codice                           AS articolo_codice,
                    ad.descrizione                      AS articolo_descrizione,
                    r.uom_id,
                    u.codice                            AS uom_codice,
                    u.descrizione                       AS uom_descrizione,
                    r.prezzo,
                    r.periodicita,
                    -- IVA dell'articolo (denormalizzata dal `vw_articoli_dettaglio`):
                    -- il FE mostra la colonna IVA per ogni riga (audit visivo +
                    -- coerenza padre-figlio nei bundle).
                    ad.iva_id,
                    ad.iva_codice,
                    ad.iva_aliquota_iva                 AS iva_aliquota,
                    NULL::bigint                        AS n_componenti_bundle,
                    r.meta,
                    r.attivo,
                    r.data_insert,
                    r.user_insert,
                    r.data_update,
                    r.user_update
                {from_clause}
                {where_clause}

                UNION ALL

                SELECT
                    'composito:' || lrc.articolo_padre_id::text AS row_key,
                    TRUE                                AS is_composito,
                    NULL::bigint                        AS id,
                    lrc.listino_versione_id,
                    lrc.articolo_padre_id               AS articolo_id,
                    adc.codice                          AS articolo_codice,
                    adc.descrizione                     AS articolo_descrizione,
                    NULL::bigint                        AS uom_id,
                    NULL::varchar                       AS uom_codice,
                    NULL::varchar                       AS uom_descrizione,
                    -- Il composito non ha un prezzo proprio: il suo valore e' la
                    -- somma dei componenti, mostrata come badge «N componenti».
                    NULL::numeric                       AS prezzo,
                    -- Il padre del kit non ha una riga di listino: la sua
                    -- periodicita' sta in `vendite.listini_kit` (D-2-bis (B)).
                    lk.periodicita                      AS periodicita,
                    adc.iva_id,
                    adc.iva_codice,
                    adc.iva_aliquota_iva                AS iva_aliquota,
                    COUNT(*)                            AS n_componenti_bundle,
                    NULL::jsonb                         AS meta,
                    TRUE                                AS attivo,
                    MIN(lrc.data_insert)                AS data_insert,
                    MIN(lrc.user_insert)                AS user_insert,
                    MAX(lrc.data_update)                AS data_update,
                    NULL::text                          AS user_update
                  FROM vendite.listini_righe_componenti lrc
                  JOIN vendite.listini_versioni vc
                    ON vc.id = lrc.listino_versione_id
                   AND vc.listino_id = %s
                  LEFT JOIN catalogo.vw_articoli_dettaglio adc
                    ON adc.id = lrc.articolo_padre_id
                  LEFT JOIN vendite.listini_kit lk
                    ON lk.listino_versione_id = lrc.listino_versione_id
                   AND lk.articolo_padre_id = lrc.articolo_padre_id
                {where_comp}
                 GROUP BY lrc.articolo_padre_id, lrc.listino_versione_id,
                          adc.codice, adc.descrizione, adc.iva_id,
                          adc.iva_codice, adc.iva_aliquota_iva, lk.periodicita
            )
            SELECT unione.*,
                   COUNT(*) OVER() AS total_count,
                   -- ⭐ Perche' la riga non si modifica ne' si elimina
                   --    (`MODIFICA_RIGA_LISTINO`) e perche' non si rettifica
                   --    (`RETTIFICA_RIGA_LISTINO`, il verbo
                   --    `vendite.fn_rettifica_riga_listino`): la superficie delle
                   --    righe, il primo motivo delle due `fn_check` che il guard
                   --    e il verbo sollevano (brief-db-stati-documento-dal-
                   --    vocabolario §6.27, §6.28). NULL = il gesto e' ammesso.
                   --    Il composito non ha una riga di listino (`id` NULL): i
                   --    suoi prezzi hanno la superficie della versione
                   --    (`prezzi_bundle_blocco_*`).
                   -- ⚡ Una sottoquery per colonna nella lista di uscita, non
                   --    una JOIN: PostgreSQL le valuta DOPO `ORDER BY … LIMIT`,
                   --    quindi le `fn_check` girano per le sole righe della
                   --    pagina e non per l'intera versione.
                   (SELECT az.modifica_blocco_reason
                      FROM vendite.vw_listini_righe_azioni az
                     WHERE az.listino_riga_id = unione.id) AS modifica_blocco_reason,
                   (SELECT az.modifica_blocco_reason_key
                      FROM vendite.vw_listini_righe_azioni az
                     WHERE az.listino_riga_id = unione.id) AS modifica_blocco_reason_key,
                   (SELECT az.rettifica_blocco_reason
                      FROM vendite.vw_listini_righe_azioni az
                     WHERE az.listino_riga_id = unione.id) AS rettifica_blocco_reason,
                   (SELECT az.rettifica_blocco_reason_key
                      FROM vendite.vw_listini_righe_azioni az
                     WHERE az.listino_riga_id = unione.id) AS rettifica_blocco_reason_key
              FROM unione
            {where_unione}
             ORDER BY {ordinamento}
             LIMIT %s OFFSET %s
        """  # noqa: S608 — ordinamento dal BB sql_order_clause su whitelist RIGHE_ORDER_COLUMNS

        # L'ordine dei parametri segue il testo SQL: gamba 1 (join_guard +
        # where), gamba 2 (join_guard + where), la ricerca sulla unione, poi
        # la paginazione.
        data_params = (
            join_guard_params + params
            + join_guard_params + params_comp
            + params_unione
            + [safe_limit, safe_offset]
        )

        # Righe e totale da `COUNT(*) OVER()`: una sola valutazione della union
        # invece di count + data separati; oltre l'ultima pagina il BB rilegge
        # la prima riga per il totale vero.
        return fetch_paged_with_total(data_sql, data_params, offset=safe_offset)

    # Scopo: Restituisce il dettaglio singolo della riga prezzo in perimetro listino/versione.
    def get_riga(self, listino_id: int, versione_id: int, riga_id: int) -> dict[str, Any] | None:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT
                    r.id,
                    r.listino_versione_id,
                    r.articolo_id,
                    r.uom_id,
                    r.prezzo,
                    r.periodicita,
                    r.meta,
                    r.attivo,
                    r.data_insert,
                    r.user_insert,
                    r.data_update,
                    r.user_update
                  FROM vendite.listini_righe r
                  JOIN vendite.listini_versioni v
                    ON v.id = r.listino_versione_id
                   AND v.listino_id = %s
                 WHERE r.listino_versione_id = %s
                   AND r.id = %s
                """,
                [listino_id, versione_id, riga_id],
            )
            return row_to_dict(cursor)

    # Scopo: Inserisce una riga prezzo nella versione target.
    def create_riga(self, versione_id: int, data: dict[str, Any]) -> int:
        riga = execute_dynamic_insert(
            "vendite.listini_righe",
            {"listino_versione_id": versione_id, **data},
            allowed={"listino_versione_id", *RIGA_CREATE_COLUMNS},
        )
        return int(riga["id"])

    # Scopo: Aggiorna una riga prezzo nel perimetro listino/versione.
    def update_riga(self, listino_id: int, versione_id: int, riga_id: int, data: dict[str, Any]) -> bool:
        if not data:
            return False
        set_clause, params = sql_set_clause(data, allowed=RIGA_UPDATE_COLUMNS)
        params.extend([listino_id, versione_id, riga_id])

        with connection.cursor() as cursor:
            cursor.execute(
                f"""
                UPDATE vendite.listini_righe r
                   SET {set_clause}
                  FROM vendite.listini_versioni v
                 WHERE r.listino_versione_id = v.id
                   AND v.listino_id = %s
                   AND r.listino_versione_id = %s
                   AND r.id = %s
                """,  # noqa: S608 — SET dal BB sql_set_clause su whitelist *_UPDATE_COLUMNS, valori come parametri
                params,
            )
            return cursor.rowcount > 0

    # Scopo: Elimina una riga prezzo mantenendo il check di appartenenza gerarchica.
    def delete_riga(self, listino_id: int, versione_id: int, riga_id: int) -> bool:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                DELETE FROM vendite.listini_righe r
                 USING vendite.listini_versioni v
                 WHERE r.listino_versione_id = v.id
                   AND v.listino_id = %s
                   AND r.listino_versione_id = %s
                   AND r.id = %s
                """,
                [listino_id, versione_id, riga_id],
            )
            return cursor.rowcount > 0

    # ⛔ `get_articolo_uom_validation` ritirato il 2026-11-11 (BE22 di
    #    brief-db-revisione-catalogo): la regola dell'unita' e' del DB, per tutto
    #    il periodo della versione (vedi `listini_service`).

    # Scopo: La «Rettifica» di una riga di listino, dal verbo
    #        `vendite.fn_rettifica_riga_listino` (giro 6f-ter, BE-L3): torna la
    #        riga, il prezzo di prima e quello nuovo (alla scala della colonna),
    #        e il motivo. Il chiamante tiene la transazione.
    def rettifica_riga(self, riga_id: int, prezzo: Decimal, motivo: str | None) -> dict[str, Any]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT * FROM vendite.fn_rettifica_riga_listino(%s, %s, %s)",
                [riga_id, prezzo, motivo],
            )
            result = row_to_dict(cursor)
            assert result is not None
            return result

    # Scopo: Il verbo della variazione percentuale dei prezzi di una versione,
    #        `vendite.fn_varia_prezzi_versione_listino` (BE-L7): anteprima e gesto
    #        nella stessa chiamata, che si distinguono solo per `dry_run`.
    #        Una riga per riga presa, ordinata per codice articolo; nel gesto
    #        `prezzo_nuovo` e' il prezzo salvato.
    # ⚠️ Tutto il contratto sta nel verbo: «solo in bozza» (anche a righe zero
    #    e in anteprima), intervalli di percentuale e decimali, perimetro, e la
    #    traccia in `meta.variazioni_percentuali[]` della versione. Qui non si
    #    ricopia niente.
    # ⚠️ `filtro_articoli`: `None` prende tutte le righe attive, `[]` nessuna.
    def varia_prezzi_versione(
        self,
        versione_id: int,
        variazione_pct: Decimal,
        decimali: int,
        filtro_articoli: list[UUID] | None,
        *,
        dry_run: bool,
    ) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT listino_riga_id, articolo_id, articolo_codice,
                       articolo_descrizione, prezzo_precedente, prezzo_nuovo
                  FROM vendite.fn_varia_prezzi_versione_listino(
                           %s, %s, %s, %s::uuid[], %s)
                """,
                [
                    versione_id, variazione_pct, decimali,
                    None if filtro_articoli is None else [str(a) for a in filtro_articoli],
                    dry_run,
                ],
            )
            return rows_to_list(cursor)

    # Scopo: Restituisce le tipologie listino ammesse per una utility, leggendo
    #        la matrice config.listini_tipologie_utilities (solo righe attive).
    def list_tipologie_per_utility(self, utility_id: int) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT
                    lt.id,
                    lt.codice,
                    lt.descrizione,
                    lt.e_consumo,
                    lt.e_quota_fissa,
                    lt.e_imposta,
                    lt.e_onere,
                    lt.e_prodotto,
                    lt.e_servizio,
                    lt.ordinamento
                  FROM config.listini_tipologie lt
                  JOIN config.listini_tipologie_utilities m
                    ON m.tipologia_id = lt.id
                 WHERE m.utility_id = %s
                   AND m.attivo = true
                   AND lt.attivo = true
                 ORDER BY lt.ordinamento, lt.descrizione
                """,
                [utility_id],
            )
            return rows_to_list(cursor)

    # ══════════════════════════════════════════════════════════
    #  BUNDLE componenti (modello unificato BoM 2026-05-13)
    # ══════════════════════════════════════════════════════════
    #
    # Tabella `vendite.listini_righe_componenti`: una riga = "in questa
    # versione listino, il componente X del padre composito Y ha prezzo Z".
    # Il prezzo padre composito NON e' un dato di listino (e' SUM dei
    # componenti via resolver bundle-aware); listini_righe diretti su
    # padre composito sono vietati (trigger 20260513-04).
    #
    # API repo: 2 metodi
    #   (l'elenco dei padri compositi con prezzo bundle NON e' piu' un metodo
    #    a se': dal 2026-08-03 e' la seconda gamba della UNION in `list_righe`,
    #    perche' righe standalone e compositi sono UNA lista sola e devono
    #    essere paginati e contati insieme)
    #   - list_bundle_preview(versione_id, padre_id):
    #     i legami della distinta nel PERIODO della versione LEFT JOIN i
    #     prezzi gia' definiti, per il Dialog (scrittura e sola lettura)
    #   - upsert_bundle(versione_id, padre_id, rows, validita_versione):
    #     batch INSERT/UPDATE/soft-delete delle righe bundle per quel
    #     padre, in transazione atomica.

    # Scopo: Lista articoli compositi che hanno almeno 1 riga in
    # `listini_righe_componenti` attiva per la versione data. Usata dal
    # FE per popolare la sezione "Prezzi bundle compositi" del drawer
    # versione listino. Una riga per padre, con conteggio componenti
    # definiti + codice/descrizione articolo padre.
    #
    # Nota: NON proiettiamo un totale bundle qui. Il totale corretto e'
    # SUM(prezzo_componente * coeff_qta) dai dati BoM (articoli_componenti)
    # — un SUM(lrc.prezzo) puro sarebbe fuorviante perche' ignora i
    # coefficienti. Il totale per padre vive nel preview del Dialog detail
    # (`list_bundle_preview`) dove abbiamo accesso a `ac.coeff_qta`.

    # Scopo: Il KIT sulla versione di listino (`vendite.listini_kit`, D-2-bis
    #        (B)): la periodicita' con cui si addebita a canone. Una riga per
    #        (versione, kit): con una periodicita' si scrive (INSERT o UPDATE
    #        sulla chiave `uq_listini_kit_versione_articolo`), con `None` si
    #        toglie. Solo in bozza, solo su un composito: lo dice il guard DB
    #        (`trgfn_listini_kit_guard`).
    # Ritorna: la periodicita' scritta (None se tolta).
    def salva_kit_periodicita(
        self, *, versione_id: int, articolo_padre_id: str, periodicita: str | None,
    ) -> str | None:
        with connection.cursor() as cursor:
            if periodicita is None:
                self._elimina_kit(cursor, versione_id, articolo_padre_id)
                return None
            cursor.execute(
                """
                INSERT INTO vendite.listini_kit
                       (listino_versione_id, articolo_padre_id, periodicita)
                VALUES (%s, %s::uuid, %s)
                ON CONFLICT (listino_versione_id, articolo_padre_id)
                DO UPDATE SET periodicita = EXCLUDED.periodicita
                RETURNING periodicita
                """,
                [versione_id, str(articolo_padre_id), periodicita],
            )
            row = cursor.fetchone()
            assert row is not None
            return row[0]

    # Scopo: Toglie il kit dalla versione (la sua periodicita'): con i prezzi
    #        del bundle se ne va anche lui, o resterebbe un kit senza prezzo.
    #        Idempotente.
    def elimina_kit(self, *, versione_id: int, articolo_padre_id: str) -> int:
        with connection.cursor() as cursor:
            return self._elimina_kit(cursor, versione_id, articolo_padre_id)

    @staticmethod
    def _elimina_kit(cursor: Any, versione_id: int, articolo_padre_id: str) -> int:
        cursor.execute(
            """
            DELETE FROM vendite.listini_kit
             WHERE listino_versione_id = %s
               AND articolo_padre_id = %s::uuid
            """,
            [versione_id, str(articolo_padre_id)],
        )
        return cursor.rowcount

    # Scopo: I componenti del kit NELLA VERSIONE, coi prezzi bundle gia'
    #        definiti: una riga per LEGAME della distinta il cui periodo tocca
    #        quello della versione (2026-12-13).
    # ⛔ Fino al 2026-12-13 leggeva la distinta di OGGI
    #    (`fn_distinta_alla_data(padre, oggi)`). Una versione non e' un giorno:
    #    nel suo periodo un legame si puo' chiudere e il suo successore
    #    cominciare (distinta-dei-kit §4.1), e la versione ha un prezzo per
    #    ciascuno (`upsert_bundle_componenti` ne scrive uno per ogni legame che
    #    tocca il periodo della versione). Con la distinta di oggi una bozza futura
    #    non mostrava i legami che cominciano dopo oggi, una versione finita
    #    perdeva quelli finiti, e il salvataggio — tabula rasa sul padre —
    #    disattivava in silenzio i prezzi dei legami che il dialog non aveva.
    #    ⚠️ Non e' la domanda di `fn_distinta_alla_data` («di che cosa e'
    #    fatto il kit a una data»): qui la domanda e' su un periodo, e il DB
    #    non ha ancora una sede per lei. ⏭️ Il filtro `attivo` + `validita &&`
    #    e' quindi una COPIA della regola della distinta (BE13 di
    #    brief-db-revisione-catalogo: «una copia diverge»), chiesta al team DB
    #    come funzione del catalogo (registro-residui-aperti, 2026-12-13).
    # ⭐ `legame_copre_periodo`: il legame vale per TUTTO il periodo della
    #    versione. Se una riga non lo copre la distinta cambia dentro la
    #    versione (un legame chiude, un altro comincia, anche di un componente
    #    diverso), e la somma delle righe non e' il prezzo del kit in nessun
    #    giorno: il dialog non la da'.
    # ⭐ La chiave di una riga e' il LEGAME (`articolo_componente_id`), non il
    #    componente: lo stesso articolo puo' tornare con due legami successivi,
    #    e i due periodi (`legame_valido_dal`/`_al`) vanno a video.
    # ⚠️ Un legame ha UN prezzo per versione: la scrittura ne inserisce uno,
    #    col periodo del legame. Il LATERAL prende il piu' recente se
    #    ce ne fossero piu' d'uno attivi, che l'EXCLUDE ammette solo su
    #    periodi disgiunti.
    def list_bundle_preview(
        self,
        *,
        versione_id: int,
        articolo_padre_id: str,
    ) -> list[dict[str, Any]]:
        sql = """
            SELECT
                ac.id                              AS articolo_componente_id,
                ac.componente_id,
                a.codice                           AS componente_codice,
                a.descrizione                      AS componente_descrizione,
                ac.coeff_qta,
                -- Alias `quantita_componente` per uniformita' col
                -- `ComponentiDialog` FE (template colonna Q.ta + calcolo
                -- summaryTotale). Nel contesto bundle qty_padre=1 quindi
                -- coeff_qta e quantita_componente coincidono; nei
                -- preventivi/contratti la fn DB ritorna `quantita_componente`
                -- gia' scalato per la quantita padre del documento.
                ac.coeff_qta                       AS quantita_componente,
                ac.obbligatorio,
                ac.esposizione_in_fattura,
                ac.valido_dal                      AS legame_valido_dal,
                ac.valido_al                       AS legame_valido_al,
                ac.validita @> v.validita          AS legame_copre_periodo,
                a.iva_id,
                iva.codice                         AS iva_codice,
                iva.aliquota_iva                   AS iva_aliquota,
                a.uom_id,
                um.codice                          AS uom_codice,
                lrc.id                             AS listini_righe_componenti_id,
                -- Alias `prezzo_suggerito` per uniformita' col `ComponentiDialog`
                -- FE che si attende quel campo come valore di pre-populating;
                -- semantica listino: e' il prezzo bundle gia' definito.
                -- Nota: NON proiettare le `validita` (daterange): psycopg
                -- fallisce su `infinity` ("date too large after year 10K").
                -- Gli estremi si leggono dalle colonne `valido_dal`/`valido_al`.
                lrc.prezzo                         AS prezzo_suggerito
              FROM vendite.listini_versioni v
              JOIN catalogo.articoli_componenti ac
                ON ac.prodotto_id = %s::uuid
               AND ac.attivo = TRUE
               AND ac.validita && v.validita
              JOIN catalogo.articoli a            ON a.id = ac.componente_id
              LEFT JOIN catalogo.unita_misura um   ON um.id = a.uom_id
              LEFT JOIN config.iva iva             ON iva.id = a.iva_id
              LEFT JOIN LATERAL (
                    SELECT r.id, r.prezzo
                      FROM vendite.listini_righe_componenti r
                     WHERE r.listino_versione_id = v.id
                       AND r.articolo_componente_id = ac.id
                       AND r.attivo = TRUE
                     ORDER BY r.valido_dal DESC, r.id DESC
                     LIMIT 1
              ) lrc ON TRUE
             WHERE v.id = %s
             ORDER BY a.codice NULLS LAST, ac.valido_dal, ac.id
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [str(articolo_padre_id), versione_id])
            return rows_to_list(cursor)

    # Scopo: Batch upsert dei prezzi bundle di un padre composito su
    # `listini_righe_componenti`. Strategia "tabula rasa idempotente":
    #   1. SOFT-DELETE (attivo=FALSE) le righe bundle attive correnti per
    #      (versione, padre) — l'EXCLUDE GIST WHERE attivo=TRUE non si
    #      scontra con quelle disattivate, semplifica la riapplicazione
    #   2. INSERT le nuove righe attive
    # In una transazione atomica per evitare stato intermedio inconsistente.
    #
    # `rows`: lista di dict con chiavi:
    #   - `articolo_componente_id` (UUID, BoM riga)
    #   - `articolo_figlio_id`     (UUID, denorm)
    #   - `prezzo`                 (Decimal)
    #   - `iva_id`                 (int, default = IVA del figlio dal catalogo)
    # Le righe con `prezzo IS NULL` sono ignorate (= "non gestito a bundle").
    def upsert_bundle_componenti(
        self,
        *,
        versione_id: int,
        articolo_padre_id: str,
        rows: list[dict[str, Any]],
    ) -> dict[str, int]:
        # ⭐ Il periodo della riga e' quello del LEGAME, copiato com'e' (D-8 di
        # brief-db-listino-versione-chiusa-dalle-date, §11.2 e §13.5): in quali
        # giorni il prezzo vale lo dicono insieme la versione, che lo contiene,
        # e il legame. La temporal FK `fk_listrighe_comp_articoli_comp_temporal`
        # tiene la riga dentro il legame.
        # ⛔ Fino al 2026-12-16 era l'intersezione col periodo della versione:
        # una copia della sua fine, che restava indietro quando la versione si
        # prolungava — nella parte nuova i componenti non avevano prezzo.
        #
        # Igiene analisi-fix-transazioni: `transaction.atomic()` ESPLICITO qui —
        # prima il commento dichiarava "in una transazione atomica" ma il metodo
        # (soft-delete + N insert su due statement) NON ne apriva alcuna, era
        # protetto solo dal caller. Ora e' self-atomico: o tabula rasa + reinsert
        # completi o rollback (nested = savepoint se il caller avvolge gia').
        with transaction.atomic(), connection.cursor() as cursor:
            # Soft-delete riga attive correnti per la coppia (versione, padre).
            cursor.execute(
                """
                UPDATE vendite.listini_righe_componenti
                   SET attivo = FALSE
                 WHERE listino_versione_id = %s
                   AND articolo_padre_id = %s
                   AND attivo = TRUE
                """,
                [versione_id, str(articolo_padre_id)],
            )
            n_disattivati = cursor.rowcount

            # INSERT nuove righe attive (skip prezzo NULL).
            # ⭐ Un legame che non tocca il periodo della versione si salta: il
            # suo prezzo non varrebbe in nessun giorno. E' lo stesso confronto
            # con cui `list_bundle_preview` sceglie i legami da mostrare.
            n_inseriti = 0
            n_skipped_no_overlap = 0
            for r in rows:
                if r.get("prezzo") is None:
                    continue
                cursor.execute(
                    """
                    INSERT INTO vendite.listini_righe_componenti (
                        listino_versione_id,
                        articolo_componente_id,
                        articolo_padre_id,
                        articolo_figlio_id,
                        prezzo,
                        iva_id,
                        valido_dal,
                        valido_al,
                        attivo
                    )
                    SELECT v.id, ac.id, %s, %s, %s, %s, ac.valido_dal, ac.valido_al, TRUE
                      FROM catalogo.articoli_componenti ac
                      JOIN vendite.listini_versioni v ON ac.validita && v.validita
                     WHERE ac.id = %s::uuid
                       AND v.id = %s
                    """,
                    [
                        str(articolo_padre_id),
                        r["articolo_figlio_id"],
                        r["prezzo"],
                        r.get("iva_id"),
                        r["articolo_componente_id"],
                        versione_id,
                    ],
                )
                if cursor.rowcount == 0:
                    n_skipped_no_overlap += 1
                    logger.warning(
                        "listini_righe_componenti.upsert_bundle.skip_no_overlap "
                        "versione_id=%s articolo_padre_id=%s articolo_componente_id=%s "
                        "— il legame non tocca il periodo della versione, riga ignorata.",
                        versione_id, articolo_padre_id, r["articolo_componente_id"],
                    )
                else:
                    n_inseriti += cursor.rowcount

            return {
                "disattivati": n_disattivati,
                "inseriti": n_inseriti,
                "skipped_no_overlap": n_skipped_no_overlap,
            }
