// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la catena di un tab dell'editor dei workflow sulla lista
//        configurabile (R-C2 di piano-migrazione-primevue-5, 2026-12-14):
//        `StepCanaliTab` → `CollectionEditorPanel` → `ListaConFormInline`,
//        con la collezione (`useEditableCollection`) collegata alla shell.
//        Lo stesso cablaggio vale per i sei tab: si prova su uno.
//
// ⚠️ Si fingono i CONTORNI: il guscio `DrawerTabLista` (il vero chiede la
//    config del catalogo) rende le righe, le azioni di pagina e la cella
//    `attivo` dallo slot del tab; il client API e' una spia. Store, shell,
//    pannello e collezione sono veri.
//
// Indice test:
//   1) legge la lista dello step col padre nel path e l'emittente dell'edizione
//   2) l'edizione preset: legge col segnale del padre senza emittente, anche la config
//   3) il toggle `attivo` della cella scrive la riga e rilegge, senza aprirla
//   4) «Nuovo» → form del tab → Salva: POST, form chiuso, lista riletta
//   5) in sola lettura: niente «Nuovo», niente azioni, il clic non apre
// ------------------------------------------------------------

import { describe, it, expect, vi, beforeEach } from 'vitest'
import { defineComponent, h, ref } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

vi.mock('vue-router', () => ({
  useRoute: () => ({ query: {} }),
  useRouter: () => ({ push: vi.fn(), replace: vi.fn() }),
}))

const api = vi.hoisted(() => ({
  listFigliStep: vi.fn(),
  listFigliDefinizione: vi.fn(),
  createStepFiglio: vi.fn(),
  updateStepFiglio: vi.fn(),
  deleteStepFiglio: vi.fn(),
  createArco: vi.fn(),
  updateArco: vi.fn(),
  deleteArco: vi.fn(),
}))
vi.mock('../api/definizioniWorkflow', () => api)

const { monta } = await import('../../../test/montaggio')
const { READONLY_KEY } = await import('../../core/composables/useReadonlyMode')
const { useDefinizioneEditorStore } = await import('../stores/definizioneEditor')
const { default: StepCanaliTab } = await import('./StepCanaliTab.vue')
const { PADRE_SENZA_EMITTENTE } = await import('../../core/composables/useListaStoreCore')

const DrawerTabListaFinto = defineComponent({
  name: 'DrawerTabListaFinto',
  props: {
    rows: { type: Array, default: () => [] },
    pageActions: { type: Array, default: () => [] },
    emittenteEsplicito: { type: [String, Number, Symbol], default: null },
    righeCliccabili: { type: [Boolean, Function], default: true },
  },
  emits: ['row-click'],
  setup(props, { emit, slots }) {
    const cliccabile = (r) => (typeof props.righeCliccabili === 'function'
      ? props.righeCliccabili(r) : props.righeCliccabili)
    return () => h('div', [
      ...props.pageActions
        .filter((a) => (typeof a.visible === 'function' ? a.visible() : a.visible !== false))
        .map((a) => h('button', { class: `azione-${a.key}`, onClick: a.command }, a.key)),
      ...props.rows.map((r) => h('div', {
        class: 'riga',
        onClick: () => { if (cliccabile(r)) emit('row-click', r) },
      }, [
        h('span', r.canale_codice),
        slots['cell-attivo']?.({ data: r, value: r.attivo }),
        slots.actions ? h('span', { class: 'azioni' }, slots.actions({ data: r })) : null,
      ])),
    ])
  },
})

const RIGA = { id: 5, canale_id: 3, canale_codice: 'WEB', attivo: true }
const pagina = (righe) => ({ data: { data: { results: righe, count: righe.length } } })

function apri({ emittente = 11, readonly = false } = {}) {
  const editor = useDefinizioneEditorStore()
  editor.definizione = { id: 7, emittente_fiscale_id: emittente }
  return monta(StepCanaliTab, { definizioneId: 7, stepId: 9 }, {
    global: {
      stubs: { DrawerTabLista: DrawerTabListaFinto, LookupSelect: true },
      provide: { [READONLY_KEY]: ref(readonly) },
    },
  })
}

describe('StepCanaliTab — lista configurabile', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    vi.clearAllMocks()
    api.listFigliStep.mockResolvedValue(pagina([RIGA]))
    api.updateStepFiglio.mockResolvedValue({ data: { data: { id: 5 } } })
    api.createStepFiglio.mockResolvedValue({ data: { data: { id: 6 } } })
  })

  it("1) legge la lista dello step col padre nel path e l'emittente dell'edizione", async () => {
    const w = apri()
    await flushPromises()
    expect(api.listFigliStep).toHaveBeenCalledTimes(1)
    const [definizione, step, tipo, params] = api.listFigliStep.mock.calls[0]
    expect([definizione, step, tipo]).toEqual([7, 9, 'canali'])
    expect(params).toMatchObject({ emittente_fiscale_id: 11 })
    expect(w.findComponent(DrawerTabListaFinto).props('emittenteEsplicito')).toBe(11)
  })

  it('2) edizione preset: legge col segnale del padre senza emittente, anche la config', async () => {
    const w = apri({ emittente: null })
    await flushPromises()
    expect(api.listFigliStep).toHaveBeenCalledTimes(1)
    expect(api.listFigliStep.mock.calls[0][3]).not.toHaveProperty('emittente_fiscale_id')
    expect(api.listFigliStep.mock.calls[0][3].padre_senza_emittente).toBe(1)
    expect(w.findComponent(DrawerTabListaFinto).props('emittenteEsplicito')).toBe(PADRE_SENZA_EMITTENTE)
  })

  it('3) il toggle `attivo` scrive la riga e rilegge, senza aprirla', async () => {
    const w = apri()
    await flushPromises()
    // Il gesto del browser: un CLIC (risale alla riga, se la cella non lo
    // ferma) e il `change` del valore, che jsdom col clic sintetico non da'.
    const interruttore = w.find('.riga .p-toggleswitch input')
    await interruttore.trigger('click')
    await interruttore.trigger('change')
    await flushPromises()
    expect(api.updateStepFiglio).toHaveBeenCalledWith(7, 9, 'canali', 5, { attivo: false })
    expect(api.listFigliStep).toHaveBeenCalledTimes(2)
    expect(w.find('.coll-form').exists()).toBe(false)
  })

  it('4) «Nuovo» → Salva: POST, form chiuso, lista riletta', async () => {
    const w = apri()
    await flushPromises()
    await w.find('.azione-new').trigger('click')
    expect(w.find('.coll-form').exists()).toBe(true)
    // Il form si scrive col LookupSelect (finto): il canale si mette a mano.
    w.findComponent({ name: 'LookupSelect' }).vm.$emit('update:modelValue', 3)
    await flushPromises()
    const salva = w.findAll('.coll-form__actions button').at(-1)
    await salva.trigger('click')
    await flushPromises()
    expect(api.createStepFiglio).toHaveBeenCalledWith(7, 9, 'canali', { canale_id: 3, attivo: true })
    expect(w.find('.coll-form').exists()).toBe(false)
    expect(api.listFigliStep).toHaveBeenCalledTimes(2)
  })

  it('5) in sola lettura: niente «Nuovo», niente azioni, il clic non apre', async () => {
    const w = apri({ readonly: true })
    await flushPromises()
    expect(w.find('.azione-new').exists()).toBe(false)
    expect(w.find('.azioni').exists()).toBe(false)
    await w.find('.riga').trigger('click')
    expect(w.find('.coll-form').exists()).toBe(false)
  })
})
