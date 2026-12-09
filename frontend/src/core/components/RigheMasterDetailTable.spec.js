// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: le voci «Sposta su» / «Sposta giu'» di `RigheMasterDetailTable`
//        (2026-12-09, §7 riga 2 di brief-db-righe-documento-posizione-
//        descrizione-note): la riga prende il posto della vicina NEL
//        DOCUMENTO (`riga_nr` ∓ 1), le voci ci sono solo a righe modificabili
//        e con `spostaAction`, si spengono sulla prima e sull'ultima riga, e
//        dopo lo spostamento la lista si rilegge.
//
// ⚠️ Si fingono i CONTORNI: il guscio `DrawerTabLista` (il vero chiede la
//    config del catalogo) rende la ricerca e lo slot `#actions` per riga, e `RowActionsMenu`
//    rende le voci visibili come pulsanti. Lo store (`createListaStore`, con
//    le opzioni di `createRigheListaStore`), `useDrawerTabLista` e
//    `useFormInline` sono veri.
//
// Indice test:
//   1) su: posizione riga_nr - 1; giu': riga_nr + 1; poi rilegge ed emette `changed`
//   2) ⭐ prima riga: «su» spento; ultima: «giu'» spento
//   3) ⭐ con la ricerca il totale non e' il documento: «giu'» resta acceso
//   4) righe non modificabili, o senza `spostaAction`: le voci non ci sono
//   5) uno spostamento rifiutato rilegge comunque e non emette `changed`
// ------------------------------------------------------------

import { describe, it, expect, vi, beforeEach } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

vi.mock('vue-router', () => ({
  useRoute: () => ({ query: {} }),
  useRouter: () => ({ push: vi.fn(), replace: vi.fn() }),
}))

const { monta } = await import('../../../test/montaggio')
const { createListaStore } = await import('../stores/createListaStore')
const { default: RigheMasterDetailTable } = await import('./RigheMasterDetailTable.vue')

const DrawerTabListaFinto = defineComponent({
  name: 'DrawerTabListaFinto',
  props: { rows: { type: Array, default: () => [] } },
  setup(props, { slots }) {
    return () => h('div', [
      slots['filtri-sempre']?.(),
      ...props.rows.map((r) => h('div', { class: `riga riga-${r.id}` }, slots.actions?.({ data: r }))),
    ])
  },
})

const RowActionsMenuFinto = defineComponent({
  name: 'RowActionsMenuFinto',
  props: { actions: { type: Array, default: () => [] } },
  setup(props) {
    return () => h('span', props.actions
      .filter((a) => a.visible !== false)
      .map((a) => h('button', { class: `voce-${a.key}`, disabled: !!a.disabled, onClick: a.command }, a.key)))
  },
})

const RIGHE = [{ id: 11, riga_nr: 1 }, { id: 12, riga_nr: 2 }, { id: 13, riga_nr: 3 }]

let n = 0
function creaStore() {
  const fetchPage = vi.fn(async () => ({ data: { data: { results: RIGHE, count: RIGHE.length } } }))
  const store = createListaStore(`righe-master-detail-spec-${++n}`, {
    fetchPage,
    parentField: 'documentoId',
    emittenteParam: 'emittente_fiscale_id',
    startsEmpty: false,
    orderBy: null,
    orderDir: null,
  })()
  return { store, fetchPage }
}

function apri(store, props = {}) {
  return monta(RigheMasterDetailTable, {
    codice: 'vendite.preventivo_righe',
    store,
    parentId: 7,
    emittenteFiscaleId: 3,
    exportFn: vi.fn(),
    deleteAction: vi.fn(),
    titleKey: 'k.titolo',
    newTooltipKey: 'k.nuovo',
    confirmDeleteKey: 'k.conferma',
    deletedMessageKey: 'k.eliminata',
    newLabelKey: 'k.nuova',
    editLabelKey: 'k.modifica',
    ...props,
  }, {
    global: { stubs: { DrawerTabLista: DrawerTabListaFinto, RowActionsMenu: RowActionsMenuFinto } },
  })
}

