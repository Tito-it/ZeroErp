#!/usr/bin/env python3
# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: CANCELLO DEGLI SCRIPT BASH, a cricchetto (2026-11-28, ok Tid). Lancia
#        shellcheck su tutti gli script `.sh` versionati e confronta i rilievi
#        con il registro `scripts/shellcheck.baseline.json`, l'arretrato
#        accettato. Il confronto e le opzioni (`--aggiorna`, `--rigenera`) sono
#        del BB `registro_a_cricchetto.py`, lo stesso del cancello di mypy.
# Note: si lancia dalla radice del repo, con lo shellcheck della versione del
#       progetto (scripts/shellcheck-versione.env): un altro e' ROSSO, perche'
#       versioni diverse danno rilievi diversi. In CI lo installa
#       scripts/installa-shellcheck.sh; a mano basta quello di sistema se la
#       versione e' quella, altrimenti `SHELLCHECK=<percorso>`.
#           python3 scripts/check_shellcheck_baseline.py
#
#       ⛔ PRIMA DEL REGISTRO, UN PRESIDIO CHE NON VA A CRICCHETTO: ogni
#       `log_ok` (e `ok`) degli script finisce con `echo`. E' la garanzia che
#       rende corretta la forma `[[ cond ]] && log_ok … || log_fail …` degli
#       smoke, e per questo SC2015 e' spento in `.shellcheckrc`. Una `log_ok`
#       che finisse con `((PASS++))` ritornerebbe 1 al primo successo, e ogni
#       verifica riuscita conterebbe anche come fallita, in silenzio.
#       La definizione si legge su UNA riga (`log_ok() { …; echo …; }`, la
#       forma di tutte al 2026-11-28): una scritta su piu' righe e' rossa,
#       perche' il presidio non la saprebbe giudicare.
#
#       ⛔ E UN SECONDO PRESIDIO, della regola del 2: `log_ok`, `log_fail`,
#       `log_skip`, `log_warn`, `log_info` si definiscono SOLO in
#       `backend/scripts/tests/_smoke_log.sh` (2026-11-28: erano copiate in 35
#       smoke, gia' divergenti). Uno smoke nuovo la include, non la ricopia.
#
#       Le regole spente e il loro perche' stanno in `.shellcheckrc`, non qui.
# ------------------------------------------------------------
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
from collections import Counter

from registro_a_cricchetto import RADICE, Cancello, Rilievi, UscitaIlleggibile, esegui

REGISTRO = RADICE / "scripts" / "shellcheck.baseline.json"
VERSIONE_ENV = RADICE / "scripts" / "shellcheck-versione.env"

_SCOPO = (
    "Registro a cricchetto di shellcheck sugli script bash del repo: i rilievi "
    "ACCETTATI, per file, chiave «[SCnnnn] messaggio» e conteggio. Deve solo "
    "scendere. Lo legge e lo riscrive scripts/check_shellcheck_baseline.py; il "
    "perche' sta in docs/it/dev/sicurezza-e-qualita-statica.md §shellcheck."
)

# Le chiavi di ogni rilievo dell'uscita `json1`: una che manca e' un'uscita che
# il cancello non sa leggere, non un rilievo da ignorare.
_CHIAVI_RILIEVO = ("file", "code", "message")

# Una definizione di `log_ok`/`ok` su una riga, con il corpo fra graffe.
_DEFINIZIONE = re.compile(r"^\s*(?:function\s+)?(log_ok|ok)\s*\(\)\s*\{(.*)\}\s*$")
_INIZIO_DEFINIZIONE = re.compile(r"^\s*(?:function\s+)?(log_ok|ok)\s*\(\)")

# La sede unica delle funzioni di log degli smoke, e le funzioni.
LIBRERIA_LOG = "backend/scripts/tests/_smoke_log.sh"
_FUNZIONE_LOG = re.compile(r"^\s*(?:function\s+)?(log_(?:ok|fail|skip|warn|info))\s*\(\)")


# Scopo: gli script del perimetro: tutti i `.sh` versionati, dalla radice.
def script_del_repo() -> list[str]:
    esito = subprocess.run(
        ["git", "ls-files", "-z", "--", "*.sh"],
        cwd=RADICE, capture_output=True, text=True, check=False,
    )
    if esito.returncode != 0:
        raise UscitaIlleggibile(f"git ls-files e' uscito con {esito.returncode}:\n{esito.stderr}")
    return sorted(f for f in esito.stdout.split("\0") if f)


def versione_attesa() -> str:
    for riga in VERSIONE_ENV.read_text(encoding="utf-8").splitlines():
        m = re.match(r"^SHELLCHECK_VERSION=(\S+)\s*$", riga)
        if m:
            return m.group(1)
    raise UscitaIlleggibile(f"SHELLCHECK_VERSION assente in {VERSIONE_ENV}")


