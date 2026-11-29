// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Fissa che cosa `SoggettoRuoloLookup` chiede al backend: il tipo di
//        ruolo, «solo con ruolo» e «solo utilizzabili» arrivano come parametri
//        del lookup, e senza prop non parte nessun filtro.
// Note: «solo utilizzabili» (D-BE-1, brief-db-revisione-anagrafiche §28.6 (1))
//       e' il picker del vettore della bolla e del PSP del canale: senza il
//       parametro il picker propone ruoli spenti, che il DB rifiuta dopo. È un
//       difetto che non da' errore a video. Le risposte arrivano a mano.
// Indice test:
//   1) senza prop: la sola ricerca
//   2) tipo di ruolo e «solo utilizzabili»: i due parametri
//   3) «solo con ruolo»: `con_ruolo`, senza «solo utilizzabili»
// ------------------------------------------------------------

import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest'
import { flushPromises } from '@vue/test-utils'

const chiamate = []
vi.mock('../apiCore', () => ({
  lookupSoggettiRuoli: (params) => {
    chiamate.push(params)
    return Promise.resolve({ data: { data: { results: [], total_count: 0, limit: 20 } } })
  },
}))

import SoggettoRuoloLookup from './SoggettoRuoloLookup.vue'
import { monta } from '../../../test/montaggio'

// Scopo: una ricerca come la fa l'operatore, oltre il debounce.
async function cerca(w, query = 'ros') {
  w.findComponent({ name: 'AutoComplete' }).vm.$emit('complete', { query })
  await vi.advanceTimersByTimeAsync(400)
  await flushPromises()
}

describe('SoggettoRuoloLookup — i filtri chiesti al backend', () => {
  beforeEach(() => {
    chiamate.length = 0
    vi.useFakeTimers()
  })
  afterEach(() => { vi.useRealTimers() })

  it('senza prop: la sola ricerca', async () => {
    const w = monta(SoggettoRuoloLookup, { modelValue: null })
    await cerca(w)
    expect(chiamate).toEqual([{ q: 'ros' }])
  })

  it('tipo di ruolo e «solo utilizzabili»: i due parametri', async () => {
    const w = monta(SoggettoRuoloLookup, { modelValue: null, tipoRuolo: 'VT', soloUtilizzabili: true })
    await cerca(w)
    expect(chiamate).toEqual([{ q: 'ros', tipo_ruolo: 'VT', solo_utilizzabili: true }])
  })

  it('«solo con ruolo»: `con_ruolo`, senza «solo utilizzabili»', async () => {
    const w = monta(SoggettoRuoloLookup, { modelValue: null, soloConRuolo: true })
    await cerca(w)
    expect(chiamate).toEqual([{ q: 'ros', con_ruolo: true }])
  })
})
