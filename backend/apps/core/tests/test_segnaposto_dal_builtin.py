# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il cancello sui SEGNAPOSTO (sentinel): un valore unico che distingue
#        «non passato» / «chiave assente» da `None`. Dal 2026-11-29 si scrive
#        col builtin `sentinel` della 3.15 (PEP 661), mai con `object()`.
#        Gira SENZA database.
# ------------------------------------------------------------

"""Indice test previsti.

1. test_nessun_segnaposto_da_object
   Nessun `NOME = object()` a livello di modulo, nei sorgenti E nei test.
   Registro a ZERO.
2. test_il_building_block_e_il_builtin
   Il verso opposto: `MISSING` (payload_helpers) e' un `sentinel`. Se tornasse
   una classe scritta a mano, questo file presidierebbe una regola senza sede.

⭐ PERCHE' IL BUILTIN, e non `object()`:
   · e' anche il suo TIPO: `def f(x: int | None | MANCA = MANCA)` si dichiara
     senza `Any`, e mypy restringe dopo `if x is MANCA`. Con `object()` il
     segnaposto andava annotato `Any`, e con lui il parametro che lo riceve:
     proprio dove il type checker serve, non controllava niente;
   · si legge: `repr` e' il suo nome, nei log e nei traceback;
   · conserva l'identita' a `copy`, `deepcopy` e `pickle`. La classe scritta a
     mano che c'era per `MISSING` (`MissingType`) no: una copia ne faceva un
     oggetto nuovo e `is MISSING` diventava falso, senza un errore.

⭐ IL REGISTRO NASCE A ZERO: le cinque copie (tre nei sorgenti, due nei test)
   sono state convertite prima di accendere il cancello.

⚠️ LA FORMA E' STRETTA di proposito: solo l'assegnazione A LIVELLO DI MODULO di
   un `object()` nudo. Un `object()` passato come argomento o messo in un
   attributo di un finto (`mock_conn.connection = object()`) e' un valore
   fittizio qualunque, non un segnaposto, e resta ammesso.
   ⚠️ Non vede una classe-segnaposto scritta a mano: riconoscerla da un nome o
   da un `__repr__` boccerebbe a caso. Quella la ferma il catalogo dei BB.
"""

import re
from unittest import TestCase

from apps.core.services.payload_helpers import MISSING
from apps.core.tests._repo import repo_root, sorgente_senza_commenti


# `NOME = object()` o `NOME: Tipo = object()`, a colonna zero (livello di
# modulo), eventualmente con un commento in coda.
_SEGNAPOSTO_DA_OBJECT = re.compile(r"^[A-Za-z_]\w*\s*(?::[^=]+)?=\s*object\(\s*\)\s*(?:#.*)?$")

# ⛔ REGISTRO DEL DEBITO: **zero voci**, e deve restare tale.
#    Chiave: percorso relativo -> quante volte. Non chiavato sul numero di
#    riga: una riga che si sposta farebbe rosso per il motivo sbagliato.
_DEBITO: dict[str, int] = {}

# Le cartelle del backend con codice Python del progetto.
_RADICI = ("apps", "zeroerp_backend", "scripts")


class SegnapostoDalBuiltinTests(TestCase):

    # Scopo: i file Python del backend, test compresi: un segnaposto in un test
    #        ha gli stessi difetti di uno nei sorgenti.
    def _sorgenti(self):
        backend = repo_root() / "backend"
        for radice in _RADICI:
            for percorso in sorted((backend / radice).rglob("*.py")):
                yield percorso.relative_to(repo_root()).as_posix(), percorso

    # 1. Il cancello.
    def test_nessun_segnaposto_da_object(self):
        trovate: dict[str, int] = {}
        dettaglio: list[str] = []
        letti = 0
        for rel, percorso in self._sorgenti():
            letti += 1
            testo = sorgente_senza_commenti(percorso.read_text(encoding="utf-8"))
            for numero, riga in enumerate(testo.splitlines(), 1):
                if _SEGNAPOSTO_DA_OBJECT.match(riga):
                    trovate[rel] = trovate.get(rel, 0) + 1
                    dettaglio.append(f"  {rel}:{numero} {riga.strip()}")

        # ⛔ Il verde per sottrazione: se la scansione non trovasse file (una
        #    radice spostata), il cancello passerebbe a vuoto.
        self.assertGreater(letti, 100, "scansione a vuoto: le radici del backend non si trovano")

        nuove = {k: n for k, n in trovate.items() if n > _DEBITO.get(k, 0)}
        self.assertFalse(
            nuove,
            "Segnaposto scritto con `object()`: usare il builtin `sentinel`,"
            " per esempio `MANCA = sentinel(\"MANCA\")`, e dichiarare il"
            " parametro col suo tipo (`int | None | MANCA`), non `Any`. Il"
            " perche' e' in testa a questo file.\n" + "\n".join(dettaglio),
        )

    # 2. ⚠️ Il verso opposto: il building block della chiave assente e' il
    #    builtin. Se tornasse una classe scritta a mano, il cancello sopra
    #    resterebbe verde (non la vede) e il difetto della copia tornerebbe.
    def test_il_building_block_e_il_builtin(self):
        self.assertIsInstance(MISSING, sentinel)