function voce(w, rigaId, key) {
  return w.find(`.riga-${rigaId} .voce-${key}`)
}

describe('RigheMasterDetailTable — spostare una riga', () => {
  beforeEach(() => { setActivePinia(createPinia()) })

  it('1) su: riga_nr - 1; giu\': riga_nr + 1; poi rilegge ed emette `changed`', async () => {
    const { store, fetchPage } = creaStore()
    const sposta = vi.fn(async () => ({ data: { data: { riga_id: 12, posizione: 1 } } }))
    const w = apri(store, { spostaAction: sposta })
    await flushPromises()
    const letture = fetchPage.mock.calls.length

    await voce(w, 12, 'sposta_su').trigger('click')
    await flushPromises()
    expect(sposta).toHaveBeenLastCalledWith(7, 12, 1)
    expect(fetchPage.mock.calls.length).toBe(letture + 1)
    expect(w.emitted('changed')).toHaveLength(1)

    await voce(w, 12, 'sposta_giu').trigger('click')
    await flushPromises()
    expect(sposta).toHaveBeenLastCalledWith(7, 12, 3)
  })

  it('2) prima riga: «su» spento; ultima: «giu\'» spento', async () => {
    const { store } = creaStore()
    const w = apri(store, { spostaAction: vi.fn() })
    await flushPromises()
    expect(voce(w, 11, 'sposta_su').attributes('disabled')).toBeDefined()
    expect(voce(w, 11, 'sposta_giu').attributes('disabled')).toBeUndefined()
    expect(voce(w, 13, 'sposta_su').attributes('disabled')).toBeUndefined()
    expect(voce(w, 13, 'sposta_giu').attributes('disabled')).toBeDefined()
  })

  it('3) con la ricerca il totale non e\' il documento: «giu\'» resta acceso', async () => {
    const { store } = creaStore()
    const w = apri(store, { spostaAction: vi.fn() })
    await flushPromises()
    await w.find('input').setValue('vite')
    await flushPromises()
    expect(voce(w, 13, 'sposta_giu').attributes('disabled')).toBeUndefined()
  })

  it('4) righe non modificabili, o senza `spostaAction`: le voci non ci sono', async () => {
    const { store } = creaStore()
    const ferma = apri(store, { spostaAction: vi.fn(), isModificabile: false })
    await flushPromises()
    expect(ferma.find('.voce-sposta_su').exists()).toBe(false)
    expect(ferma.find('.voce-sposta_giu').exists()).toBe(false)

    const altro = creaStore()
    const senza = apri(altro.store)
    await flushPromises()
    expect(senza.find('.voce-sposta_su').exists()).toBe(false)
    expect(senza.find('.voce-elimina').exists()).toBe(true)
  })

  it('5) uno spostamento rifiutato rilegge comunque e non emette `changed`', async () => {
    const { store, fetchPage } = creaStore()
    const errore = Object.assign(new Error('fuori'), {
      response: { status: 400, data: { code: 'E_RIGA_POSIZIONE_FUORI_DOCUMENTO', message: 'fuori' } },
    })
    const sposta = vi.fn(async () => { throw errore })
    const w = apri(store, { spostaAction: sposta })
    await flushPromises()
    const letture = fetchPage.mock.calls.length

    await voce(w, 12, 'sposta_giu').trigger('click')
    await flushPromises()
    expect(sposta).toHaveBeenCalledTimes(1)
    expect(fetchPage.mock.calls.length).toBe(letture + 1)
    expect(w.emitted('changed')).toBeUndefined()
    // La voce torna accesa: il gesto e' finito.
    expect(voce(w, 12, 'sposta_giu').attributes('disabled')).toBeUndefined()
  })
})
