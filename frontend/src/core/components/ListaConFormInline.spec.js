// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il contratto di `ListaConFormInline` (2026-10-31, regola del 2): la
//        lista legge il SUO padre, «Nuovo» e il clic aprono il form nello
//        slot, il salvataggio lo chiude e rilegge, e col padre composto senza
//        emittente la lista aspetta invece di chiedere.
//
// ⚠️ Si fingono i CONTORNI: il guscio `DrawerTabLista` (il vero chiede la
//    config del catalogo) rende le righe cliccabili e le azioni di pagina come
//    pulsanti; la `fetchPage` dello store e' una spia. Lo store
//    (`createListaStore`), `useDrawerTabLista` e `useFormInline` sono veri.
//
// Indice test:
//   1) legge col padre nel path; senza padre non legge
//   2) «Nuovo» apre il form in creazione (riga null), il clic apre la riga
//   3) ⭐ non modificabile: «Nuovo» non c'e' e il clic non apre niente
//   4) il salvataggio chiude il form, rilegge ed emette `changed`
//   5) ⭐ padre composto senza emittente: nessuna lettura; con l'emittente, si'
//   6) clic su un'altra riga a form aperto: il form rinasce
//   7) `rigaModificabile`: la voce ferma non si apre e non sembra cliccabile
//   8) ⭐ `selezionabile`: il clic sceglie la voce (anche in sola lettura), la
//      modifica passa da `apriRiga` dell'expose
//   9) ⭐ padre a piu' parti nel path: le parti in ordine; una parte nuova
//      rilegge e chiude il form; una parte vuota non legge
//  10) ⭐ padre senza emittente (`PADRE_SENZA_EMITTENTE`): legge col segnale al
//      posto del parametro, e passa il simbolo alla configurazione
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
const { PADRE_SENZA_EMITTENTE } = await import('../composables/useListaStoreCore')
const { default: ListaConFormInline } = await import('./ListaConFormInline.vue')

const DrawerTabListaFinto = defineComponent({
  name: 'DrawerTabListaFinto',
  props: {
    rows: { type: Array, default: () => [] },
    pageActions: { type: Array, default: () => [] },
    righeCliccabili: { type: [Boolean, Function], default: true },
    rigaAttiva: { type: [String, Number], default: null },
    emittenteEsplicito: { type: [String, Number, Symbol], default: null },
  },
  emits: ['row-click'],
  setup(props, { emit }) {
    return () => h('div', [
      ...props.pageActions
        .filter((a) => (typeof a.visible === 'function' ? a.visible() : a.visible !== false))
        .map((a) => h('button', { class: `azione-${a.key}`, onClick: a.command }, a.key)),
      ...props.rows.map((r) => h('div', { class: 'riga', onClick: () => emit('row-click', r) }, r.nome)),
    ])
  },
})

const FormFinto = defineComponent({
  name: 'FormFinto',
  props: { riga: { type: Object, default: null } },
  emits: ['saved'],
  setup(props, { emit }) {
    return () => h('div', { class: 'form-finto' }, [
      h('span', { class: 'form-riga' }, props.riga ? props.riga.nome : 'nuova'),
      h('button', { class: 'salva', onClick: () => emit('saved') }, 'salva'),
    ])
  },
})

// Come `NotaForm` e `ArticoloUomForm`: legge `riga` SOLO alla nascita.
const FormFotografia = defineComponent({
  name: 'FormFotografia',
  props: { riga: { type: Object, default: null } },
  setup(props) {
    const nome = props.riga ? props.riga.nome : 'nuova'
    return () => h('span', { class: 'form-riga' }, nome)
  },
})

let n = 0
function creaStore(opzioni = {}) {
  const fetchPage = vi.fn(async () => ({ data: { data: { results: [{ id: 1, nome: 'Prima' }], count: 1 } } }))
  const store = createListaStore(`lista-form-spec-${++n}`, {
    fetchPage, parentField: 'padreId', startsEmpty: false, ...opzioni,
  })()
  return { store, fetchPage }
}

