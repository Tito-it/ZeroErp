// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il BB del riallineamento delle righe per pagina (`core/allineaMisuraConfig`).
//
// Indice test:
//   1. il primo caricamento applica la misura della configurazione
//   2. una ricarica con la stessa misura non applica niente
//   3. una misura nuova della configurazione si applica
//   4. config senza misura: niente
//   5. reset: la stessa misura si riapplica
//   6. due allineatori non condividono memoria
//   — lo schermo piccolo —
//   7. lo standard (preset) si applica alla compatta; uno piu' piccolo resta
//   8. ⭐ la misura scelta dall'utente vale com'e'
//   9. tolta la preferenza con lo stesso numero, torna la regola dello schermo
//  10. `corrente` segue lo schermo, e una config riletta dopo non si riapplica
// ------------------------------------------------------------

import { afterEach, describe, it, expect, vi } from 'vitest'
import { allineaMisuraConfig } from './allineaMisuraConfig'

describe('allineaMisuraConfig', () => {
  it('1. il primo caricamento applica la misura', () => {
    expect(allineaMisuraConfig().daApplicare({ pagina_dimensione: 10 })).toBe(10)
  })

  it('2. una ricarica con la stessa misura non applica niente', () => {
    const a = allineaMisuraConfig()
    a.daApplicare({ pagina_dimensione: 10 })
    expect(a.daApplicare({ pagina_dimensione: 10 })).toBeNull()
  })

  it('3. una misura nuova della configurazione si applica', () => {
    const a = allineaMisuraConfig()
    a.daApplicare({ pagina_dimensione: 10 })
    expect(a.daApplicare({ pagina_dimensione: 50 })).toBe(50)
  })

  it('4. config senza misura: niente', () => {
    const a = allineaMisuraConfig()
    expect(a.daApplicare(null)).toBeNull()
    expect(a.daApplicare({})).toBeNull()
  })

  it('5. reset: la stessa misura si riapplica', () => {
    const a = allineaMisuraConfig()
    a.daApplicare({ pagina_dimensione: 10 })
    a.reset()
    expect(a.daApplicare({ pagina_dimensione: 10 })).toBe(10)
  })

  it('6. due allineatori non condividono memoria', () => {
    const a = allineaMisuraConfig()
    const b = allineaMisuraConfig()
    a.daApplicare({ pagina_dimensione: 10 })
    expect(b.daApplicare({ pagina_dimensione: 10 })).toBe(10)
  })
})

describe('allineaMisuraConfig — lo schermo piccolo', () => {
  const schermo = (piccolo) => vi.stubGlobal('window', { matchMedia: () => ({ matches: piccolo }) })
  const config = (misura, origine = 'sistema') => ({
    pagina_dimensione: misura, origine: { pagina_dimensione: origine },
  })
  afterEach(() => vi.unstubAllGlobals())

  it('7. lo standard non supera la compatta; uno piu\' piccolo resta', () => {
    schermo(true)
    expect(allineaMisuraConfig().daApplicare(config(25))).toBe(10)
    expect(allineaMisuraConfig().daApplicare(config(50, 'ruolo'))).toBe(10)
    expect(allineaMisuraConfig().daApplicare(config(5))).toBe(5)
  })

  it('8. la misura scelta dall\'utente vale com\'e\'', () => {
    schermo(true)
    expect(allineaMisuraConfig().daApplicare(config(50, 'preferenza'))).toBe(50)
  })

  it('9. tolta la preferenza, lo stesso numero torna alla regola dello schermo', () => {
    schermo(true)
    const a = allineaMisuraConfig()
    expect(a.daApplicare(config(25, 'preferenza'))).toBe(25)
    expect(a.daApplicare(config(25))).toBe(10)
  })

  it('10. `corrente` segue lo schermo; la config riletta non si riapplica', () => {
    schermo(true)
    const a = allineaMisuraConfig()
    expect(a.corrente()).toBeNull()
    a.daApplicare(config(50))
    expect(a.corrente()).toBe(10)
    schermo(false)
    expect(a.corrente()).toBe(50)
    expect(a.daApplicare(config(50))).toBeNull()
  })
})
