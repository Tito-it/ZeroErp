#!/usr/bin/env python3
# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: IL REGISTRO A CRICCHETTO di uno strumento di analisi statica: i
#        rilievi ACCETTATI (l'arretrato), in un file JSON versionato, che deve
#        solo scendere. Lo strumento lo porta chi lo usa (`Cancello.rileva`):
#        qui stanno il confronto, la lettura e la scrittura del registro, le
#        opzioni e i messaggi, uguali per tutti.
#        ⭐ Regola del 2 (ok Tid, 2026-11-28): era scritto dentro
#        `check_mypy_baseline.py`; il secondo consumatore e'
#        `check_shellcheck_baseline.py`.
# Note:
#   ROSSO in tre casi, e solo in quelli:
#     1. un rilievo NUOVO — il codice nuovo nasce pulito;
#     2. un rilievo del registro che NON C'E' PIU' — sanato e non tolto: il
#        registro deve scendere, non restare largo a coprire ricadute future.
#        `--aggiorna` lo riscrive togliendo le voci sanate, e SOLO togliendo;
#     3. un'uscita dello strumento che `rileva` NON SA LEGGERE (crash,
#        configurazione rotta): «verde perche' non ha capito niente» e' la
#        forma piu' pericolosa di verde. `rileva` solleva `UscitaIlleggibile`.
#
#   ⭐ LA CHIAVE E' PER NOME, NON PER RIGA: file + chiave (codice e messaggio),
#      con un conteggio. Un registro con i numeri di riga diventa rosso per una
#      riga vuota aggiunta sopra il punto, e chi lo riscrive per farlo tacere
#      riscrive anche i rilievi veri. Stesso principio di
#      `apps/core/tests/test_schema_openapi_registro.py`.
#   ⚠️ LIMITE DICHIARATO: due rilievi identici nello stesso file sono la stessa
#      chiave col conteggio 2. Se uno si sana e un altro identico nasce altrove
#      nello stesso file, il conteggio non cambia e il cancello non lo vede.
#
#   ⛔ `--rigenera` riscrive il registro DA ZERO, quindi anche aggiungendo. Si
#      usa solo con una decisione (la nascita del registro, un cambio di
#      versione dello strumento), e il diff del registro lo mostra a chi rivede.
# ------------------------------------------------------------
from __future__ import annotations

import argparse
import json
from collections import Counter
from collections.abc import Callable, Sequence
from dataclasses import dataclass
from pathlib import Path

RADICE = Path(__file__).resolve().parent.parent

Rilievi = Counter[tuple[str, str]]


class UscitaIlleggibile(Exception):
    """Lo strumento ha risposto qualcosa che non e' un elenco di rilievi."""


# Scopo: un cancello: come si chiama lo strumento, dove sta il suo registro,
#        la frase `_scopo` scritta in testa al registro e la funzione che lo
#        lancia e ritorna i rilievi come Counter di (file, chiave).
#        `comando`: come lo si rilancia, per il messaggio dei sanati.
@dataclass(frozen=True)
class Cancello:
    nome: str
    registro: Path
    scopo: str
    rileva: Callable[[], Rilievi]
    comando: str


def leggi_registro(percorso: Path) -> Rilievi:
    if not percorso.exists():
        return Counter()
    dati = json.loads(percorso.read_text(encoding="utf-8"))
    registro: Rilievi = Counter()
    for file, voci in dati.get("rilievi", {}).items():
        for chiave, conteggio in voci.items():
            registro[(file, chiave)] = int(conteggio)
    return registro


def scrivi_registro(percorso: Path, scopo: str, registro: Rilievi) -> None:
    per_file: dict[str, dict[str, int]] = {}
    for (file, chiave), conteggio in sorted(registro.items()):
        if conteggio > 0:
            per_file.setdefault(file, {})[chiave] = conteggio
    percorso.write_text(
        json.dumps(
            {"_scopo": scopo, "totale": sum(registro.values()), "rilievi": per_file},
            ensure_ascii=False,
            indent=2,
        )
        + "\n",
        encoding="utf-8",
    )


def _stampa(titolo: str, voci: Rilievi) -> None:
    print(f"\n{titolo} ({sum(voci.values())}):")
    for (file, chiave), conteggio in sorted(voci.items()):
        print(f"  {file}: {chiave}" + (f"  (x{conteggio})" if conteggio > 1 else ""))


# Scopo: il cancello vero e proprio: legge le opzioni, lancia lo strumento,
#        confronta col registro. Ritorna il codice d'uscita (0 verde, 1 rosso,
#        2 uscita illeggibile).
def esegui(cancello: Cancello, argv: Sequence[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=f"Cancello a cricchetto di {cancello.nome}")
    gruppo = parser.add_mutually_exclusive_group()
    gruppo.add_argument(
        "--aggiorna", action="store_true",
        help="toglie dal registro le voci sanate (solo togliere: mai aggiungere)",
    )
    gruppo.add_argument(
        "--rigenera", action="store_true",
        help="riscrive il registro DA ZERO con i rilievi di oggi (decisione esplicita)",
    )
    args = parser.parse_args(argv)

    try:
        attuali = cancello.rileva()
    except UscitaIlleggibile as exc:
        print(f"ROSSO — uscita di {cancello.nome} illeggibile, nessun giudizio possibile.\n{exc}")
        return 2

    if args.rigenera:
        scrivi_registro(cancello.registro, cancello.scopo, attuali)
        print(f"Registro riscritto da zero: {sum(attuali.values())} rilievi in {cancello.registro}")
        return 0

    registro = leggi_registro(cancello.registro)
    nuovi = attuali - registro
    sanati = registro - attuali

    if args.aggiorna:
        if nuovi:
            _stampa("ROSSO — rilievi NUOVI: --aggiorna non li accetta", nuovi)
            return 1
        scrivi_registro(cancello.registro, cancello.scopo, registro - sanati)
        print(f"Registro aggiornato: tolte {sum(sanati.values())} voci sanate.")
        return 0

    rosso = False
    if nuovi:
        _stampa("ROSSO — rilievi NUOVI (il codice nuovo nasce pulito)", nuovi)
        rosso = True
    if sanati:
        _stampa(
            "ROSSO — rilievi SANATI ma ancora nel registro "
            f"(togli le voci: {cancello.comando} --aggiorna)",
            sanati,
        )
        rosso = True
    if rosso:
        return 1
    try:
        dove = cancello.registro.relative_to(RADICE)
    except ValueError:
        dove = cancello.registro
    print(
        f"{cancello.nome}: {sum(attuali.values())} rilievi, tutti nel registro "
        f"({dove}). Nessuno nuovo, nessuno sanato da togliere."
    )
    return 0
