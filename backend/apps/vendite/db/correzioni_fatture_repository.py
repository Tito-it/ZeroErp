# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Accesso DB della CORREZIONE di una fattura numerata, che tiene numero
#        e data: i tre verbi del database e le due letture. Brief:
#        brief-db-be-correzione-fattura-numerata §7.9.
# ------------------------------------------------------------
#
# ⛔ QUI NON C'E' NESSUNA REGOLA. Permesso, perimetro, motivi, riserva delle
#    attivita' e coerenza del documento li decidono i verbi. La traccia
#    (`vendite.correzioni_fatture`) l'applicazione la legge e non la scrive.

from __future__ import annotations

from typing import Any

from django.db import connection

from apps.core.db._helpers import jsonb_out, row_to_dict


class CorrezioniFattureRepository:
    """I verbi e le letture della correzione di una fattura."""

    # Scopo: apre la correzione. Ritorna l'id della traccia.
    def apri(self, fattura_id: int, motivo: str | None) -> int:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT vendite.fn_apri_correzione_fattura(%s, %s)", [fattura_id, motivo],
            )
            row = cursor.fetchone()
        assert row is not None
        return int(row[0])

    # Scopo: rimette in carico al lotto le attivita' da cui si rigenera, e le
    #        rende.
    # ⛔ Una volta sola, nella transazione che rigenera e chiude: la seconda si
    #    ferma con `E_CORREZIONE_ATTIVITA_NON_PRONTE`.
    def riprendi_attivita(self, fattura_id: int) -> list[int]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT attivita_fatturabile_id"
                "  FROM vendite.fn_correzione_riprendi_attivita(%s)",
                [fattura_id],
            )
            return [int(r[0]) for r in cursor.fetchall()]

    # Scopo: chiude la correzione: controlla la fattura rigenerata e la
    #        riporta allo stato del suo lotto.
    def chiudi(self, fattura_id: int) -> dict[str, Any]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT correzione_id, stato_doc_fiscale_id, fattura_sdi_id"
                "  FROM vendite.fn_chiudi_correzione_fattura(%s)",
                [fattura_id],
            )
            riga = row_to_dict(cursor)
        assert riga is not None
        return riga

    # Scopo: la correzione aperta di una fattura, o `None`. Una fattura ne ha
    #        al piu' una (indice unico).
    # ⛔ `contenuto_prima` non si legge: e' la copia di cio' che c'era, e non
    #    serve a nessuna schermata.
    def aperta(self, fattura_id: int) -> dict[str, Any] | None:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT c.id, c.lotto_id, c.motivo, c.aperta_il,
                       c.user_insert AS aperta_da
                  FROM vendite.correzioni_fatture c
                 WHERE c.fattura_id = %s
                   AND c.chiusa_il IS NULL
                """,
                [fattura_id],
            )
            return row_to_dict(cursor)

    # Scopo: che cosa si puo' fare adesso: la correzione aperta, e i motivi per
    #        cui non se ne puo' aprire una (`[]` = si puo').
    def situazione(self, fattura_id: int) -> dict[str, Any]:
        with connection.cursor() as cursor:
            cursor.execute("SELECT script.fn_check_fattura_correggibile(%s)", [fattura_id])
            row = cursor.fetchone()
        assert row is not None
        return {"aperta": self.aperta(fattura_id), "motivi": jsonb_out(row[0]) or []}
