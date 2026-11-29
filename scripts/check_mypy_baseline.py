#!/usr/bin/env python3
# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: CANCELLO DEL TYPE CHECKER DEL BACKEND, a cricchetto (piano-be-type-
#        checker, L1, 2026-10-08). Lancia mypy sul perimetro di
#        `backend/mypy.ini` e confronta i rilievi con il registro
#        `backend/mypy.baseline.json`, che elenca l'arretrato accettato.
# Note: va lanciato con il Python della VENV DEL BACKEND (il plugin Django
#       importa settings e codice del progetto) e con l'ambiente Django
#       caricato (le variabili che le settings pretendono):
#           cd backend && source bin/carica-env.sh && carica_env_zeroerp "$PWD"
#           .venv/bin/python ../scripts/check_mypy_baseline.py
#
# ⭐ Il registro, il confronto, `--aggiorna` e `--rigenera` sono del BB
#    `scripts/registro_a_cricchetto.py` (regola del 2, 2026-11-28: il secondo
#    cancello e' `check_shellcheck_baseline.py`): li', i tre casi del rosso e
#    perche' la chiave e' per nome e non per riga. Qui sta solo come si lancia
#    mypy e come se ne legge l'uscita.
# ------------------------------------------------------------
from __future__ import annotations

import json
import re
import subprocess
import sys
from collections import Counter
from pathlib import Path

from registro_a_cricchetto import Cancello, Rilievi, UscitaIlleggibile, esegui

RADICE = Path(__file__).resolve().parent.parent
BACKEND = RADICE / "backend"
REGISTRO = BACKEND / "mypy.baseline.json"

# Le chiavi che ogni riga dell'uscita JSON di mypy deve avere: una che manca e'
# un'uscita che lo script non sa leggere (caso 3), non un rilievo da ignorare.
_CHIAVI_RIGA = ("file", "message", "code", "severity")

# Un riferimento di riga dentro il messaggio («already defined on line 45»)
# sposterebbe la chiave a ogni modifica sopra il punto.
_RIF_RIGA = re.compile(r"\bline \d+\b")

_SCOPO = (
    "Registro a cricchetto del type checker (mypy) del backend: i rilievi "
    "ACCETTATI, per file, chiave «[codice] messaggio» e conteggio. Deve solo "
    "scendere. Lo legge e lo riscrive scripts/check_mypy_baseline.py; il perche' "
    "sta in docs/it/dev/sicurezza-e-qualita-statica.md §mypy."
)


# Scopo: lancia mypy dalla cartella del backend (legge `mypy.ini` da li') e
#        ritorna i rilievi come Counter di (file, chiave). Solleva
#        UscitaIlleggibile su qualunque cosa non sia «zero o piu' rilievi».
def rileva() -> Rilievi:
    esito = subprocess.run(
        # `--show-traceback`: senza, un crash del plugin dice solo «INTERNAL
        # ERROR», e la causa vera resta fuori dal rosso. Il caso tipico e'
        # l'ambiente non caricato: il plugin Django importa le settings, che
        # escono con `ImproperlyConfigured: Missing env var ...` (2026-11-12:
        # scambiato per un difetto di mypy). Non tocca l'uscita JSON dei rilievi.
        [sys.executable, "-m", "mypy", "--output", "json", "--show-traceback"],
        cwd=BACKEND,
        capture_output=True,
        text=True,
        check=False,
    )
    # mypy: 0 = nessun rilievo, 1 = rilievi, 2 = errore suo (configurazione,
    # crash, import del plugin). Il 2 non e' «tanti rilievi»: e' «non ho guardato».
    if esito.returncode not in (0, 1):
        # Tutte e due le uscite: al crash mypy scrive l'intestazione su stderr
        # e il traceback (la causa) su stdout.
        raise UscitaIlleggibile(
            f"mypy e' uscito con {esito.returncode}:\n{esito.stderr}{esito.stdout}"
        )
    rilievi: Rilievi = Counter()
    for numero, riga in enumerate(esito.stdout.splitlines(), start=1):
        if not riga.strip():
            continue
        try:
            dato = json.loads(riga)
        except json.JSONDecodeError as exc:
            raise UscitaIlleggibile(f"riga {numero} non JSON: {riga!r}") from exc
        if not isinstance(dato, dict) or any(k not in dato for k in _CHIAVI_RIGA):
            raise UscitaIlleggibile(f"riga {numero} senza {_CHIAVI_RIGA}: {riga!r}")
        if dato["severity"] != "error":
            continue
        messaggio = _RIF_RIGA.sub("line N", str(dato["message"]))
        rilievi[(str(dato["file"]), f"[{dato['code']}] {messaggio}")] += 1
    # Exit 1 senza nessun rilievo letto: mypy ha detto «trovato qualcosa» e
    # noi non l'abbiamo visto. Non e' un verde.
    if esito.returncode == 1 and not rilievi:
        raise UscitaIlleggibile(
            f"mypy e' uscito con 1 ma nessun rilievo letto:\n{esito.stderr}"
        )
    return rilievi


def main() -> int:
    return esegui(Cancello(
        nome="mypy",
        registro=REGISTRO,
        scopo=_SCOPO,
        rileva=rileva,
        comando="scripts/check_mypy_baseline.py",
    ))


if __name__ == "__main__":
    sys.exit(main())
