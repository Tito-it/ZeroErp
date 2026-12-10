# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La descrizione di una riga (§7 riga 4 di
#        brief-db-righe-documento-posizione-descrizione-note) sul DATABASE
#        PROVVISTO, dai service di preventivo, ordine, DDT e reso:
#          · la colonna e' di 200 caratteri e NOT NULL sulle quattro tabelle,
#            e il tetto del Python e' quello della colonna;
#          · si scrive una descrizione di 200 caratteri, e la riga la tiene;
#          · 201 caratteri, vuota e `null` sono un 400 sul campo, e la riga
#            resta com'era.
#        In creazione una descrizione vuota la riempie il database
#        dall'articolo (`script.trgfn_righe_default_posizione_descrizione`): lo
#        prova il pgTAP del trigger. In modifica il trigger non c'e', e un
#        `null` arrivava alla colonna NOT NULL.
# Note: Il mondo si COSTRUISCE coi builder pgTAP (regola zero), col contesto di
#       un SUPER_ADMIN costruito. Transazione SEMPRE annullata. Opt-in
#       `ZEROERP_TEST_DB_E2E=1`.
# ------------------------------------------------------------
"""
Indice test eseguiti:
1) RigaDescrizioneDbTests.test_il_tetto_e_quello_della_colonna
2) RigaDescrizioneDbTests.test_la_descrizione_si_modifica_fino_al_tetto
3) RigaDescrizioneDbTests.test_troppo_lunga_o_vuota_e_un_400_sul_campo
4) RigaDescrizioneDbTests.test_in_creazione_troppo_lunga_e_un_400_sul_campo
"""
from __future__ import annotations

import unittest
from collections.abc import Callable
from typing import Any, NamedTuple

from django.db import connection, transaction

from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import apri_super_admin_costruito, richiedi_db_provvisto
from apps.vendite.services import ddt_service, ordini_service, preventivi_service, resi_service
from apps.vendite.services._riga_descrizione import DESCRIZIONE_RIGA_MAX

_SONDA = "script.trgfn_righe_default_posizione_descrizione()"
_TABELLE = ("preventivi_righe", "ordini_righe", "ddt_righe", "resi_righe")


# Una riga in bozza, la sua tabella, il service che la modifica e il codice di
# validazione del documento. `crea` aggiunge una riga allo stesso documento; il
# reso non ce l'ha: la sua riga prende la descrizione dalla bolla.
class _Riga(NamedTuple):
    tabella: str
    riga_id: int
    modifica: Callable[[dict[str, Any]], Any]
    codice: str
    crea: Callable[[dict[str, Any]], Any] | None = None


class RigaDescrizioneDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto(_SONDA)

    # Una riga in bozza per ciascuno dei quattro documenti.
    def _righe(self, cur: Any, etichetta: str) -> list[_Riga]:
        def una(sql: str, parametri: list[Any]) -> tuple[int, int]:
            cur.execute(sql, parametri)
            padre, riga = cur.fetchone()
            return int(padre), int(riga)

        # Il builder e le sue righe in due istruzioni: nella stessa, la JOIN non
        # vede le righe appena inserite.
        def documento(sql: str, tabella: str, fk: str) -> tuple[int, int]:
            cur.execute(sql, [etichetta])
            return una(
                f"SELECT {fk}, id FROM vendite.{tabella} WHERE {fk} = %s ORDER BY riga_nr LIMIT 1",
                [cur.fetchone()[0]],
            )

        prev, prev_riga = documento(
            "SELECT preventivo_id FROM dbops.fn_pgtap_crea_preventivo_con_righe(%s, 'DRAFT')",
            "preventivi_righe", "preventivo_id",
        )
        ordine, ordine_riga = documento(
            "SELECT ordine_id FROM dbops.fn_pgtap_crea_ordine_con_righe(%s, 'DRAFT', "
            "p_righe => '[{\"quantita\": 1, \"prezzo\": 10}]'::jsonb) LIMIT 1",
            "ordini_righe", "ordine_id",
        )
        ddt, ddt_riga = una(
            "SELECT ddt_id, ddt_riga_id FROM dbops.fn_pgtap_crea_ddt_senza_ordine(%s, 'DRAFT')",
            [f"{etichetta} ddt"],
        )
        consegnato, _ = una(
            "SELECT ddt_id, ddt_riga_id FROM dbops.fn_pgtap_crea_ddt_senza_ordine(%s)",
            [f"{etichetta} reso"],
        )
        reso, reso_riga = una(
            "SELECT reso_id, resi_riga_id FROM dbops.fn_pgtap_crea_reso("
            "%s, %s, 1, p_stato_codice_interno => 'DRAFT')",
            [f"{etichetta} reso", consegnato],
        )
        return [
            _Riga("preventivi_righe", prev_riga,
                  lambda p: preventivi_service.aggiorna_riga(prev, prev_riga, p), "E_PREV_VALIDAZIONE",
                  lambda p: preventivi_service.gestisci_riga(prev, p)),
            _Riga("ordini_righe", ordine_riga,
                  lambda p: ordini_service.aggiorna_riga(ordine, ordine_riga, p), "E_ORD_VALIDAZIONE",
                  lambda p: ordini_service.gestisci_riga(ordine, p)),
            _Riga("ddt_righe", ddt_riga,
                  lambda p: ddt_service.aggiorna_riga(ddt, ddt_riga, p), "E_DDT_VALIDAZIONE",
                  lambda p: ddt_service.gestisci_riga(ddt, p)),
            _Riga("resi_righe", reso_riga,
                  lambda p: resi_service.aggiorna_riga(reso, reso_riga, p), "E_RESO_VALIDAZIONE"),
        ]

    def _descrizione(self, cur: Any, riga: _Riga) -> str:
        cur.execute(f"SELECT descrizione FROM vendite.{riga.tabella} WHERE id = %s", [riga.riga_id])
        return str(cur.fetchone()[0])

    def _in_transazione_annullata(self, corpo: Callable[[Any], None]) -> None:
        with transaction.atomic():
            try:
                with connection.cursor() as cur:
                    corpo(cur)
            finally:
                transaction.set_rollback(True)

    # ── Test ───────────────────────────────────────────────────────────

    def test_il_tetto_e_quello_della_colonna(self) -> None:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT c.relname, a.atttypmod - 4, a.attnotnull "
                "  FROM pg_attribute a JOIN pg_class c ON c.oid = a.attrelid "
                " WHERE c.relnamespace = 'vendite'::regnamespace "
                "   AND c.relname = ANY(%s) AND a.attname = 'descrizione'",
                [list(_TABELLE)],
            )
            colonne = {nome: (tetto, obbligatoria) for nome, tetto, obbligatoria in cur.fetchall()}
        self.assertEqual(colonne, dict.fromkeys(_TABELLE, (DESCRIZIONE_RIGA_MAX, True)))

    def test_la_descrizione_si_modifica_fino_al_tetto(self) -> None:
        nuova = "à" * DESCRIZIONE_RIGA_MAX  # caratteri, non byte

        def corpo(cur: Any) -> None:
            righe = self._righe(cur, "BE riga descr")
            apri_super_admin_costruito(cur, etichetta="BE riga descr")
            for riga in righe:
                with self.subTest(tabella=riga.tabella):
                    riga.modifica({"descrizione": nuova})
                    self.assertEqual(self._descrizione(cur, riga), nuova)
        self._in_transazione_annullata(corpo)

    def test_troppo_lunga_o_vuota_e_un_400_sul_campo(self) -> None:
        def corpo(cur: Any) -> None:
            righe = self._righe(cur, "BE riga descr no")
            apri_super_admin_costruito(cur, etichetta="BE riga descr no")
            for riga in righe:
                prima = self._descrizione(cur, riga)
                for valore in ("x" * (DESCRIZIONE_RIGA_MAX + 1), "   ", None):
                    with self.subTest(tabella=riga.tabella, valore=valore and valore[:3]):
                        with self.assertRaises(ServiceError) as cm, transaction.atomic():
                            riga.modifica({"descrizione": valore})
                        self.assertEqual(cm.exception.code, riga.codice)
                        self.assertEqual((cm.exception.context or {}).get("field"), "descrizione")
                        self.assertEqual(self._descrizione(cur, riga), prima)
        self._in_transazione_annullata(corpo)

    def test_in_creazione_troppo_lunga_e_un_400_sul_campo(self) -> None:
        def corpo(cur: Any) -> None:
            righe = self._righe(cur, "BE riga descr crea")
            cur.execute("SELECT dbops.fn_pgtap_crea_articolo('BE-RDS-CREA', false)")
            articolo = str(cur.fetchone()[0])
            apri_super_admin_costruito(cur, etichetta="BE riga descr crea")
            for riga in righe:
                if riga.crea is None:
                    continue
                with self.subTest(tabella=riga.tabella):
                    with self.assertRaises(ServiceError) as cm, transaction.atomic():
                        riga.crea({
                            "articolo_id": articolo, "qta_operativa": 1,
                            "descrizione": "x" * (DESCRIZIONE_RIGA_MAX + 1),
                        })
                    self.assertEqual(cm.exception.code, riga.codice)
                    self.assertEqual((cm.exception.context or {}).get("field"), "descrizione")
        self._in_transazione_annullata(corpo)
