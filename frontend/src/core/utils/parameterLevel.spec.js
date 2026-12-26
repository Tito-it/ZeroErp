// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// ------------------------------------------------------------
// Scopo: presidio di `ammettePersonalizzazione` (brief-db-parametri-senza-override
//        FE-1): la lista e il drawer dei parametri non offrono l'override dove
//        `fn_list_parameters_for_user` dice `ammette_override = false`.
//        Solo `false` esclude: un campo assente lascia la decisione al DB.
// ------------------------------------------------------------

import { describe, it, expect } from 'vitest'

import { ammettePersonalizzazione, puoPersonalizzare } from './parameterLevel'

describe('ammettePersonalizzazione', () => {
  it('false: il parametro vale per tutti', () => {
    expect(ammettePersonalizzazione({ ammette_override: false })).toBe(false)
  })

  it('true: si personalizza', () => {
    expect(ammettePersonalizzazione({ ammette_override: true })).toBe(true)
  })

  it('campo assente o parametro nullo: non esclude, il rifiuto resta del DB', () => {
    expect(ammettePersonalizzazione({})).toBe(true)
    expect(ammettePersonalizzazione(null)).toBe(true)
  })
})

// S-2 (brief-be-fe-db-verifica-sicurezza-2026-12): una soglia di autorizzazione
// la personalizza solo chi amministra.
describe('puoPersonalizzare', () => {
  it('una soglia: solo chi amministra', () => {
    const soglia = { ammette_override: true, soglia_autorizzazione: true }
    expect(puoPersonalizzare(soglia, false)).toBe(false)
    expect(puoPersonalizzare(soglia, true)).toBe(true)
  })

  it('un parametro libero: chiunque; uno uguale per tutti: nessuno', () => {
    expect(puoPersonalizzare({ ammette_override: true, soglia_autorizzazione: false }, false)).toBe(true)
    expect(puoPersonalizzare({ ammette_override: false, soglia_autorizzazione: true }, true)).toBe(false)
  })
})