# Scopo: il comando di shellcheck da usare (variabile SHELLCHECK, o quello del
#        PATH), dopo averne controllato la versione.
def shellcheck_della_versione() -> str:
    comando = os.environ.get("SHELLCHECK", "shellcheck")
    try:
        esito = subprocess.run([comando, "--version"], capture_output=True, text=True, check=False)
    except FileNotFoundError as exc:
        raise UscitaIlleggibile(
            f"shellcheck non trovato ({comando}): scripts/installa-shellcheck.sh"
        ) from exc
    m = re.search(r"^version:\s*(\S+)", esito.stdout, re.MULTILINE)
    attesa = versione_attesa()
    if not m or m.group(1) != attesa:
        trovata = m.group(1) if m else "illeggibile"
        raise UscitaIlleggibile(
            f"shellcheck {trovata}, il progetto vuole {attesa} "
            f"(scripts/shellcheck-versione.env): scripts/installa-shellcheck.sh, "
            f"poi SHELLCHECK=<percorso>"
        )
    return comando


# Scopo: lancia shellcheck (formato `json1`) e ritorna i rilievi come Counter
#        di (file, «[SCnnnn] messaggio»).
def rileva() -> Rilievi:
    comando = shellcheck_della_versione()
    file = script_del_repo()
    if not file:
        raise UscitaIlleggibile("nessuno script .sh versionato: perimetro vuoto")
    esito = subprocess.run(
        [comando, "-f", "json1", "--", *file],
        cwd=RADICE, capture_output=True, text=True, check=False,
    )
    # shellcheck: 0 = nessun rilievo, 1 = rilievi, altro = errore suo (opzioni,
    # file illeggibile). Il resto non e' «tanti rilievi»: e' «non ho guardato».
    if esito.returncode not in (0, 1):
        raise UscitaIlleggibile(f"shellcheck e' uscito con {esito.returncode}:\n{esito.stderr}")
    try:
        dati = json.loads(esito.stdout)
    except json.JSONDecodeError as exc:
        raise UscitaIlleggibile(f"uscita non JSON: {esito.stdout[:300]!r}") from exc
    commenti = dati.get("comments") if isinstance(dati, dict) else None
    if not isinstance(commenti, list):
        raise UscitaIlleggibile(f"uscita senza «comments»: {esito.stdout[:300]!r}")
    rilievi: Rilievi = Counter()
    for c in commenti:
        if not isinstance(c, dict) or any(k not in c for k in _CHIAVI_RILIEVO):
            raise UscitaIlleggibile(f"rilievo senza {_CHIAVI_RILIEVO}: {c!r}")
        rilievi[(str(c["file"]), f"[SC{c['code']}] {c['message']}")] += 1
    if esito.returncode == 1 and not rilievi:
        raise UscitaIlleggibile(f"shellcheck e' uscito con 1 ma nessun rilievo letto:\n{esito.stderr}")
    return rilievi


# Scopo: il presidio di `log_ok`/`ok`: ritorna le definizioni che non
#        finiscono con `echo` (o `printf`), o che non stanno su una riga.
def log_ok_che_non_finiscono_con_echo(file: list[str]) -> list[str]:
    difetti: list[str] = []
    for nome in file:
        percorso = RADICE / nome
        for numero, riga in enumerate(percorso.read_text(encoding="utf-8").splitlines(), start=1):
            if not _INIZIO_DEFINIZIONE.match(riga):
                continue
            m = _DEFINIZIONE.match(riga)
            if not m:
                difetti.append(f"{nome}:{numero}: definizione su piu' righe, il presidio non la legge")
                continue
            istruzioni = [i.strip() for i in m.group(2).split(";") if i.strip()]
            ultima = istruzioni[-1] if istruzioni else ""
            if not re.match(r"^(echo|printf)\b", ultima):
                difetti.append(f"{nome}:{numero}: {m.group(1)} finisce con «{ultima}», non con echo")
    return difetti


# Scopo: il presidio della regola del 2: le definizioni di `log_*` fuori dalla
#        libreria comune degli smoke.
def log_definite_fuori_dalla_libreria(file: list[str]) -> list[str]:
    copie: list[str] = []
    for nome in file:
        if nome == LIBRERIA_LOG:
            continue
        testo = (RADICE / nome).read_text(encoding="utf-8")
        for numero, riga in enumerate(testo.splitlines(), start=1):
            m = _FUNZIONE_LOG.match(riga)
            if m:
                copie.append(f"{nome}:{numero}: {m.group(1)} ridefinita (sta in {LIBRERIA_LOG})")
    return copie


def main() -> int:
    try:
        file = script_del_repo()
    except UscitaIlleggibile as exc:
        print(f"ROSSO — {exc}")
        return 2
    difetti = log_ok_che_non_finiscono_con_echo(file)
    if difetti:
        print(
            "ROSSO — log_ok/ok che non finiscono con echo: con «&& log_ok … || "
            "log_fail …» un successo conterebbe anche come fallito (.shellcheckrc, SC2015):"
        )
        for d in difetti:
            print(f"  {d}")
        return 1
    copie = log_definite_fuori_dalla_libreria(file)
    if copie:
        print(f"ROSSO — funzioni di log ricopiate: si include {LIBRERIA_LOG}, non si ricopia:")
        for c in copie:
            print(f"  {c}")
        return 1
    return esegui(Cancello(
        nome="shellcheck",
        registro=REGISTRO,
        scopo=_SCOPO,
        rileva=rileva,
        comando="scripts/check_shellcheck_baseline.py",
    ))


if __name__ == "__main__":
    sys.exit(main())
