#!/usr/bin/env python3
# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test del BB `registro_a_cricchetto` (i tre rossi, `--aggiorna` che
#        solo toglie, `--rigenera`) e del presidio `log_ok` di
#        `check_shellcheck_baseline`. Lo strumento e' finto: si prova il
#        cancello, non mypy ne' shellcheck. Ogni caso si costruisce.
# Uso:   python3 -m unittest scripts/test_cancelli_a_cricchetto.py
# ------------------------------------------------------------
"""
Indice test eseguiti:
 1) test_verde_quando_coincide
 2) test_rosso_su_un_rilievo_nuovo
 3) test_rosso_su_una_voce_sanata_non_tolta
 4) test_uscita_illeggibile_e_2
 5) test_aggiorna_toglie_e_non_aggiunge
 6) test_aggiorna_rifiuta_i_nuovi
 7) test_rigenera_riscrive_da_zero
 8) test_presidio_echo_in_fondo_va_bene
 9) test_presidio_rosso_su_log_ok_che_finisce_con_un_conteggio
10) test_presidio_rosso_su_una_definizione_su_piu_righe
11) test_copia_di_log_fuori_dalla_libreria_e_rossa
12) test_la_libreria_puo_definirle
"""
from __future__ import annotations

import contextlib
import io
import json
import sys
import tempfile
import unittest
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import check_shellcheck_baseline as sc
from registro_a_cricchetto import Cancello, UscitaIlleggibile, esegui, scrivi_registro


class RegistroACricchettoTests(unittest.TestCase):
    def setUp(self) -> None:
        self.cartella = tempfile.TemporaryDirectory()
        self.addCleanup(self.cartella.cleanup)
        self.registro = Path(self.cartella.name) / "registro.json"
        scrivi_registro(self.registro, "prova", Counter({("a.sh", "[SC1] x"): 2, ("b.sh", "[SC2] y"): 1}))

    def _esegui(self, attuali, *argv: str) -> tuple[int, str]:
        def rileva():
            if isinstance(attuali, Exception):
                raise attuali
            return Counter(attuali)

        cancello = Cancello(nome="finto", registro=self.registro, scopo="prova", rileva=rileva, comando="finto")
        uscita = io.StringIO()
        with contextlib.redirect_stdout(uscita):
            rc = esegui(cancello, list(argv))
        return rc, uscita.getvalue()

    def _letto(self) -> dict:
        return json.loads(self.registro.read_text(encoding="utf-8"))

    def test_verde_quando_coincide(self):
        rc, testo = self._esegui({("a.sh", "[SC1] x"): 2, ("b.sh", "[SC2] y"): 1})
        self.assertEqual(rc, 0, testo)

    def test_rosso_su_un_rilievo_nuovo(self):
        # Un terzo `[SC1] x` nello stesso file: e' nuovo anche se la chiave c'e'.
        rc, testo = self._esegui({("a.sh", "[SC1] x"): 3, ("b.sh", "[SC2] y"): 1})
        self.assertEqual(rc, 1)
        self.assertIn("NUOVI", testo)

    def test_rosso_su_una_voce_sanata_non_tolta(self):
        rc, testo = self._esegui({("a.sh", "[SC1] x"): 2})
        self.assertEqual(rc, 1)
        self.assertIn("SANATI", testo)

    def test_uscita_illeggibile_e_2(self):
        rc, testo = self._esegui(UscitaIlleggibile("crash"))
        self.assertEqual(rc, 2)
        self.assertIn("illeggibile", testo)

    def test_aggiorna_toglie_e_non_aggiunge(self):
        rc, _ = self._esegui({("a.sh", "[SC1] x"): 1}, "--aggiorna")
        self.assertEqual(rc, 0)
        self.assertEqual(self._letto()["rilievi"], {"a.sh": {"[SC1] x": 1}})
        self.assertEqual(self._letto()["totale"], 1)

    def test_aggiorna_rifiuta_i_nuovi(self):
        prima = self.registro.read_text(encoding="utf-8")
        rc, testo = self._esegui({("c.sh", "[SC3] z"): 1}, "--aggiorna")
        self.assertEqual(rc, 1)
        self.assertIn("non li accetta", testo)
        self.assertEqual(self.registro.read_text(encoding="utf-8"), prima)

    def test_rigenera_riscrive_da_zero(self):
        rc, _ = self._esegui({("c.sh", "[SC3] z"): 1}, "--rigenera")
        self.assertEqual(rc, 0)
        self.assertEqual(self._letto()["rilievi"], {"c.sh": {"[SC3] z": 1}})


class PresidioLogOkTests(unittest.TestCase):
    def setUp(self) -> None:
        self.cartella = tempfile.TemporaryDirectory()
        self.addCleanup(self.cartella.cleanup)
        self.radice = Path(self.cartella.name)
        self._vera = sc.RADICE
        sc.RADICE = self.radice
        self.addCleanup(setattr, sc, "RADICE", self._vera)

    def _difetti(self, testo: str) -> list[str]:
        (self.radice / "s.sh").write_text(testo, encoding="utf-8")
        return sc.log_ok_che_non_finiscono_con_echo(["s.sh"])

    def test_presidio_echo_in_fondo_va_bene(self):
        self.assertEqual(self._difetti(
            'log_ok()   { ((PASS++)) || true; echo -e "OK $1"; }\n'
            'ok() { echo "  ✅ $1"; }\n'
            'log_fail() { ((FAIL++)); }\n'
        ), [])

    # Il caso che il presidio esiste per fermare: con `((PASS++))` in fondo il
    # primo successo ritorna 1, e `&& log_ok … || log_fail …` lancia anche il
    # fallimento.
    def test_presidio_rosso_su_log_ok_che_finisce_con_un_conteggio(self):
        difetti = self._difetti('log_ok() { echo "OK $1"; ((PASS++)); }\n')
        self.assertEqual(len(difetti), 1)
        self.assertIn("s.sh:1", difetti[0])
        self.assertIn("((PASS++))", difetti[0])

    def test_presidio_rosso_su_una_definizione_su_piu_righe(self):
        difetti = self._difetti('log_ok() {\n  echo "OK $1"\n}\n')
        self.assertEqual(len(difetti), 1)
        self.assertIn("piu' righe", difetti[0])


class PresidioLibreriaLogTests(unittest.TestCase):
    def setUp(self) -> None:
        self.cartella = tempfile.TemporaryDirectory()
        self.addCleanup(self.cartella.cleanup)
        self.radice = Path(self.cartella.name)
        self._vera = sc.RADICE
        sc.RADICE = self.radice
        self.addCleanup(setattr, sc, "RADICE", self._vera)

    def _copie(self, nome: str, testo: str) -> list[str]:
        percorso = self.radice / nome
        percorso.parent.mkdir(parents=True, exist_ok=True)
        percorso.write_text(testo, encoding="utf-8")
        return sc.log_definite_fuori_dalla_libreria([nome])

    def test_copia_di_log_fuori_dalla_libreria_e_rossa(self):
        copie = self._copie("smoke-nuovo.sh", 'log_fail() { echo "FAIL $1"; }\nlog_ok "x"\n')
        self.assertEqual(len(copie), 1)
        self.assertIn("smoke-nuovo.sh:1: log_fail", copie[0])

    def test_la_libreria_puo_definirle(self):
        self.assertEqual(self._copie(sc.LIBRERIA_LOG, 'log_ok() { echo "OK $1"; }\n'), [])


if __name__ == "__main__":
    unittest.main()
