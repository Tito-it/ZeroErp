// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Fissa la COLONNA DI PARTENZA di `useSearchTable` (Tid, 2026-12-07):
//        sulla colonna dell'ordinamento del preset `paginatorProps` dichiara
//        `removableSort: false`, e il giro dell'intestazione e' solo
//        crescente <-> decrescente. Il passo «niente» li' chiederebbe la lista
//        senza `order_by`, e il backend rimetterebbe il preset: un clic a vuoto.
// Note: ⚠️ Il caso che conta e' il SECONDO: dopo un clic esplicito il backend
//       non manda piu' `meta.ordinamento` (lo dice solo sulla richiesta senza
//       `order_by`), e la colonna di partenza va ricordata, non riletta.
//       Che `<ListaConfigurabile>` rispetti la prop lo prova il suo test 15.
//
// Indice test:
//   1) la partenza dal preset: `removableSort: false` sulla sua colonna
//   2) ⭐ dopo un clic esplicito sulla stessa colonna la partenza si ricorda
//   3) su un'altra colonna il giro resta pieno (nessun `removableSort`)
//   4) tolto l'ordinamento dall'altra colonna si torna alla partenza
//   5) un preset senza ordinamento non ha colonna di partenza
// ------------------------------------------------------------

import { describe, it, expect, vi } from 'vitest'
import { defineComponent, h, nextTick, reactive } from 'vue'
import { mount } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

vi.mock('vue-router', () => ({ useRoute: () => ({ query: {} }) }))
vi.mock('vue-i18n', () => ({ useI18n: () => ({ t: (k) => k }) }))
// jsdom non ha `matchMedia`, che `useSearchTable` legge per le righe compatte.
window.matchMedia ??= () => ({
  matches: false, addEventListener: () => {}, removeEventListener: () => {},
})

import { useSearchTable } from './useSearchTable'

const PRESET = { order_by: 'data', order_dir: 'desc' }

// Scopo: lo store minimo che `useSearchTable` legge. `rispondi(meta)` fa cio'
//        che fa `useListaEmptyStateFetch` all'arrivo della risposta.
function creaStore() {
  const store = reactive({
    $id: 'spec-search-table',
    filters: { search: '', limit: 7, offset: 0, order_by: null, order_dir: null },
    ordinamentoApplicato: null,
    totalRecords: 0,
    hasSearched: true,
    loading: false,
    fetchList: vi.fn(),
  })
  const rispondi = async (ordinamento) => {
    store.ordinamentoApplicato = ordinamento
    await nextTick()
  }
  return { store, rispondi }
}

function monta(store) {
  let api
  mount(defineComponent({
    setup() {
      api = useSearchTable(store)
      return () => h('div')
    },
  }))
  return api
}

describe('useSearchTable — la colonna di partenza', () => {
  setActivePinia(createPinia())

  it('1) la partenza dal preset: `removableSort: false` sulla sua colonna', async () => {
    const { store, rispondi } = creaStore()
    const st = monta(store)
    await rispondi(PRESET)
    expect(st.paginatorProps.value).toMatchObject({
      sortField: 'data', sortOrder: -1, removableSort: false,
    })
  })

  it('2) dopo un clic esplicito sulla stessa colonna la partenza si ricorda', async () => {
    const { store, rispondi } = creaStore()
    const st = monta(store)
    await rispondi(PRESET)
    st.onSort({ sortField: 'data', sortOrder: 1 })
    // La risposta a una richiesta CON `order_by` non porta `meta.ordinamento`.
    await rispondi(null)
    expect(st.paginatorProps.value).toMatchObject({
      sortField: 'data', sortOrder: 1, removableSort: false,
    })
  })

  it('3) su un\'altra colonna il giro resta pieno (nessun `removableSort`)', async () => {
    const { store, rispondi } = creaStore()
    const st = monta(store)
    await rispondi(PRESET)
    st.onSort({ sortField: 'codice', sortOrder: 1 })
    await rispondi(null)
    expect(st.paginatorProps.value.sortField).toBe('codice')
    expect(st.paginatorProps.value).not.toHaveProperty('removableSort')
  })

  it('4) tolto l\'ordinamento dall\'altra colonna si torna alla partenza', async () => {
    const { store, rispondi } = creaStore()
    const st = monta(store)
    await rispondi(PRESET)
    st.onSort({ sortField: 'codice', sortOrder: -1 })
    await rispondi(null)
    st.onSort({ sortField: null, sortOrder: null })
    expect(store.filters.order_by).toBeNull()
    await rispondi(PRESET)
    expect(st.paginatorProps.value).toMatchObject({
      sortField: 'data', sortOrder: -1, removableSort: false,
    })
  })

  it('5) un preset senza ordinamento non ha colonna di partenza', async () => {
    const { store, rispondi } = creaStore()
    const st = monta(store)
    await rispondi(null)
    st.onSort({ sortField: 'data', sortOrder: 1 })
    await rispondi(null)
    expect(st.paginatorProps.value.sortField).toBe('data')
    expect(st.paginatorProps.value).not.toHaveProperty('removableSort')
  })
})
