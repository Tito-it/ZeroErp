// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la lista degli step dell'editor dei workflow (lista 120, R-C2 di
//        piano-migrazione-primevue-5, 2026-12-14) GUIDA i tab dei figli: lo
//        step scelto e' quello che i tab ricevono. La scelta e' della vista
//        (`v-model:selezionata` sulla shell `ListaConFormInline`).
//
// ⚠️ Si fingono i CONTORNI: il guscio `DrawerTabLista` rende righe e azioni di
//    riga, i sei tab sono stub (se ne guardano le props), il client API e'
//    una spia, la conferma accetta da sola. La vista, la shell e lo store
//    della lista sono veri. La vista vive sotto KeepAlive (carica in
//    `onActivated`): la si monta li' dentro.
//
// Indice test:
//   1) all'arrivo della lista lo step scelto e' il primo, e i tab lo ricevono
//   2) il clic sceglie un altro step, anche in sola lettura
//   3) eliminato lo step scelto, la scelta torna al primo della lista riletta
//   4) la lista legge l'edizione CARICATA; il preset manda il segnale del padre senza emittente
//   5) al rientro (KeepAlive) sulla stessa edizione le liste si rileggono e uno step e' scelto
// ------------------------------------------------------------

import { describe, it, expect, vi, beforeEach } from 'vitest'
import { KeepAlive, defineComponent, h, ref } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

vi.mock('vue-router', () => ({
  useRoute: () => ({ params: { id: '7' }, query: {} }),
  useRouter: () => ({ push: vi.fn(), replace: vi.fn() }),
}))

const api = vi.hoisted(() => ({
  getDefinizioneDettaglio: vi.fn(),
  listFigliDefinizione: vi.fn(),
  listFigliStep: vi.fn(),
  deleteStep: vi.fn(),
  updateStep: vi.fn(),
  createStep: vi.fn(),
  forkDefinizione: vi.fn(),
}))
vi.mock('../api/definizioniWorkflow', () => api)
vi.mock('../../core/composables/useConfirmAction', () => ({
  useConfirmAction: () => ({ confirmAction: ({ onAccept }) => onAccept() }),
}))
const readonlyArea = ref(false)
vi.mock('../../core/composables/useReadonlyMode', async (originale) => ({
  ...(await originale()),
  useReadonlyMode: () => ({ isReadonly: readonlyArea }),
}))

const { monta } = await import('../../../test/montaggio')
const { default: DefinizioneEditorView } = await import('./DefinizioneEditorView.vue')
const { PADRE_SENZA_EMITTENTE } = await import('../../core/composables/useListaStoreCore')

const DrawerTabListaFinto = defineComponent({
  name: 'DrawerTabListaFinto',
  props: {
    rows: { type: Array, default: () => [] },
    emittenteEsplicito: { type: [String, Number, Symbol], default: null },
  },
  emits: ['row-click'],
  setup(props, { emit, slots }) {
    return () => h('div', props.rows.map((r) => h('div', {
      class: `riga riga-${r.codice}`,
      onClick: () => emit('row-click', r),
    }, [
      h('span', r.codice),
      slots.actions ? h('span', { class: 'azioni' }, slots.actions({ data: r })) : null,
    ])))
  },
})
// Le azioni di riga come pulsanti, per chiave.
const RowActionsMenuFinto = defineComponent({
  name: 'RowActionsMenu',
  props: { actions: { type: Array, default: () => [] } },
  setup(props) {
    return () => h('span', props.actions.map((a) => h('button', { class: `az-${a.key}`, onClick: a.command }, a.key)))
  },
})

const STEP_A = { id: 1, codice: 'A', sequenza: 10 }
const STEP_B = { id: 2, codice: 'B', sequenza: 20 }

function dettaglio(stato, emittente = 11) {
  return {
    data: {
      data: {
        definizione: { id: 7, stato, emittente_fiscale_id: emittente, tipo_prestazione_descrizione: 'T' },
        steps: [STEP_A, STEP_B],
        archi: { prerequisiti: [], formule_tempo: [], regole_generazione: [] },
      },
    },
  }
}
const pagina = (righe) => ({ data: { data: { results: righe, count: righe.length } } })

