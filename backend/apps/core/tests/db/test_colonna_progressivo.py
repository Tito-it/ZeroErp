# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il presidio dei BB `ColonnaOrdinamento`, `sql_colonna_ordinata` e
#        `colonna_progressivo` (ok Tid 2026-12-26,
#        brief-db-progressivo-numerico-sui-documenti §5 e §15.2): la colonna
#        che mostra il numero di un documento ordina per anno, serie e
#        progressivo, coi vuoti in fondo nei due versi.
# Note: ⛔ NON SERVE IL DATABASE: qui si guarda la STRINGA prodotta. Le query
#        vere, lista per lista e nei due versi, le prova
#        `apps/vendite/tests/db/test_progressivo_liste_db.py`.
# ------------------------------------------------------------
"""Indice test (1..9):

1. test_l_espressione_e_il_case_attorno_al_row
2. test_senza_serie_il_row_ha_due_campi
3. test_i_vuoti_stanno_in_fondo_nei_due_versi
4. test_una_stringa_nuda_segue_la_regola_generale
5. test_la_voce_a_piu_termini_esce_coi_tre_termini_e_un_verso_solo
6. test_la_voce_a_piu_termini_non_si_interpola_a_mano
7. test_la_voce_a_un_termine_si_interpola
8. test_il_default_che_e_una_voce_tiene_i_vuoti_in_fondo
9. test_la_voce_resta_una_stringa_per_chi_legge_le_chiavi
"""

from __future__ import annotations

import unittest

from apps.core.db._helpers import (
    ColonnaOrdinamento,
    colonna_progressivo,
    sql_colonna_ordinata,
    sql_order_clause,
    sql_order_direction_lista,
)

_ESPR_ORDINE = (
    "CASE WHEN v.progressivo IS NOT NULL "
    "THEN ROW(v.anno, COALESCE(v.serie, ''), v.progressivo) END"
)
_SOLO_NUMERO = colonna_progressivo(anno="v.anno", serie="v.serie", progressivo="v.progressivo")
_COL = {
    "numero": colonna_progressivo(
        anno="v.anno", serie="v.serie", progressivo="v.progressivo", testo="v.numero",
    ),
    "codice": colonna_progressivo(
        tipo="area", anno="anno", serie="serie", progressivo="progressivo", testo="codice",
    ),
    "solo_numero": _SOLO_NUMERO,
    "data": "v.data",
}


class ColonnaProgressivoTests(unittest.TestCase):
    def test_l_espressione_e_il_case_attorno_al_row(self) -> None:
        # Senza il CASE un ROW con dentro dei NULL non e' NULL, e i documenti
        # senza progressivo uscirebbero primi nel verso decrescente.
        self.assertEqual(_SOLO_NUMERO.espressione, _ESPR_ORDINE)

    def test_senza_serie_il_row_ha_due_campi(self) -> None:
        voce = colonna_progressivo(anno="reso_anno", progressivo="reso_progressivo")
        self.assertEqual(
            voce.espressione,
            "CASE WHEN reso_progressivo IS NOT NULL THEN ROW(reso_anno, reso_progressivo) END",
        )

    def test_i_vuoti_stanno_in_fondo_nei_due_versi(self) -> None:
        for chiave in ("numero", "codice", "solo_numero"):
            with self.subTest(chiave=chiave):
                self.assertEqual(
                    sql_order_direction_lista(chiave, "asc", colonne=_COL), "ASC NULLS LAST",
                )
                self.assertEqual(
                    sql_order_direction_lista(chiave, "desc", colonne=_COL), "DESC NULLS LAST",
                )
                # Senza verso la colonna chiesta va crescente, come ogni altra.
                self.assertEqual(
                    sql_order_direction_lista(chiave, None, colonne=_COL), "ASC NULLS LAST",
                )

    def test_una_stringa_nuda_segue_la_regola_generale(self) -> None:
        self.assertEqual(sql_order_direction_lista("data", "asc", colonne=_COL), "ASC NULLS FIRST")
        self.assertEqual(sql_colonna_ordinata("v.data", "ASC NULLS FIRST"), "v.data ASC NULLS FIRST")

    def test_la_voce_a_piu_termini_esce_coi_tre_termini_e_un_verso_solo(self) -> None:
        espr = (
            "CASE WHEN progressivo IS NOT NULL "
            "THEN ROW(anno, COALESCE(serie, ''), progressivo) END"
        )
        self.assertEqual(
            sql_order_clause("codice", "desc", colonne=_COL, default="v.data", tiebreak="v.id"),
            f"area DESC NULLS LAST, {espr} DESC NULLS LAST, codice DESC NULLS LAST, v.id DESC",
        )
        # In crescente tipo e testo hanno i vuoti della regola generale (il
        # minimo), il progressivo in fondo.
        self.assertEqual(
            sql_order_clause("codice", "asc", colonne=_COL, default="v.data", tiebreak="v.id"),
            f"area ASC NULLS FIRST, {espr} ASC NULLS LAST, codice ASC NULLS FIRST, v.id ASC",
        )
        self.assertEqual(
            sql_order_clause("numero", "asc", colonne=_COL, default="v.data", tiebreak="v.id"),
            f"{_ESPR_ORDINE} ASC NULLS LAST, v.numero ASC NULLS FIRST, v.id ASC",
        )

    def test_la_voce_a_piu_termini_non_si_interpola_a_mano(self) -> None:
        voce = _COL["codice"]
        with self.assertRaises(RuntimeError):
            _ = f"ORDER BY {voce} ASC"
        with self.assertRaises(RuntimeError):
            _ = "ORDER BY %s ASC" % voce
        with self.assertRaises(RuntimeError):
            str(voce)

    def test_la_voce_a_un_termine_si_interpola(self) -> None:
        self.assertEqual(f"{_SOLO_NUMERO} ASC", f"{_ESPR_ORDINE} ASC")
        self.assertEqual(
            sql_colonna_ordinata(_SOLO_NUMERO, "DESC NULLS LAST"),
            f"{_ESPR_ORDINE} DESC NULLS LAST",
        )

    def test_il_default_che_e_una_voce_tiene_i_vuoti_in_fondo(self) -> None:
        self.assertEqual(
            sql_order_clause(
                None, None, colonne=_COL, default=_SOLO_NUMERO, tiebreak="v.id", default_desc=True,
            ),
            f"{_ESPR_ORDINE} DESC NULLS LAST, v.id DESC",
        )

    def test_la_voce_resta_una_stringa_per_chi_legge_le_chiavi(self) -> None:
        voce = _COL["numero"]
        self.assertIsInstance(voce, str)
        self.assertIsInstance(voce, ColonnaOrdinamento)
        self.assertTrue(voce.vuoti_in_fondo)
        self.assertEqual(voce.dopo, ("v.numero",))
        # `strip()` e i confronti di `sql_order_clause` lavorano sul testo.
        self.assertEqual(voce.strip(), voce.espressione)
        self.assertEqual(frozenset(_COL), {"numero", "codice", "solo_numero", "data"})
