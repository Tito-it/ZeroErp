# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Accesso DB della PROCEDURA DI RECUPERO DEI NUMERI di fattura: la
#        domanda (due letture), il gesto (un verbo) e i due elenchi che danno
#        un nome a video agli id della risposta.
#        Brief: brief-db-fattura-numerata-non-inviata §9 (il contratto della
#        domanda), §13.2 K-12 e K-13, §13.3 (il contratto del gesto).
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

from apps.core.db._helpers import row_to_dict, rows_to_list

# Le colonne della domanda, nell'ordine del `RETURNS TABLE`: una sede sola per
# le due letture, che hanno la stessa forma (§9 del brief).
_COLONNE_DOMANDA = "numero_da, liberabile, lotti_ids, fatture_ids, contatori, motivi, avvisi"


class RecuperoNumeriRepository:
    """La domanda e il gesto del recupero dei numeri di fattura."""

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
    def recupera(
        self,
        *,
        registro_id: int,
        anno: int,
        serie: str,
        numero_da: int,
        motivo: str | None,
        fatture_attese: list[int],
    ) -> dict[str, Any]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT recupero_id, numero_da, lotti_ids, fatture_ids, contatori, avvisi"
                "  FROM vendite.fn_recupera_numeri_fatture("
                "       %s, %s::smallint, %s, %s, %s, %s::bigint[])",
                [registro_id, anno, serie, numero_da, motivo, fatture_attese],
            )
            riga = row_to_dict(cursor)
        # Un verbo risponde o solleva.
        assert riga is not None
        return riga
