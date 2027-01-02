# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Accesso DB di «Dichiara inviata»: il verbo con cui l'operatore dice
#        che una o piu' fatture sono uscite dall'azienda per una strada che il
#        programma non vede, e la lettura dei motivi che lo fermano. Brief:
#        brief-area-clienti-fatture-e-saldi §8 punto 11 e §10.4.
# ------------------------------------------------------------
#
# ⛔ QUI NON C'E' NESSUNA REGOLA. Permesso, perimetro, lucchetti e motivi li
#    decide il verbo, nella sua prima riga. Tutte o nessuna: una fattura
#    rifiutata ferma l'intera dichiarazione. Sul lotto anche la SCELTA delle
#    fatture e' del verbo (brief §10.8, D-F23): qui non si legge nessun elenco.

from __future__ import annotations

from typing import Any

from django.db import connection

from apps.core.db._helpers import jsonb_out, rows_to_list


class DichiaraInviataRepository:
    """Il verbo e il check di «Dichiara inviata»."""

    # Scopo: dichiara inviate le fatture. Rende una riga per fattura:
    #        `fattura_id`, `fattura_sdi_id`, `tentativo_num`.
    def dichiara(self, fattura_ids: list[int]) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT d.fattura_id, d.fattura_sdi_id, d.tentativo_num"
                "  FROM vendite.fn_dichiara_fatture_inviate(%s::bigint[]) d"
                " ORDER BY d.fattura_id",
                [fattura_ids],
            )
            return rows_to_list(cursor)

    # Scopo: dichiara inviate le fatture del lotto che si possono ancora
    #        dichiarare (`vendite.fn_dichiara_lotto_inviato`). Rende una riga
    #        per fattura DICHIARATA ORA, con le stesse tre colonne: quelle
    #        gia' inviate il verbo le salta, e qui non ci sono.
    def dichiara_lotto(self, lotto_id: int) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT d.fattura_id, d.fattura_sdi_id, d.tentativo_num"
                "  FROM vendite.fn_dichiara_lotto_inviato(%s::bigint) d"
                " ORDER BY d.fattura_id",
                [lotto_id],
            )
            return rows_to_list(cursor)

    # Scopo: i motivi per cui la fattura non si puo' dichiarare inviata (`[]` =
    #        si puo'), dalla stessa funzione con cui il verbo rifiuta.
    def motivi(self, fattura_id: int) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT script.fn_check_fattura_dichiarabile_inviata(%s::bigint)", [fattura_id],
            )
            row = cursor.fetchone()
        assert row is not None
        return jsonb_out(row[0]) or []

    # Scopo: cio' che il dettaglio della fattura espone: `{motivi}`, con cui il
    #        pulsante si spegne prima del clic.
    def situazione(self, fattura_id: int) -> dict[str, Any]:
        return {"motivi": self.motivi(fattura_id)}
