// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Fissa il contratto dello store della lista dei recuperi di numeri
//        (`vendite.recuperi_numeri`, K-20): parte piena, la `search` viaggia
//        con la regola delle liste (trim, da 3 caratteri), l'ordinamento
//        viaggia solo se scelto, e l'export (`paramsFiltro`) porta gli stessi
//        parametri della videata senza la finestra.
// Note: l'api e' una spia che risponde l'envelope vuoto.
//
// Indice test:
//  1. senza filtri: la fetch parte (lista piena), con la sola finestra
//  2. 1-2 caratteri: nessuna `search`
//  3. da 3 caratteri: `search` trimmata
//  4. ordinamento scelto: `order_by`/`order_dir` viaggiano
//  5. `paramsFiltro` = parametri della fetch meno `limit`/`offset`
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { createPinia, setActivePinia } from 'pinia'
import { nellaScheda } from '../../core/stores/storeDellaScheda'

vi.mock('../api/recuperiNumeri', () => ({
  listRecuperiNumeri: vi.fn(async () => ({ data: { data: { results: [], count: 0 } } })),
}))

import { listRecuperiNumeri } from '../api/recuperiNumeri'
import { useRecuperiNumeriStore } from './recuperiNumeri'

// Lo store e' per scheda: fuori da un setup si chiama da `nellaScheda`.
const useStore = () => nellaScheda(null, () => useRecuperiNumeriStore())
const ultimaChiamata = () => listRecuperiNumeri.mock.calls.at(-1)[0]

describe('vendite/recuperiNumeri — lo store della lista', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    listRecuperiNumeri.mockClear()
  })

  it('senza filtri la fetch parte, con la sola finestra', async () => {
    const store = useStore()
    await store.fetchList()
    expect(listRecuperiNumeri).toHaveBeenCalledTimes(1)
    const p = ultimaChiamata()
    expect(p).toMatchObject({ limit: store.filters.limit, offset: 0 })
    expect(p).not.toHaveProperty('search')
    expect(p).not.toHaveProperty('order_by')
  })

  it('1-2 caratteri: nessuna search', async () => {
    const store = useStore()
    store.filters.search = ' ab '
    await store.fetchList()
    expect(ultimaChiamata()).not.toHaveProperty('search')
  })

  it('da 3 caratteri: search viaggia, trimmata', async () => {
    const store = useStore()
    store.filters.search = '  FAT  '
    await store.fetchList()
    expect(ultimaChiamata().search).toBe('FAT')
  })

  it('l\'ordinamento scelto viaggia', async () => {
    const store = useStore()
    store.filters.order_by = 'numero_da'
    store.filters.order_dir = 'asc'
    await store.fetchList()
    expect(ultimaChiamata()).toMatchObject({ order_by: 'numero_da', order_dir: 'asc' })
  })

  it('l\'export porta i parametri della videata, senza finestra', async () => {
    const store = useStore()
    store.filters.search = 'storno'
    store.filters.order_by = 'data_recupero'
    store.filters.order_dir = 'desc'
    await store.fetchList()
    const { limit: _l, offset: _o, ...attesi } = ultimaChiamata()
    expect(store.paramsFiltro()).toEqual(attesi)
  })
})
