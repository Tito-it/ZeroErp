// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: presidio del motore delle scorciatoie globali (Tid, 2026-11-29):
//        modificatori esatti, tasto fisico per Alt (il Mac con Option scrive
//        «∑»), campi e pagina coperta — e che nessuna voce di `SHORTCUTS`
//        dichiari un tasto che il browser si riserva.
// ------------------------------------------------------------
import { effectScope } from 'vue'
import { drawerAperti, useDrawerInCima } from './useDrawerInCima'
import { describe, expect, it } from 'vitest'
import { SHORTCUTS } from '../constants'
import { agisce, corrisponde } from './useKeyboardShortcuts'

function tasto(extra) {
  return { key: '', code: '', ctrlKey: false, metaKey: false, altKey: false, shiftKey: false, target: { tagName: 'DIV' }, ...extra }
}
const libera = () => false
const coperta = () => true

describe('useKeyboardShortcuts: la combinazione', () => {
  it('Alt+W si riconosce dal tasto fisico, anche quando il Mac scrive «∑»', () => {
    expect(corrisponde(SHORTCUTS.CLOSE_TAB, tasto({ key: 'w', code: 'KeyW', altKey: true }))).toBe(true)
    expect(corrisponde(SHORTCUTS.CLOSE_TAB, tasto({ key: '∑', code: 'KeyW', altKey: true }))).toBe(true)
  })

  it('i modificatori sono esatti: Ctrl+Alt+W (AltGr) e Alt+Shift+W non chiudono la scheda', () => {
    expect(corrisponde(SHORTCUTS.CLOSE_TAB, tasto({ code: 'KeyW', altKey: true, ctrlKey: true }))).toBe(false)
    expect(corrisponde(SHORTCUTS.CLOSE_TAB, tasto({ code: 'KeyW', altKey: true, shiftKey: true }))).toBe(false)
    expect(corrisponde(SHORTCUTS.SPLIT_CLOSE, tasto({ code: 'KeyW', altKey: true, shiftKey: true }))).toBe(true)
  })

  it('Alt+PagGiu\'/PagSu sono successiva e precedente; senza Alt no', () => {
    expect(corrisponde(SHORTCUTS.NEXT_TAB, tasto({ key: 'PageDown', altKey: true }))).toBe(true)
    expect(corrisponde(SHORTCUTS.PREV_TAB, tasto({ key: 'PageUp', altKey: true }))).toBe(true)
    expect(corrisponde(SHORTCUTS.NEXT_TAB, tasto({ key: 'PageDown' }))).toBe(false)
  })

  it('Ctrl vale anche ⌘, e una voce Ctrl non scatta con Alt in piu\'', () => {
    expect(corrisponde(SHORTCUTS.SEARCH, tasto({ key: 'k', metaKey: true }))).toBe(true)
    expect(corrisponde(SHORTCUTS.SEARCH, tasto({ key: 'k', ctrlKey: true, altKey: true }))).toBe(false)
  })
})