// `visibile` a false mette la vista in KeepAlive (deattivata), a true la riattiva.
const visibile = ref(true)
const Altrove = defineComponent({ name: 'AltraVista', setup: () => () => h('div', 'altrove') })
const Ospite = defineComponent({
  setup: () => () => h(KeepAlive, null, [visibile.value ? h(DefinizioneEditorView) : h(Altrove)]),
})

function apri() {
  return monta(Ospite, {}, {
    global: {
      stubs: {
        DrawerTabLista: DrawerTabListaFinto,
        RowActionsMenu: RowActionsMenuFinto,
        StepCanaliTab: true,
        StepHandlerEventiTab: true,
        StepCompetenzeTab: true,
        StepPrerequisitiTab: true,
        ArchiFormuleTab: true,
        ArchiRegoleTab: true,
        DefinizioneStepForm: true,
      },
    },
  })
}
const stepDeiTab = (w) => w.findComponent({ name: 'StepCanaliTab' }).props('stepId')

describe('DefinizioneEditorView — la lista degli step guida i tab', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    vi.clearAllMocks()
    readonlyArea.value = false
    visibile.value = true
    api.getDefinizioneDettaglio.mockResolvedValue(dettaglio('BOZZA'))
    api.listFigliDefinizione.mockResolvedValue(pagina([STEP_A, STEP_B]))
    api.deleteStep.mockResolvedValue({ data: { data: { deleted: true } } })
  })

  it("1) all'arrivo della lista lo step scelto e' il primo, e i tab lo ricevono", async () => {
    const w = apri()
    await flushPromises()
    expect(stepDeiTab(w)).toBe(1)
    expect(w.text()).toContain('A')
  })

  it('2) il clic sceglie un altro step, anche in sola lettura', async () => {
    api.getDefinizioneDettaglio.mockResolvedValue(dettaglio('PUBBLICATA'))
    const w = apri()
    await flushPromises()
    // In sola lettura nessuna azione di riga.
    expect(w.find('.azioni').exists()).toBe(false)
    await w.find('.riga-B').trigger('click')
    await flushPromises()
    expect(stepDeiTab(w)).toBe(2)
  })

  it('3) eliminato lo step scelto, la scelta torna al primo della lista riletta', async () => {
    const w = apri()
    await flushPromises()
    await w.find('.riga-B').trigger('click')
    await flushPromises()
    expect(stepDeiTab(w)).toBe(2)

    api.listFigliDefinizione.mockResolvedValue(pagina([STEP_A]))
    await w.find('.riga-B .az-delete').trigger('click')
    await flushPromises()
    expect(api.deleteStep).toHaveBeenCalledWith(7, 2)
    expect(stepDeiTab(w)).toBe(1)
  })

  it("4) la lista legge l'edizione caricata; il preset senza emittente", async () => {
    api.getDefinizioneDettaglio.mockResolvedValue(dettaglio('BOZZA', null))
    const w = apri()
    await flushPromises()
    const [definizione, tipo, params] = api.listFigliDefinizione.mock.calls[0]
    expect([definizione, tipo]).toEqual([7, 'steps'])
    expect(params).not.toHaveProperty('emittente_fiscale_id')
    expect(params.padre_senza_emittente).toBe(1)
    expect(w.findComponent(DrawerTabListaFinto).props('emittenteEsplicito')).toBe(PADRE_SENZA_EMITTENTE)
  })

  // ⛔ Il rientro ricarica il dettaglio della STESSA edizione: il padre delle
  //    liste non cambia, e senza un comando esplicito nessuna lista si rilegge
  //    — la selezione, azzerata dal caricamento, restava vuota e i tab sparivano.
  it("5) al rientro sulla stessa edizione le liste si rileggono e uno step e' scelto", async () => {
    const w = apri()
    await flushPromises()
    await w.find('.riga-B').trigger('click')
    await flushPromises()
    expect(stepDeiTab(w)).toBe(2)
    const letture = api.listFigliDefinizione.mock.calls.length

    visibile.value = false
    await flushPromises()
    const STEP_C = { id: 3, codice: 'C', sequenza: 5 }
    api.listFigliDefinizione.mockResolvedValue(pagina([STEP_C, STEP_A, STEP_B]))
    visibile.value = true
    await flushPromises()

    expect(api.listFigliDefinizione.mock.calls.length).toBeGreaterThan(letture)
    expect(w.find('.riga-C').exists()).toBe(true)
    expect(stepDeiTab(w)).toBe(3)
  })
})
