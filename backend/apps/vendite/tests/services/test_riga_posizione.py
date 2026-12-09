# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test unit di `_riga_posizione.sposta_riga` (§7 riga 2 di
#        brief-db-righe-documento-posizione-descrizione-note): il corpo
#        ammesso, i rifiuti col codice di validazione del dominio e il campo,
#        la posizione FINALE presa dal verbo. Mock-only sul repository: la
#        scalata delle righe, la bozza e il fuori documento li decide il DB, e
#        li prova il test e2e `test_riga_posizione_db`.
# ------------------------------------------------------------

"""
Indice test eseguiti:
 1) test_restituisce_la_posizione_del_database — la risposta porta quella
    del verbo, non quella chiesta
 2) test_chiama_il_verbo_dentro_il_traduttore — `db_errors("sposta_riga")`
    avvolge la chiamata
 3) test_chiave_in_piu_rifiutata — 400 del dominio, il verbo non parte
 4) test_posizione_non_valida_rifiutata — assente, None, 0, negativa, bool,
    float, testo: 400 con `field: posizione`
 5) test_posizione_oltre_l_intero_del_db — oltre 2^31-1: 400 col campo
 6) test_posizione_in_testo_numerico_accettata — "3" diventa 3
"""

from __future__ import annotations

from collections.abc import Iterator
from contextlib import contextmanager
from typing import Any
from unittest.mock import MagicMock

from django.test import SimpleTestCase

from apps.core.services.service_errors import ServiceError
from apps.vendite.services._riga_posizione import sposta_riga

_CODICE = "E_PREV_VALIDAZIONE"


class _Traduttore:
    def __init__(self) -> None:
        self.operazioni: list[str] = []
        self.dentro = False

    @contextmanager
    def __call__(self, op: str) -> Iterator[None]:
        self.operazioni.append(op)
        self.dentro = True
        try:
            yield
        finally:
            self.dentro = False


def _sposta(payload: Any, repo: Any = None, traduttore: Any = None) -> dict[str, int]:
    return sposta_riga(
        repo if repo is not None else MagicMock(**{"sposta_riga.return_value": 2}),
        riga_id=7,
        payload=payload,
        codice_validazione=_CODICE,
        db_errors=traduttore or _Traduttore(),
        function_name="test",
    )


class SpostaRigaTest(SimpleTestCase):
    def test_restituisce_la_posizione_del_database(self) -> None:
        repo = MagicMock(**{"sposta_riga.return_value": 4})
        self.assertEqual(_sposta({"posizione": 9}, repo), {"riga_id": 7, "posizione": 4})
        repo.sposta_riga.assert_called_once_with(7, 9)

    def test_chiama_il_verbo_dentro_il_traduttore(self) -> None:
        traduttore = _Traduttore()
        visto: list[bool] = []
        repo = MagicMock()
        repo.sposta_riga.side_effect = lambda *_: visto.append(traduttore.dentro) or 1
        _sposta({"posizione": 1}, repo, traduttore)
        self.assertEqual(traduttore.operazioni, ["sposta_riga"])
        self.assertEqual(visto, [True])

    def test_chiave_in_piu_rifiutata(self) -> None:
        repo = MagicMock()
        with self.assertRaises(ServiceError) as cm:
            _sposta({"posizione": 2, "riga_nr": 2}, repo)
        self.assertEqual(cm.exception.code, _CODICE)
        repo.sposta_riga.assert_not_called()

    def test_posizione_non_valida_rifiutata(self) -> None:
        for corpo in ({}, {"posizione": None}, {"posizione": 0}, {"posizione": -1},
                      {"posizione": True}, {"posizione": 1.5}, {"posizione": "su"}):
            repo = MagicMock()
            with self.subTest(corpo=corpo), self.assertRaises(ServiceError) as cm:
                _sposta(corpo, repo)
            self.assertEqual(cm.exception.code, _CODICE)
            self.assertEqual(cm.exception.context.get("field"), "posizione")
            repo.sposta_riga.assert_not_called()

    def test_posizione_oltre_l_intero_del_db(self) -> None:
        repo = MagicMock()
        with self.assertRaises(ServiceError) as cm:
            _sposta({"posizione": 2_147_483_648}, repo)
        self.assertEqual(cm.exception.code, _CODICE)
        self.assertEqual(cm.exception.context.get("field"), "posizione")
        repo.sposta_riga.assert_not_called()
        # Il tetto e' compreso.
        _sposta({"posizione": 2_147_483_647})

    def test_posizione_in_testo_numerico_accettata(self) -> None:
        repo = MagicMock(**{"sposta_riga.return_value": 3})
        self.assertEqual(_sposta({"posizione": "3"}, repo)["posizione"], 3)
        repo.sposta_riga.assert_called_once_with(7, 3)
