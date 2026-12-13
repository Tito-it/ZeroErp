// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio del deep-link del REGISTRO dei movimenti
//        (`?inventario_id=` / `?rettifica_id=` / `?trasferimento_id=`), passato a `useIngressoDaQuery`
//        al giro 5 di brief-fe-content-tab-piu-schede-stessa-pagina (gruppo 2,
//        D15). Il composable ha il suo spec: qui la regola della vista, cioe'
//        quale dei due filtri ALTERNATIVI vince e cosa si azzera.
// ------------------------------------------------------------

/*
Indice test eseguiti:
1) `?inventario_id=` filtra sul documento, azzera il floor e la pagina, pulisce la query
2) tutti e due validi: vince il primo di `FAMIGLIE` (inventario), l'altro si azzera
3) il primo non valido: vince il secondo, invece di nessuno
4) la vista dichiara lo store di casa (`{ diCasa: true }`, D8)
*/

import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest'
import { defineComponent, h, reactive } from 'vue'
import { flushPromises, mount } from '@vue/test-utils'

const route = reactive({ name: 'magazzino-movimenti', query: {} })
const router = { replace: vi.fn(({ query }) => { route.query = query }) }

vi.mock('vue-router', () => ({
  useRoute: () => route,
  useRouter: () => router,
}))

vi.mock('../../core/composables/useReadonlyMode', () => ({ useReadonlyMode: vi.fn() }))

vi.mock('../components/MovimentiSearchTable.vue', () => ({
  default: defineComponent({ name: 'MovimentiSearchTable', setup: () => () => h('div') }),
}))

const store = reactive({ filters: {} })
const useMovimentiStore = vi.fn(() => store)
vi.mock('../stores/movimenti', () => ({ useMovimentiStore: (...a) => useMovimentiStore(...a) }))

const { default: MovimentiView } = await import('./MovimentiView.vue')

const FILTRI_INIZIALI = {
  inventario_id: null,
  rettifica_id: null,
  trasferimento_id: null,
  data_da: '2026-10-01',
  offset: 40,
}

const montati = []
async function monta() {
  montati.push(mount(MovimentiView))
  await flushPromises()
}

describe('MovimentiView — deep-link dal documento', () => {
  beforeEach(() => {
    route.name = 'magazzino-movimenti'
    route.query = {}
    router.replace.mockClear()
    useMovimentiStore.mockClear()
    store.filters = { ...FILTRI_INIZIALI }
  })

  afterEach(() => {
    montati.splice(0).forEach((w) => w.unmount())
  })

  it('1) ?inventario_id= filtra sul documento, azzera floor e pagina, pulisce la query', async () => {
    route.query = { inventario_id: '5', altro: 'x' }
    await monta()
    expect(store.filters).toEqual({
      inventario_id: 5, rettifica_id: null, trasferimento_id: null, data_da: null, offset: 0,
    })
    expect(router.replace).toHaveBeenCalledTimes(1)
    expect(route.query).toEqual({ altro: 'x' })
  })

  it('2) tutti e due validi: vince l\'inventario, la rettifica si azzera', async () => {
    store.filters.rettifica_id = 3
    route.query = { rettifica_id: '7', inventario_id: '5' }
    await monta()
    expect(store.filters.inventario_id).toBe(5)
    expect(store.filters.rettifica_id).toBeNull()
    expect(route.query).toEqual({})
  })

  it('3) l\'inventario non valido: vince la rettifica', async () => {
    store.filters.inventario_id = 9
    route.query = { inventario_id: 'abc', rettifica_id: '7' }
    await monta()
    expect(store.filters.inventario_id).toBeNull()
    expect(store.filters.rettifica_id).toBe(7)
    expect(store.filters.data_da).toBeNull()
  })

  it('3-bis) ?trasferimento_id= filtra sul trasferimento e spegne gli altri', async () => {
    store.filters.rettifica_id = 3
    route.query = { trasferimento_id: '11' }
    await monta()
    expect(store.filters).toEqual({
      inventario_id: null, rettifica_id: null, trasferimento_id: 11, data_da: null, offset: 0,
    })
    expect(route.query).toEqual({})
  })

  it('4) la vista dichiara lo store di casa', async () => {
    await monta()
    expect(useMovimentiStore).toHaveBeenCalledWith({ diCasa: true })
    expect(store.filters).toEqual(FILTRI_INIZIALI)
  })
})
