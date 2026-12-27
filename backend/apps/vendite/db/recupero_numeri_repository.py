# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Accesso DB della PROCEDURA DI RECUPERO DEI NUMERI di fattura: la
#        domanda (due letture), il gesto (un verbo), i due elenchi che danno
#        un nome a video agli id della risposta, e la lista dei recuperi fatti.
#        Brief: brief-db-fattura-numerata-non-inviata §9 (il contratto della
#        domanda), §13.2 K-12, K-13 e K-20, §13.3 (il contratto del gesto),
#        §13.6 (la lista).
# ------------------------------------------------------------
#
# ⛔ QUI NON C'E' NESSUNA REGOLA, E NON NE DEVE NASCERE UNA. Che cosa si puo'
#    liberare, quali lotti entrano nell'insieme, quale motivo ferma: lo decide
#    il database, nella domanda (`vendite.fn_recupero_fatture_insieme`) che il
#    verbo rifa' a righe bloccate. Questo modulo trasporta.
#
# ⚠️ L'ANNO E' QUELLO DEL CONTATORE: `0` per un registro a numerazione
#    continua, non «assente». Per questo e' un intero obbligatorio e mai un
#    `NULL`.
#
# ⚠️ LE DUE LETTURE GIRANO SOTTO LA RLS DI CHI CHIAMA, e la risposta lo dice
#    da se': chi non vede tutte le fatture della coda riceve «sequenza non
#    intera», non un «si puo'» parziale. `vendite.registri_fatturazione` invece
#    NON ha la RLS: il perimetro sul registro lo applica il service prima di
#    arrivare qui (`RecuperoNumeriService._richiedi_registro`).

from __future__ import annotations

from typing import Any

from django.db import connection

from apps.core.db._helpers import (
    RicercaFull,
    add_ricerca_full_condition,
    colonne_identita,
    fetch_paged_with_total,
    row_to_dict,
    rows_to_list,
    sql_order_clause,
)
from apps.core.db.emittente_scope_helpers import add_emittente_scope_condition

# Le colonne della domanda, nell'ordine del `RETURNS TABLE`: una sede sola per
# le due letture, che hanno la stessa forma (§9 del brief).
_COLONNE_DOMANDA = "numero_da, liberabile, lotti_ids, fatture_ids, contatori, motivi, avvisi"

# ── La lista dei recuperi fatti (`vendite.vw_recuperi_numeri`, K-20) ──

# Che cosa si legge di un atto: le colonne della vista, tutte. Le tre che la
# lista a catalogo non mostra (`auth_user_id`, `emittente_soggetto_ruolo_id`,
# `registro_id`) sono le chiavi con cui la riga si lega al resto.
_COLONNE_RECUPERI = (
    "recupero_id",
    "data_recupero",
    "emittente_soggetto_ruolo_id",
    "emittente_ragione_sociale",
    "registro_id",
    "registro_codice",
    "registro_descrizione",
    "contatore_anno",
    "serie",
    "numero_da",
    "numero_a",
    "fatture_liberate",
    "lotti_riaperti",
    "motivo",
    "auth_user_id",
    "utente",
    "avvisi_accettati",
    "plafond_movimenti_cancellati",
)

# Whitelist di ordinamento: chiave = `campo_sorgente` del catalogo
# `vendite.recuperi_numeri`, che e' gia' il nome della colonna nella vista.
# Sono le colonne che il seed da' per ordinabili: tutte quelle mostrate, tranne
# `motivo` e `registro_descrizione`.
RECUPERI_ORDER_COLS: dict[str, str] = colonne_identita(
    "recupero_id",
    "data_recupero",
    "registro_codice",
    "contatore_anno",
    "serie",
    "numero_da",
    "numero_a",
    "fatture_liberate",
    "lotti_riaperti",
    "utente",
    "emittente_ragione_sociale",
    "avvisi_accettati",
    "plafond_movimenti_cancellati",
)

# Cosa si PUO' cercare; cosa si cerca lo dice il catalogo (`add_ricerca_full_condition`).
RICERCA_RECUPERI = RicercaFull(
    "vendite.recuperi_numeri",
    ("registro_codice", "registro_descrizione", "motivo", "utente"),
)


