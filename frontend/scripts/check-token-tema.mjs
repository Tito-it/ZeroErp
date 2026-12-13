// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript (Node, standalone — nessuna dipendenza)
// Scopo: Guard dei TOKEN DEL TEMA (frontend-standards §Stili CSS,
//        «Architettura a due livelli»). Un componente chiede un colore, un
//        raggio o una misura per il suo SIGNIFICATO (`--app-*`, in theme.css),
//        mai per la tinta di PrimeVue (`--p-*`).
//
//   Il difetto che previene: un `var(--p-surface-200)` scritto in un
//   componente e' un colore fisso del tema chiaro — in dark (il default) un
//   bordo quasi bianco — e una tinta che, il giorno in cui il significato
//   cambia, va cercata file per file. Al 2026-12-12 sono a zero i componenti
//   (erano 63) e i fogli globali `main.css` e `auth-pages.css` (erano 33):
//   da qui il numero non risale.
//
//   Cosa conta: ogni `var(--p-` nei `.vue`, nei `.js` e nei `.css` di src/
//   (stili inline e stringhe di stile compresi), esclusi i commenti CSS e i
//   `.spec.js`. ⛔ Una sola sede, senza eccezioni: `assets/theme.css`, dove
//   ogni `--app-*` dice a quale tinta di PrimeVue punta.
//
//   Uso:
//     node scripts/check-token-tema.mjs
//   Exit 1 se un file fuori da theme.css scrive un `var(--p-*)` (li elenca tutti).
// ------------------------------------------------------------

import { readdirSync, readFileSync, statSync } from 'node:fs'
import { join, relative } from 'node:path'
import { fileURLToPath } from 'node:url'

const SRC = fileURLToPath(new URL('../src', import.meta.url))
const SEDE = join(SRC, 'assets', 'theme.css')

function fileSorgente(dir, acc = []) {
  for (const voce of readdirSync(dir)) {
    const p = join(dir, voce)
    if (statSync(p).isDirectory()) fileSorgente(p, acc)
    else if (/\.(vue|js|css)$/.test(voce) && !voce.endsWith('.spec.js') && p !== SEDE) acc.push(p)
  }
  return acc
}

const violazioni = []
for (const f of fileSorgente(SRC)) {
  // I commenti CSS non contano: un token citato in una nota non e' una regola.
  // Si svuotano tenendo gli a capo, cosi' il numero di riga resta giusto.
  const testo = readFileSync(f, 'utf8').replace(/\/\*[\s\S]*?\*\//g, m => m.replace(/[^\n]/g, ''))
  for (const m of testo.matchAll(/var\(\s*(--p-[\w-]+)/g)) {
    const riga = testo.slice(0, m.index).split('\n').length
    violazioni.push(`${relative(SRC, f)}:${riga}  (${m[1]})`)
  }
}

if (violazioni.length) {
  console.error('✗ Token di PrimeVue scritti fuori da theme.css: usa il token `--app-*` del significato.')
  console.error('  Se il significato non ha ancora un nome, nasce in theme.css, con il valore per il tema chiaro.')
  for (const v of violazioni) console.error(`  ${v}`)
  process.exit(1)
}
console.log('✓ token-tema: nessun var(--p-*) fuori da theme.css')
