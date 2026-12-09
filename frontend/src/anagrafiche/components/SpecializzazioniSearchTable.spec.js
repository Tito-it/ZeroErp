// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Fissa il PRIMO CARICAMENTO di una lista che parte vuota (vettori,
//        PSP), con gli ultimi filtri della pagina (D8 di
//        brief-fe-content-tab-piu-schede-stessa-pagina, giro 5, gruppo 1,
//        2026-12-08): al montaggio la lista si chiede sempre, e se caricare lo
//        decide il cancello dello store.
// Note: ⚠️ Fino al 2026-12-08 il montaggio caricava solo con un testo di
//       ricerca. Riaperta la pagina con un filtro ricordato e la casella vuota,
//       la lista restava vuota col filtro a video, e nessun errore lo diceva.
//       Le stesse righe stanno in Soggetti, Clienti, Fornitori, Articoli e
//       Indirizzi: qui si prova la pagina delle specializzazioni, che riceve lo
//       store come prop. Lo store e' vero (`createCrudStore`), finta e' l'API.
//
// Indice test:
//   1) store nuovo, senza ricerca ne' filtri: nessuna richiesta, lista vuota
//   2) store con un filtro (gli ultimi filtri) e senza testo: la lista si carica
//   3) store con un testo di ricerca: la lista si carica
// ⚠️ La casella della pagina e' finta (`useListaConfigurabilePage` mockato) e
//    resta vuota: il testo arriva dallo store, come per gli ultimi filtri.
// ------------------------------------------------------------

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

vi.mock('../../core/composables/useListaConfigurabilePage', async () => {
  const { ref } = await import('vue')
  return {
    useListaConfigurabilePage: () => ({
      searchText: ref(''), onPage: vi.fn(), onSort: vi.fn(), applyFilters: vi.fn(),
      paginatorProps: {}, tablePage: 1, listaRef: ref(null), dirty: ref(false),
      exportDialogVisible: ref(false), exportLoading: ref(false), onExportConfirm: vi.fn(),
      onConfigLoaded: vi.fn(), pageActions: [], perimetroBloccato: ref(false),
      mostraLista: ref(true), mostraSearchHint: ref(false),
    }),
  }
})
vi.mock('../../core/composables/useTabFreshness', () => ({ useTabFreshness: () => {} }))

const { monta } = await import('../../../test/montaggio')
const { createCrudStore } = await import('../../core/stores/createCrudStore')
const { default: SpecializzazioniSearchTable } = await import('./SpecializzazioniSearchTable.vue')

const Vuoto = defineComponent({ render: () => null })
const listaVuota = () => vi.fn(async () => ({ data: { data: { results: [], count: 0 } } }))

let list
let montata = null

// Lo stampo di vettori e PSP: parte vuota, `attivo` e' il filtro che apre il
// cancello.
function nuovoStore() {
  list = listaVuota()
  return createCrudStore('spec-specializzazione', {
    api: { list, detail: vi.fn(), create: vi.fn(), update: vi.fn() },
    tabEntity: 'spec',
    filterDefaults: { attivo: null },
    gateKeys: ['attivo'],
  })()
}

async function montaCon(store) {
  montata = monta(SpecializzazioniSearchTable, {
    store,
    codice: 'anagrafiche.vettori',
    exportFn: vi.fn(),
    tabEntity: 'spec',
    prefisso: 'anagrafiche.vettori',
  }, {
    global: {
      stubs: {
        ListaConfigurabile: Vuoto, PageActionsBar: Vuoto, ExportDialog: Vuoto,
        FiltriLista: Vuoto, ListaConfigStatusTag: Vuoto, SearchHint: Vuoto,
      },
    },
  })
  await flushPromises()
}

describe('SpecializzazioniSearchTable — il primo caricamento', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    montata = null
  })
  afterEach(() => { montata?.unmount() })

  it('1) store nuovo: nessuna richiesta, la lista resta vuota', async () => {
    const store = nuovoStore()
    await montaCon(store)
    expect(list).not.toHaveBeenCalled()
    expect(store.hasSearched).toBe(false)
  })

  it('2) un filtro ricordato senza testo: la lista si carica', async () => {
    const store = nuovoStore()
    store.filters.attivo = true
    await montaCon(store)
    expect(list).toHaveBeenCalledTimes(1)
    expect(list.mock.calls[0][0].attivo).toBe(true)
    expect(store.hasSearched).toBe(true)
  })

  it('3) un testo di ricerca nello store: la lista si carica', async () => {
    const store = nuovoStore()
    store.filters.search = 'acme'
    await montaCon(store)
    expect(list).toHaveBeenCalledTimes(1)
    expect(list.mock.calls[0][0].search).toBe('acme')
  })
})
