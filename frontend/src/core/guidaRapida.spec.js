// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio della guida rapida (`guidaRapida.js`). Un tasto che
//        nessuno dice non esiste per chi non lo sa: ogni scorciatoia
//        globale e ogni azione con tasto deve stare nella guida. E ogni voce
//        deve avere la sua frase in it ed en, o il pannello e la pagina della
//        documentazione mostrerebbero la chiave al posto del testo.
//
// Indice test:
//  1. ogni voce di SHORTCUTS è nella guida
//  2. ogni tasto delle azioni a video (SCORCIATOIE) è nella guida
//  3. ogni tasto e ogni icona della guida esistono (niente costante sbagliata)
//  4. un disegno compare una volta sola fra le icone
//  5. ogni gruppo e ogni voce hanno la frase in it ed en
//  6. gli id sono unici in ciascuna delle due liste
// ------------------------------------------------------------
import { describe, expect, it } from 'vitest'
import it_ from '../locales/it.json'
import en from '../locales/en.json'
import { SHORTCUTS } from './constants'
import { SCORCIATOIE } from './composables/useScorciatoie'
import {
  GUIDA_ICONE, GUIDA_SCORCIATOIE, chiaveGruppo, chiaveIcona, chiaveScorciatoia,
} from './guidaRapida'

const vociScorciatoie = GUIDA_SCORCIATOIE.flatMap(g => g.voci)
const vociIcone = GUIDA_ICONE.flatMap(g => g.voci)

function testo(messages, chiave) {
  return chiave.split('.').reduce((o, pezzo) => o?.[pezzo], messages)
}

// Il disegno di una classe d'icona: `pi pi-spin pi-spinner` → `pi-spinner`.
function disegno(icona) {
  return icona.split(/\s+/).filter(c => c !== 'pi' && c !== 'pi-spin').join(' ')
}

describe('guida rapida', () => {
  it('ogni voce di SHORTCUTS è nella guida', () => {
    const tasti = new Set(vociScorciatoie.map(v => v.tasto))
    for (const [nome, voce] of Object.entries(SHORTCUTS)) {
      expect(tasti.has(voce), `SHORTCUTS.${nome} manca dalla guida rapida`).toBe(true)
    }
  })

  it('ogni tasto delle azioni a video è nella guida', () => {
    const tasti = new Set(vociScorciatoie.map(v => v.tasto))
    for (const [azione, tasto] of Object.entries(SCORCIATOIE)) {
      expect(tasti.has(tasto), `il tasto dell'azione «${azione}» manca dalla guida`).toBe(true)
    }
  })

  it('ogni tasto e ogni icona della guida esistono', () => {
    for (const v of vociScorciatoie) expect(v.tasto, v.id).toBeTruthy()
    for (const v of vociIcone) expect(typeof v.icona, v.id).toBe('string')
  })

  it('un disegno compare una volta sola fra le icone', () => {
    const visti = new Map()
    for (const v of vociIcone) {
      const d = disegno(v.icona)
      expect(visti.has(d), `«${v.id}» e «${visti.get(d)}» hanno lo stesso disegno: una riga sola`).toBe(false)
      visti.set(d, v.id)
    }
  })

  it('ogni gruppo e ogni voce hanno la frase in it ed en', () => {
    const chiavi = [
      ...GUIDA_SCORCIATOIE.map(g => chiaveGruppo(g.gruppo)),
      ...GUIDA_ICONE.map(g => chiaveGruppo(g.gruppo)),
      ...vociScorciatoie.map(v => chiaveScorciatoia(v.id)),
      ...vociIcone.map(v => chiaveIcona(v.id)),
    ]
    for (const chiave of chiavi) {
      expect(testo(it_, chiave), `${chiave} (it)`).toBeTruthy()
      expect(testo(en, chiave), `${chiave} (en)`).toBeTruthy()
    }
  })

  it('gli id sono unici in ciascuna delle due liste', () => {
    for (const voci of [vociScorciatoie, vociIcone]) {
      const id = voci.map(v => v.id)
      expect(new Set(id).size).toBe(id.length)
    }
  })
})