describe('useKeyboardShortcuts: quando agisce', () => {
  const nelCampo = { target: { tagName: 'INPUT' } }

  it('il cambio scheda vale anche nei campi, la chiusura no', () => {
    expect(agisce(SHORTCUTS.NEXT_TAB, tasto({ key: 'PageDown', altKey: true, ...nelCampo }), libera)).toBe(true)
    expect(agisce(SHORTCUTS.CLOSE_TAB, tasto({ code: 'KeyW', altKey: true, ...nelCampo }), libera)).toBe(false)
  })

  it('con un dialog aperto i tasti delle schede non agiscono', () => {
    for (const voce of [SHORTCUTS.NEXT_TAB, SHORTCUTS.PREV_TAB, SHORTCUTS.CLOSE_TAB, SHORTCUTS.SPLIT_CLOSE]) {
      expect(voce.soloSenzaDialog).toBe(true)
    }
    expect(agisce(SHORTCUTS.CLOSE_TAB, tasto({ code: 'KeyW', altKey: true }), coperta)).toBe(false)
    expect(agisce(SHORTCUTS.CLOSE_TAB, tasto({ code: 'KeyW', altKey: true }), libera)).toBe(true)
  })

  // ⭐ D16 (Tid, 2026-12-07, giro 4 di brief-fe-content-tab-piu-schede-
  //    stessa-pagina): il velo del drawer lascia scoperta la barra delle
  //    schede, quindi i tasti delle schede agiscono anche col drawer aperto.
  //    Fino a quel giorno un drawer li spegneva come un dialog.
  it('con un drawer aperto i tasti delle schede agiscono: lo copre solo un dialog', () => {
    const scope = effectScope()
    scope.run(() => useDrawerInCima(() => true))
    expect(drawerAperti()).toBe(1)
    expect(agisce(SHORTCUTS.NEXT_TAB, tasto({ key: 'PageDown', altKey: true }))).toBe(true)
    expect(agisce(SHORTCUTS.CLOSE_TAB, tasto({ code: 'KeyW', altKey: true }))).toBe(true)
    scope.stop()
  })

  // ⭐ Dal 2026-11-29 (Tid) le SEZIONI: con Maiusc, sul livello davanti
  //    (`sezioniInterne.js`) — anche coperti e nei campi. Senza Maiusc resta
  //    la scheda: i due gesti non si toccano.
  it('le sezioni (Alt+Maiusc+PagGiù/PagSu) agiscono anche coperte e nei campi', () => {
    for (const voce of [SHORTCUTS.NEXT_SECTION, SHORTCUTS.PREV_SECTION]) {
      expect(agisce(voce, tasto({ key: voce.key, altKey: true, shiftKey: true }), coperta)).toBe(true)
      expect(agisce(voce, tasto({ key: voce.key, altKey: true, shiftKey: true, ...nelCampo }), libera)).toBe(true)
    }
    expect(corrisponde(SHORTCUTS.NEXT_TAB, tasto({ key: 'PageDown', altKey: true, shiftKey: true }))).toBe(false)
    expect(corrisponde(SHORTCUTS.NEXT_SECTION, tasto({ key: 'PageDown', altKey: true }))).toBe(false)
  })

  it('le altre voci restano com\'erano: fuori dai campi, anche sotto un drawer', () => {
    expect(agisce(SHORTCUTS.SEARCH, tasto({ key: 'k', ctrlKey: true }), coperta)).toBe(true)
    expect(agisce(SHORTCUTS.SEARCH, tasto({ key: 'k', ctrlKey: true, ...nelCampo }), libera)).toBe(false)
  })
})

describe('SHORTCUTS: nessun tasto riservato dal browser', () => {
  // 🔴 Fino al 2026-11-29 le schede usavano Ctrl+Tab e Ctrl+W: il browser
  //    non li consegna alla pagina, e Ctrl+W / Ctrl+Shift+W chiudevano la
  //    scheda e la finestra del BROWSER, cioe' l'app intera.
  const RISERVATI = [
    { ctrl: true, key: 'Tab' },
    { ctrl: true, shift: true, key: 'Tab' },
    { ctrl: true, key: 'w' }, { ctrl: true, code: 'KeyW' },
    { ctrl: true, shift: true, key: 'w' }, { ctrl: true, shift: true, code: 'KeyW' },
    { ctrl: true, key: 't' }, { ctrl: true, key: 'n' },
    { ctrl: true, key: 'PageDown' }, { ctrl: true, key: 'PageUp' },
    { alt: true, key: 'ArrowLeft' }, { alt: true, key: 'ArrowRight' },
  ]
  const stessa = (a, b) => (a.ctrl || false) === (b.ctrl || false)
    && (a.alt || false) === (b.alt || false)
    && (a.shift || false) === (b.shift || false)
    && ((a.key && a.key.toLowerCase() === b.key?.toLowerCase()) || (a.code && a.code === b.code)
      || (a.code === 'KeyW' && b.key === 'w') || (b.code === 'KeyW' && a.key === 'w'))

  it.each(Object.entries(SHORTCUTS))('%s non e\' un tasto del browser', (_, voce) => {
    expect(RISERVATI.some(r => stessa(r, voce))).toBe(false)
  })
})
