// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Fissa D7 (e D14) di brief-fe-content-tab-piu-schede-stessa-pagina
//        (Tid, 2026-12-07): il termine della ricerca universale arriva solo
//        alla lista in cui si atterra; le altre liste aperte restano ferme.
//        Fino a quel giorno ogni lista viva seguiva `ctx.searchTerm`.
//
// Indice test:
//   1) ⭐ due schede della stessa pagina: `?search=` lo prende solo l'attiva
//   2) `ctx.searchTerm` che cambia non sposta le liste gia' aperte
//   3) una lista che nasce dopo parte dal termine del contesto
//   4) la query di un'altra pagina non tocca la lista
//   5) ⛔ una lista che nasce con una ricerca gia' nello store la mostra nella casella
// ------------------------------------------------------------

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, reactive } from 'vue'
import { flushPromises, mount } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

const route = reactive({ path: '/lista', query: {} })
vi.mock('vue-router', () => ({ useRoute: () => route }))
vi.mock('vue-i18n', () => ({ useI18n: () => ({ t: (k) => k }) }))
window.matchMedia ??= () => ({
  matches: false, addEventListener: () => {}, removeEventListener: () => {},
})

import { useSearchTable } from './useSearchTable'
import { contenitoreScheda } from '../scheda'
import { useTabsStore } from '../../stores/tabs'
import { useContextStore } from '../../stores/context'

function creaStore() {
  return reactive({
    $id: 'spec-ricerca-universale',
    filters: { search: '', limit: 7, offset: 0, order_by: null, order_dir: null },
    totalRecords: 0,
    hasSearched: true,
    loading: false,
    fetchList: vi.fn(),
  })
}

const montati = []

// Una lista, nella scheda `schedaId` (o senza scheda).
// L'API del composable, fuori dallo store finto: dentro un `reactive` i suoi
// ref verrebbero scartati.
const api = new WeakMap()

function montaLista(schedaId = null, store = creaStore()) {
  const Lista = defineComponent({
    setup() {
      api.set(store, useSearchTable(store))
      return () => h('div')
    },
  })
  montati.push(schedaId
    ? mount(contenitoreScheda(schedaId), { props: { vista: Lista } })
    : mount(Lista))
  return store
}

describe('useSearchTable — la ricerca universale arriva solo dove si atterra', () => {
  let tabs
  beforeEach(() => {
    sessionStorage.clear()
    setActivePinia(createPinia())
    tabs = useTabsStore()
    route.path = '/lista'
    route.query = {}
  })
  afterEach(() => montati.splice(0).forEach(w => w.unmount()))

  it('1) ⭐ due schede della stessa pagina: `?search=` lo prende solo l\'attiva', async () => {
    const a = tabs.openTab({ path: '/lista', domain: 'd' })
    const b = tabs.openTab({ path: '/lista', domain: 'd', nuova: true })
    const listaA = montaLista(a.id)
    const listaB = montaLista(b.id)
    expect(tabs.activeTabId).toBe(b.id)
    route.query = { search: 'bianchi' }
    await flushPromises()
    expect(listaB.filters.search).toBe('bianchi')
    expect(listaB.fetchList).toHaveBeenCalled()
    expect(listaA.filters.search).toBe('')
    expect(listaA.fetchList).not.toHaveBeenCalled()
  })

  it('2) `ctx.searchTerm` che cambia non sposta le liste gia\' aperte', async () => {
    const a = tabs.openTab({ path: '/lista', domain: 'd' })
    const lista = montaLista(a.id)
    useContextStore().setContext({ soggetto_id: 1, searchTerm: 'rossi' })
    await flushPromises()
    expect(lista.filters.search).toBe('')
    expect(lista.fetchList).not.toHaveBeenCalled()
  })

  it('3) una lista che nasce dopo parte dal termine del contesto', () => {
    useContextStore().setContext({ soggetto_id: 1, searchTerm: 'rossi' })
    const a = tabs.openTab({ path: '/lista', domain: 'd' })
    expect(montaLista(a.id).filters.search).toBe('rossi')
  })

  it('4) la query di un\'altra pagina non tocca la lista', async () => {
    const lista = montaLista()
    route.path = '/altra'
    route.query = { search: 'bianchi' }
    await flushPromises()
    expect(lista.filters.search).toBe('')
  })

  // Gli ultimi filtri della pagina (D8), o lo store unico di una pagina chiusa
  // e riaperta: la casella partiva vuota, e `applyFilters` toglieva la ricerca.
  it('5) ⛔ una lista che nasce con una ricerca gia\' nello store la mostra nella casella', () => {
    const store = creaStore()
    store.filters.search = 'rossi'
    montaLista(null, store)
    expect(api.get(store).searchText.value).toBe('rossi')
    api.get(store).applyFilters()
    expect(store.filters.search).toBe('rossi')
  })
})
