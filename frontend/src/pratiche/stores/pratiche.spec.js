// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: l'azienda delle pratiche e' quella su cui la sessione lavora, anche per
//        il SUPER_ADMIN che ne ha scelta una (Q-AG-9).
//
// Indice test:
//  1) con un'azienda scelta: lista, coda e creazione la portano
//  2) su «Tutti gli emittenti» lista e coda restano vuote, senza chiamate
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { createPinia, setActivePinia } from 'pinia'
import { defineComponent, h } from 'vue'
import { mount } from '@vue/test-utils'

const api = vi.hoisted(() => ({
  listPratiche: vi.fn(), createPratica: vi.fn(), fetchCodaLavoro: vi.fn(),
}))
// Il SUPER_ADMIN: nessuna azienda di permesso, solo quella scelta.
const auth = vi.hoisted(() => ({ emittenteCorrente: null, emittenteScritturaId: null }))
vi.mock('../api/pratiche-api', async (originale) => ({ ...await originale(), ...api }))
vi.mock('../../stores/auth', () => ({ useAuthStore: () => auth }))
vi.mock('../../core/misurePagina', async (originale) => ({
  ...await originale(), misuraPagina: () => 10,
}))

const { usePraticheStore } = await import('./pratiche')

function apriStore() {
  let store
  mount(defineComponent({ setup() { store = usePraticheStore(); return () => h('div') } }))
  return store
}

beforeEach(() => {
  setActivePinia(createPinia())
  api.listPratiche.mockReset().mockResolvedValue({ data: { data: { count: 1, results: [{ id: 5 }] } } })
  api.createPratica.mockReset().mockResolvedValue({ data: { data: { id: 5 } } })
  api.fetchCodaLavoro.mockReset().mockResolvedValue({ data: { data: { results: [{ flusso_id: 9 }] } } })
})

describe('store pratiche: l\'azienda', () => {
  it('1) quella scelta dal SUPER_ADMIN vale per lista, coda e creazione', async () => {
    auth.emittenteScritturaId = 3
    const store = apriStore()
    await store.fetchList()
    expect(api.listPratiche.mock.calls[0][0]).toMatchObject({ emittente_fiscale_id: 3 })
    await store.loadCodaLavoro()
    expect(api.fetchCodaLavoro).toHaveBeenCalledWith({ emittente_fiscale_id: 3 })
    expect(store.codaLavoro).toEqual([{ flusso_id: 9 }])
    await store.create({ tipo_prestazione_id: 1 })
    expect(api.createPratica).toHaveBeenCalledWith({ tipo_prestazione_id: 1, emittente_fiscale_id: 3 })
  })

  it('2) su «Tutti gli emittenti» niente chiamate', async () => {
    auth.emittenteScritturaId = null
    const store = apriStore()
    await store.fetchList()
    await store.loadCodaLavoro()
    expect(api.listPratiche).not.toHaveBeenCalled()
    expect(api.fetchCodaLavoro).not.toHaveBeenCalled()
    expect(store.codaLavoro).toEqual([])
  })
})