class RecuperoNumeriRepository:
    """La domanda, il gesto e la traccia del recupero dei numeri di fattura."""

    # =================================================================
    # La domanda (letture)
    # =================================================================

    # Scopo: i punti da cui si puo' ripartire su un contatore, dall'ultimo
    #        numero consegnato all'indietro. Ogni riga contiene le precedenti;
    #        l'ultima puo' essere il punto che FERMA, coi suoi motivi.
    def punti_di_partenza(self, registro_id: int, anno: int, serie: str) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute(
                f"SELECT {_COLONNE_DOMANDA}"  # noqa: S608 — colonne da costante del modulo
                "  FROM vendite.fn_recupero_fatture_punti_di_partenza(%s, %s::smallint, %s)",
                [registro_id, anno, serie],
            )
            return rows_to_list(cursor)

    # Scopo: l'insieme di UN punto: che cosa si libera ripartendo da
    #        `numero_da`, e se si puo'. Una riga, sempre.
    def insieme(self, registro_id: int, anno: int, serie: str, numero_da: int) -> dict[str, Any]:
        with connection.cursor() as cursor:
            cursor.execute(
                f"SELECT {_COLONNE_DOMANDA}"  # noqa: S608 — colonne da costante del modulo
                "  FROM vendite.fn_recupero_fatture_insieme(%s, %s::smallint, %s, %s)",
                [registro_id, anno, serie, numero_da],
            )
            riga = row_to_dict(cursor)
        # La funzione e' `ROWS 1` e risponde o solleva: una riga c'e'.
        assert riga is not None
        return riga

    # Scopo: le fatture dell'insieme con cio' che serve a RICONOSCERLE a video
    #        (numero, data, cliente, totale, lotto). La domanda da' gli id.
    # ⚠️ Sotto RLS: una fattura che chi chiama non vede non esce, ed e' giusto
    #    cosi' — l'insieme che la contiene e' gia' «sequenza non intera».
    # ⭐ Il lotto viene dal ponte: una fattura sta in un lotto solo (vincolo del
    #    passo 2), quindi il LEFT JOIN non moltiplica le righe.
    def fatture_per_id(self, fatture_ids: list[int]) -> list[dict[str, Any]]:
        if not fatture_ids:
            return []
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT f.id,
                       f.anno,
                       f.serie,
                       f.numero,
                       f.data,
                       f.totale_doc,
                       f.registro_id,
                       r.codice                           AS registro_codice,
                       f.cliente_snapshot->>'denominazione' AS cliente,
                       lf.lotto_id
                  FROM vendite.fatture f
                  JOIN vendite.registri_fatturazione r ON r.id = f.registro_id
                  LEFT JOIN vendite.fatturazione_lotti_fatture lf ON lf.fattura_id = f.id
                 WHERE f.id = ANY(%s)
                 -- Le numerate in fila, per registro e numero; le senza numero in fondo.
                 ORDER BY r.codice, f.anno, f.serie, f.numero NULLS LAST, f.id
                """,
                [fatture_ids],
            )
            return rows_to_list(cursor)

    # Scopo: i lotti dell'insieme, col nome con cui l'operatore li conosce.
    def lotti_per_id(self, lotti_ids: list[int]) -> list[dict[str, Any]]:
        if not lotti_ids:
            return []
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT l.id, l.codice, l.tipo_lotto, l.competenza_mese
                  FROM vendite.fatturazione_lotti l
                 WHERE l.id = ANY(%s)
                 ORDER BY l.id
                """,
                [lotti_ids],
            )
            return rows_to_list(cursor)

    # =================================================================
    # Il gesto (scrittura)
    # =================================================================

    # Scopo: libera i numeri. Una transazione, tutto o niente; il verbo chiede
    #        da se' l'azione `recupera_numeri_fatture` e rifa' la domanda a
    #        righe bloccate.
    # ⛔ `fatture_attese` e' l'elenco che l'operatore HA VISTO: non si
    #    ricalcola qui «per comodita'». Se sotto i lucchetti l'insieme e' un
    #    altro, il verbo rifiuta con `E_RECUPERO_INSIEME_CAMBIATO`.
    # ⛔ `dichiarata_nessuna_copia` e' una dichiarazione dell'OPERATORE (D-RF-6),
    #    senza un default qui: serve quando un PDF e' uscito, e a dire se serviva
    #    e' il verbo (`E_RECUPERO_COPIA_NON_DICHIARATA`).
    def recupera(
        self,
        *,
        registro_id: int,
        anno: int,
        serie: str,
        numero_da: int,
        motivo: str | None,
        fatture_attese: list[int],
        dichiarata_nessuna_copia: bool,
    ) -> dict[str, Any]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT recupero_id, numero_da, lotti_ids, fatture_ids, contatori, avvisi"
                "  FROM vendite.fn_recupera_numeri_fatture("
                "       %s, %s::smallint, %s, %s, %s, %s::bigint[], %s)",
                [registro_id, anno, serie, numero_da, motivo, fatture_attese,
                 dichiarata_nessuna_copia],
            )
            riga = row_to_dict(cursor)
        # Un verbo risponde o solleva.
        assert riga is not None
        return riga

    # =================================================================
    # La traccia (lettura)
    # =================================================================

    # Scopo: la pagina dei recuperi fatti, una riga per atto, dal piu' recente.
    # ⚠️ La vista e' `security_invoker`: il perimetro lo applicano le policy
    #    di `vendite.recuperi_numeri` con l'identita' della richiesta. Lo scope
    #    applicativo sull'azienda si somma, come nelle altre liste, e senza
    #    utente rifiuta (`E_SCOPE_SENZA_UTENTE`).
    # ⛔ Sola lettura: la traccia la scrive il verbo, in sola aggiunta.
    def list_recuperi(
        self,
        *,
        auth_user_id: int | None,
        search: str | None = None,
        order_by: str | None = None,
        order_dir: str | None = None,
        limit: int,
        offset: int,
    ) -> tuple[list[dict[str, Any]], int]:
        conditions: list[str] = []
        params: list[Any] = []
        add_emittente_scope_condition(
            conditions,
            params,
            auth_user_id=auth_user_id,
            column="v.emittente_soggetto_ruolo_id",
            convention="sr",
        )
        # Soglia e colonne della ricerca: le dichiara il catalogo della lista.
        add_ricerca_full_condition(conditions, params, search, RICERCA_RECUPERI)
        where = ("WHERE " + " AND ".join(conditions)) if conditions else ""
        ordinamento = sql_order_clause(
            order_by, order_dir,
            colonne=RECUPERI_ORDER_COLS,
            default="data_recupero",
            default_desc=True,
            tiebreak="v.recupero_id",
        )
        colonne = ", ".join(f"v.{colonna}" for colonna in _COLONNE_RECUPERI)
        sql = f"""
            SELECT {colonne},
                   COUNT(*) OVER () AS total_count
              FROM vendite.vw_recuperi_numeri v
              {where}
             ORDER BY {ordinamento}
             LIMIT %s OFFSET %s
        """  # noqa: S608 — colonne e ordinamento da costanti del modulo, valori come parametri
        params.extend([limit, offset])
        return fetch_paged_with_total(sql, params, offset=offset)
