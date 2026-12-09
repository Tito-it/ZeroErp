// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Fissa il FILTRO COMUNE della lista indirizzi: il campo mostra il
//        comune che lo store applica (`bindLookup`, l'oggetto in
//        `comune_id_obj`), anche quando la lista rimonta.
// Note: ⚠️ Fino al 2026-12-08 il comune stava in un `ref` locale. Lo store
//       degli indirizzi e' unico e sopravvive alla chiusura della scheda:
//       riaperta la pagina, la lista si caricava filtrata su un comune che il
//       campo non mostrava, e nessun errore lo diceva.
//
// Indice test:
//   1) store col comune (gli ultimi filtri): il campo lo mostra, la lista si carica
//   2) comune scelto nel campo: lo store ha id e oggetto, una richiesta col comune
//   3) campo pulito: lo store perde id e oggetto, la lista si richiede
// ------------------------------------------------------------

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

vi.mock('../../core/composables/useListaConfigurabilePage', async () => {
  const { ref } = await import('vue')
  return {
    useListaConfigurabilePage: (store) => ({
      searchText: ref(''), onPage: vi.fn(), onSort: vi.fn(),
      applyFilters: () => store.fetchList(),
      paginatorProps: {}, tablePage: 1, listaRef: ref(null), dirty: ref(false),
      onConfigLoaded: vi.fn(), pageActions: [], perimetroBloccato: ref(false),
      mostraLista: ref(true), mostraSearchHint: ref(false),
    }),
  }
})
vi.mock('../../core/composables/useTabFreshness', () => ({ useTabFreshness: () => {} }))
const list = vi.fn(async () => ({ data: { data: { results: [], count: 0 } } }))
vi.mock('../api/anagrafiche', () => ({
  listIndirizzi: (...a) => list(...a), createIndirizzo: vi.fn(), updateIndirizzo: vi.fn(),
}))

const { monta } = await import('../../../test/montaggio')
const { useIndirizziStore } = await import('../stores/indirizzi')
const { default: IndirizziSearchTable } = await import('./IndirizziSearchTable.vue')

const Vuoto = defineComponent({ render: () => null })
// Il campo del comune: espone le sue prop, emette dal test.
const ComuneFinto = defineComponent({
  name: 'ComuneAutocomplete',
  props: { modelValue: { type: Number, default: null }, initialItem: { type: Object, default: null } },
  emits: ['update:modelValue', 'item-selected'],
  render: () => null,
})
const FiltriFinti = defineComponent({ setup: (_p, { slots }) => () => [slots.sempre?.(), slots.default?.()] })

const ROMA = { id: 5, descrizione: 'Roma', provincia_sigla: 'RM' }

let montata = null

async function montaLista() {
  montata = monta(IndirizziSearchTable, {}, {
    global: {
      stubs: {
        ListaConfigurabile: Vuoto, PageActionsBar: Vuoto, FiltriLista: FiltriFinti,
        ListaConfigStatusTag: Vuoto, SearchHint: Vuoto, ComuneAutocomplete: ComuneFinto,
      },
    },
  })
  await flushPromises()
  return montata.findComponent(ComuneFinto)
}

describe('IndirizziSearchTable — il filtro comune', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    list.mockClear()
    montata = null
  })
  afterEach(() => {
    montata?.unmount()
  })

  it('1) lo store ha un comune: il campo lo mostra, la lista si carica', async () => {
    const store = useIndirizziStore()
    store.filters.comune_id = ROMA.id
    store.filters.comune_id_obj = ROMA
    const campo = await montaLista()
    expect(campo.props('modelValue')).toBe(ROMA.id)
    expect(campo.props('initialItem')).toEqual(ROMA)
    expect(list).toHaveBeenCalledTimes(1)
    expect(list.mock.calls[0][0].comune_id).toBe(ROMA.id)
  })

  it('2) un comune scelto: lo store ha id e oggetto, una richiesta', async () => {
    const store = useIndirizziStore()
    const campo = await montaLista()
    expect(list).not.toHaveBeenCalled()
    campo.vm.$emit('update:modelValue', ROMA.id)
    campo.vm.$emit('item-selected', ROMA)
    await flushPromises()
    expect(store.filters.comune_id).toBe(ROMA.id)
    expect(store.filters.comune_id_obj).toEqual(ROMA)
    expect(list).toHaveBeenCalledTimes(1)
    expect(list.mock.calls[0][0].comune_id).toBe(ROMA.id)
    expect(campo.props('initialItem')).toEqual(ROMA)
  })

  it('3) il campo pulito: lo store perde id e oggetto', async () => {
    const store = useIndirizziStore()
    store.filters.comune_id = ROMA.id
    store.filters.comune_id_obj = ROMA
    const campo = await montaLista()
    campo.vm.$emit('update:modelValue', null)
    await flushPromises()
    expect(store.filters.comune_id).toBeNull()
    expect(store.filters.comune_id_obj).toBeNull()
    expect(campo.props('initialItem')).toBeNull()
  })
})
