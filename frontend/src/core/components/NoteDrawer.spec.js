// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Il drawer delle note di UNA riga (§7 riga 3 di brief-db-righe-
//        documento-posizione-descrizione-note, 2026-12-09): `rigaId` arriva
//        allo store (`rigaFiltro`) e al form (`rigaIniziale`); dopo una
//        scrittura `saved` porta il totale del DOCUMENTO, non quello della
//        lista ristretta alla riga (il badge conta tutte le note). Senza riga
//        il totale resta quello della lista, com'era.
// Note: ⚠️ Si fingono il guscio `AppDrawer` e la shell `ListaConFormInline`
//       (il vero chiede la config al catalogo): lo store e' vero, l'API finta.
//
// Indice test:
//  1) con la riga: filtro allo store, riga al form, `saved` col totale del documento
//  2) senza riga: `saved` col totale della lista, nessuna lettura in piu'
//  3) l'ambito della nota: documento, riga, e la testa di un kit in fattura
//  4) `motivoSolaLettura`: la nota ferma non si apre e non si elimina, e il
//     motivo sta accanto all'ambito; le altre restano com'erano
// ------------------------------------------------------------
import { describe, it, expect, vi, beforeEach } from 'vitest'
import { defineComponent, h, nextTick } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

vi.mock('../api/notes', () => ({
  listNotePerPercorso: vi.fn(async () => ({ data: { data: { results: [], count: 0 } } })),
}))

const { monta } = await import('../../../test/montaggio')
const { default: NoteDrawer } = await import('./NoteDrawer.vue')

const AppDrawerFinto = defineComponent({
  name: 'AppDrawer',
  setup: (_, { slots }) => () => h('div', slots.default?.()),
})
// La shell finta: rende il form (per leggerne le props) e lascia emettere
// `changed` come dopo una scrittura.
const ListaFinta = defineComponent({
  name: 'ListaConFormInline',
  props: { store: Object, parentId: [String, Number], rowActions: Function, rigaModificabile: Function },
  emits: ['changed', 'form-aperto'],
  setup: (props, { slots }) => () => h('div', [
    slots.form?.({ riga: null, onSaved: () => {}, onCancel: () => {}, registra: () => {} }),
    // La cella «Ambito» di tre note, una per ancora.
    ...['DOCUMENTO', 'RIGA', 'KIT'].map((anchor_tipo) => h(
      'span', { class: 'ambito' }, slots['cell-anchor_tipo']?.({ data: { anchor_tipo } }),
    )),
  ]),
})
const NotaFormFinto = defineComponent({
  name: 'NotaForm',
  props: { rigaIniziale: Number, scegliePosizione: Boolean },
  setup: () => () => h('div'),
})

function apiClient() {
  return {
    basePath: '/vendite/ordini/7',
    listNote: vi.fn(async () => ({ data: { data: { results: [], count: 9 } } })),
  }
}

function montaDrawer(props) {
  return monta(NoteDrawer, {
    visible: true, codice: 'vendite.note', emittenteFiscaleId: 3, supportsRiga: true,
    ...props,
  }, {
    global: { stubs: { AppDrawer: AppDrawerFinto, ListaConFormInline: ListaFinta, NotaForm: NotaFormFinto } },
  })
}

// Una scrittura: la shell dice `changed`, poi la lista si rilegge.
async function scrittura(w) {
  const lista = w.findComponent(ListaFinta)
  const store = lista.props('store')
  lista.vm.$emit('changed')
  store.loading = true
  await nextTick()
  store.totalRecords = 2
  store.loading = false
  await flushPromises()
}

describe('NoteDrawer — le note di una riga', () => {
  beforeEach(() => { setActivePinia(createPinia()) })

  it('1) con la riga: filtro allo store, riga al form, `saved` col totale del documento', async () => {
    const api = apiClient()
    const w = montaDrawer({ apiClient: api, rigaId: 21, scegliePosizione: true })
    await flushPromises()
    expect(w.findComponent(ListaFinta).props('store').rigaFiltro).toBe(21)
    expect(w.findComponent(NotaFormFinto).props()).toMatchObject({ rigaIniziale: 21, scegliePosizione: true })

    await scrittura(w)
    expect(api.listNote).toHaveBeenCalledWith({ limit: 1, emittente_fiscale_id: 3 })
    expect(w.emitted('saved')).toEqual([[9]])
  })

  it('2) senza riga: `saved` col totale della lista, nessuna lettura in piu\'', async () => {
    const api = apiClient()
    const w = montaDrawer({ apiClient: api })
    await flushPromises()
    expect(w.findComponent(ListaFinta).props('store').rigaFiltro).toBe(null)
    await scrittura(w)
    expect(api.listNote).not.toHaveBeenCalled()
    expect(w.emitted('saved')).toEqual([[2]])
  })

  it('3) l\'ambito della nota: documento, riga, e la testa di un kit in fattura', async () => {
    const w = montaDrawer({ apiClient: apiClient() })
    await flushPromises()
    expect(w.findAll('.ambito').map((s) => s.text())).toEqual(['note.tag_documento', 'note.tag_riga', 'note.tag_kit'])
  })

  it('4) `motivoSolaLettura`: niente apertura ne\' elimina, e il motivo a video', async () => {
    const w = montaDrawer({
      apiClient: apiClient(),
      motivoSolaLettura: (n) => (n.anchor_tipo === 'DOCUMENTO' ? null : 'La scrive la generazione'),
    })
    await flushPromises()
    const lista = w.findComponent(ListaFinta)
    const elimina = (n) => lista.props('rowActions')(n).find((a) => a.key === 'elimina').visible
    const stato = (anchor_tipo) => [lista.props('rigaModificabile')({ anchor_tipo }), elimina({ anchor_tipo })]
    expect(stato('DOCUMENTO')).toEqual([true, true])
    expect(stato('RIGA')).toEqual([false, false])
    expect(stato('KIT')).toEqual([false, false])
    expect(w.findAll('.ambito').map((s) => s.find('[aria-label="La scrive la generazione"]').exists()))
      .toEqual([false, true, true])
  })
})
