// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: La larghezza da dichiarare perche' una colonna sia resa larga quanto
//        il mouse ha chiesto (`larghezzaDaDichiarare`). Il gesto lo prova
//        `ListaConfigurabile.spec.js`; la resa vera e' del browser, e in jsdom
//        non c'e'.
// ------------------------------------------------------------

import { describe, expect, it } from 'vitest'
import { larghezzaDaDichiarare } from './useRidimensionaColonne'

describe('larghezzaDaDichiarare', () => {
  it('con la colonna azioni: quella chiesta', () => {
    expect(larghezzaDaDichiarare(300.4, { haAzioni: true, totale: 1300, altre: 440 })).toBe(300)
  })

  it('senza azioni e con spazio che avanza: la quota che il browser rende larga cosi\'', () => {
    const w = larghezzaDaDichiarare(513, { haAzioni: false, totale: 1300, altre: 440 })
    expect(w).toBe(287)
    expect(Math.round((w * 1300) / (w + 440))).toBe(513)
  })

  it('senza azioni ma senza spazio che avanza: quella chiesta', () => {
    expect(larghezzaDaDichiarare(900, { haAzioni: false, totale: 1300, altre: 440 })).toBe(900)
    expect(larghezzaDaDichiarare(1300, { haAzioni: false, totale: 1300, altre: 0 })).toBe(1300)
  })
})