function apri(store, props = {}, form = FormFinto) {
  return monta(ListaConFormInline, {
    codice: 'test.lista', store, parentId: 7,
    newTooltipKey: 'k.nuovo', newLabelKey: 'k.nuova', editLabelKey: 'k.modifica',
    ...props,
  }, {
    global: { stubs: { DrawerTabLista: DrawerTabListaFinto } },
    slots: {
      form: ({ riga, onSaved }) => h(form, { riga, onSaved }),
    },
  })
}

describe('ListaConFormInline', () => {
  beforeEach(() => { setActivePinia(createPinia()) })

  it('1) legge col padre nel path; senza padre non legge', async () => {
    const { store, fetchPage } = creaStore()
    const w = apri(store)
    await flushPromises()
    expect(fetchPage).toHaveBeenCalledTimes(1)
    expect(fetchPage.mock.calls[0][0]).toBe(7)
    expect(w.findAll('.riga')).toHaveLength(1)

    const altro = creaStore()
    apri(altro.store, { parentId: null })
    await flushPromises()
    expect(altro.fetchPage).not.toHaveBeenCalled()
  })

  it('2) «Nuovo» apre il form in creazione (riga null), il clic apre la riga', async () => {
    const { store } = creaStore()
    const w = apri(store)
    await flushPromises()
    expect(w.find('.form-finto').exists()).toBe(false)
    await w.find('.azione-new').trigger('click')
    expect(w.find('.form-riga').text()).toBe('nuova')
    expect(w.text()).toContain('k.nuova')
    // A form aperto «Nuovo» sparisce (regola di `useFormInline`).
    expect(w.find('.azione-new').exists()).toBe(false)
  })

  it('3) non modificabile: «Nuovo» non c\'e\' e il clic non apre niente', async () => {
    const { store } = creaStore()
    const w = apri(store, { isModificabile: false })
    await flushPromises()
    expect(w.find('.azione-new').exists()).toBe(false)
    await w.find('.riga').trigger('click')
    expect(w.find('.form-finto').exists()).toBe(false)
  })

  it('4) il salvataggio chiude il form, rilegge ed emette `changed`', async () => {
    const { store, fetchPage } = creaStore()
    const w = apri(store)
    await flushPromises()
    await w.find('.riga').trigger('click')
    expect(w.find('.form-riga').text()).toBe('Prima')
    expect(w.text()).toContain('k.modifica')
    await w.find('.salva').trigger('click')
    await flushPromises()
    expect(w.find('.form-finto').exists()).toBe(false)
    expect(w.emitted('changed')).toHaveLength(1)
    expect(fetchPage).toHaveBeenCalledTimes(2)
  })

  it('5) padre composto senza emittente: nessuna lettura; con l\'emittente, si\'', async () => {
    const { store, fetchPage } = creaStore({ emittenteParam: 'emittente_fiscale_id' })
    const w = apri(store, { conEmittente: true, emittenteFiscaleId: null })
    await flushPromises()
    expect(fetchPage).not.toHaveBeenCalled()
    await w.setProps({ emittenteFiscaleId: 3 })
    await flushPromises()
    expect(fetchPage).toHaveBeenCalledTimes(1)
    expect(fetchPage.mock.calls[0][1]).toMatchObject({ emittente_fiscale_id: 3 })
  })

  it('6) clic su un\'altra riga a form aperto: il form rinasce sulla riga nuova', async () => {
    const fetchPage = vi.fn(async () => ({
      data: { data: { results: [{ id: 1, nome: 'Prima' }, { id: 2, nome: 'Seconda' }], count: 2 } },
    }))
    const { store } = creaStore({ fetchPage })
    const w = apri(store, {}, FormFotografia)
    await flushPromises()
    const righe = w.findAll('.riga')
    await righe[0].trigger('click')
    expect(w.find('.form-riga').text()).toBe('Prima')
    // Form non modificato: nessuna conferma, il cambio e' immediato.
    await righe[1].trigger('click')
    await flushPromises()
    expect(w.find('.form-riga').text()).toBe('Seconda')
  })

  it('7) `rigaModificabile`: la voce ferma non si apre e non sembra cliccabile', async () => {
    const fetchPage = vi.fn(async () => ({
      data: { data: { results: [{ id: 1, nome: 'Ferma' }, { id: 2, nome: 'Libera' }], count: 2 } },
    }))
    const { store } = creaStore({ fetchPage })
    const w = apri(store, { rigaModificabile: (r) => r.id !== 1 })
    await flushPromises()
    const cliccabili = () => w.findComponent(DrawerTabListaFinto).props('righeCliccabili')
    expect([cliccabili()({ id: 1 }), cliccabili()({ id: 2 })]).toEqual([false, true])
    const righe = w.findAll('.riga')
    await righe[0].trigger('click')
    expect(w.find('.form-finto').exists()).toBe(false)
    await righe[1].trigger('click')
    expect(w.find('.form-riga').text()).toBe('Libera')
    // In sola lettura nessuna, qualunque cosa dica la voce.
    await w.setProps({ isModificabile: false })
    expect(cliccabili()).toBe(false)
  })

  it('8) `selezionabile`: il clic sceglie la voce, anche in sola lettura', async () => {
    const { store } = creaStore()
    const w = apri(store, { selezionabile: true, isModificabile: false })
    await flushPromises()
    const finto = () => w.findComponent(DrawerTabListaFinto)
    expect(finto().props('righeCliccabili')).toBe(true)

    await w.find('.riga').trigger('click')
    expect(w.emitted('update:selezionata')).toEqual([[{ id: 1, nome: 'Prima' }]])
    expect(w.find('.form-finto').exists()).toBe(false)

    await w.setProps({ selezionata: { id: 1, nome: 'Prima' } })
    expect(finto().props('rigaAttiva')).toBe(1)

    // La modifica passa dall'expose (le azioni di riga del chiamante).
    await w.setProps({ isModificabile: true })
    w.vm.apriRiga({ id: 1, nome: 'Prima' })
    await flushPromises()
    expect(w.find('.form-riga').text()).toBe('Prima')
    expect(w.vm.formMode).toBe('edit')
  })

  it("9) padre a piu' parti: in ordine, una parte nuova rilegge e chiude il form", async () => {
    const { store, fetchPage } = creaStore({ parentField: ['definizioneId', 'stepId'] })
    const w = apri(store, { parentId: { definizioneId: 7, stepId: 9 } })
    await flushPromises()
    expect(fetchPage).toHaveBeenCalledTimes(1)
    expect(fetchPage.mock.calls[0].slice(0, 2)).toEqual([7, 9])

    await w.find('.riga').trigger('click')
    expect(w.find('.form-finto').exists()).toBe(true)
    // Un oggetto nuovo con le stesse parti non e' un padre nuovo.
    await w.setProps({ parentId: { definizioneId: 7, stepId: 9 } })
    await flushPromises()
    expect(w.find('.form-finto').exists()).toBe(true)
    expect(fetchPage).toHaveBeenCalledTimes(1)

    await w.setProps({ parentId: { definizioneId: 7, stepId: 10 } })
    await flushPromises()
    expect(fetchPage.mock.calls.at(-1).slice(0, 2)).toEqual([7, 10])
    expect(w.find('.form-finto').exists()).toBe(false)

    const altro = creaStore({ parentField: ['definizioneId', 'stepId'] })
    apri(altro.store, { parentId: { definizioneId: 7, stepId: null } })
    await flushPromises()
    expect(altro.fetchPage).not.toHaveBeenCalled()
  })

  it('10) padre senza emittente: legge col segnale, e la config riceve il simbolo', async () => {
    const { store, fetchPage } = creaStore({ emittenteParam: 'emittente_fiscale_id' })
    const w = apri(store, { conEmittente: true, emittenteFiscaleId: PADRE_SENZA_EMITTENTE })
    await flushPromises()
    expect(fetchPage).toHaveBeenCalledTimes(1)
    expect(fetchPage.mock.calls[0][1]).not.toHaveProperty('emittente_fiscale_id')
    expect(fetchPage.mock.calls[0][1].padre_senza_emittente).toBe(1)
    expect(w.findComponent(DrawerTabListaFinto).props('emittenteEsplicito')).toBe(PADRE_SENZA_EMITTENTE)

    await w.setProps({ emittenteFiscaleId: 3 })
    await flushPromises()
    expect(w.findComponent(DrawerTabListaFinto).props('emittenteEsplicito')).toBe(3)
  })
})
