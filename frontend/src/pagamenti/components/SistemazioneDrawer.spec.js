// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio dell'IMPORTO PROPOSTO da una sistemazione (R-G4a-3): e' la
//        parte disponibile dell'eccedenza, non l'intera, o si deciderebbe due
//        volte sullo stesso denaro. E della posizione netta col suo segno.
// ------------------------------------------------------------

/*
Indice test eseguiti:
1) propone la parte disponibile, non l'intera eccedenza
2) disponibile a zero: il campo nasce vuoto
3) la posizione netta a debito si mostra col segno
4) riporto confermato: avvisa le altre schede sulla fattura di destinazione
5) compensazione confermata: nessun avviso, nessuna fattura e' cambiata
6) riporto annullato da confermato avvisa, da bozza no
7) l'export parte dall'evento che il dialogo emette davvero
*/

import { afterEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, ref } from 'vue'
import { flushPromises, mount } from '@vue/test-utils'

vi.mock('vue-i18n', async (importOriginal) => ({
  ...(await importOriginal()),
  useI18n: () => ({ t: (k) => k, te: () => true }),
}))
const emitDataChanged = vi.fn()
const onExportConfirm = vi.fn()
vi.mock('../../core/composables/useTabEvents', () => ({
  useTabEvents: () => ({ emitDataChanged }),
}))
vi.mock('../../core/composables/useApiHandler', () => ({
  useApiHandler: () => ({ execute: async (fn) => { await fn(); return {} }, loading: ref(false), campiErrati: ref([]) }),
}))
vi.mock('../../core/composables/useReadonlyMode', () => ({
  useInjectReadonly: () => ref(false),
}))
vi.mock('../../core/composables/useDrawerTabLista', () => ({
  useDrawerTabLista: () => ({ paginatorProps: {}, reloadAll: vi.fn(), onExportConfirm }),
}))
vi.mock('../../core/composables/useDrawerFormPreserve', () => ({
  useDrawerFormPreserve: () => ({ fissa: vi.fn(), modificato: ref(false), chiudiConConferma: vi.fn() }),
}))
vi.mock('../stores/sistemazioniFattura', () => ({
  useSistemazioniFatturaStore: () => ({ items: [], totalRecords: 0, loading: false }),
}))
vi.mock('../api/pagamenti', () => ({
  annullaSistemazione: vi.fn(),
  creaSistemazione: vi.fn(),
  exportSistemazioniFattura: vi.fn(),
}))

const vuoto = (name) => defineComponent({ name, setup: () => () => h('div') })
const conSlot = (name) => defineComponent({
  name,
  setup: (_p, { slots }) => () => h('div', slots.default?.()),
})
const InputNumber = defineComponent({
  name: 'InputNumber', props: ['modelValue'], setup: () => () => h('input'),
})
const STUBS = {
  AppDrawer: conSlot('AppDrawer'),
  InputNumber,
  // La lista rende il solo slot delle azioni, su UN atto: e' da li' che si
  // confermano e si scartano.
  DrawerTabLista: defineComponent({
    name: 'DrawerTabLista',
    setup: (_p, { slots }) => () => h('div', atto ? slots.actions?.({ data: atto }) : []),
  }),
  RowActionsMenu: defineComponent({
    name: 'RowActionsMenu', props: ['row', 'actions'], setup: () => () => h('div'),
  }),
  ...Object.fromEntries([
    'Button', 'Message', 'Select', 'Tag', 'Textarea', 'MotivoDialog',
    'DrawerEntityHeader', 'ExportDialog', 'FatturaLookup',
    'ConfermaSistemazioneDialog',
  ].map((nome) => [nome, vuoto(nome)])),
}

// L'atto in lista, per i casi che lo confermano o lo scartano.
let atto = null

const { default: Drawer } = await import('./SistemazioneDrawer.vue')

let w
function apri(riga) {
  w = mount(Drawer, {
    props: {
      visible: true,
      eccedenza: {
        fattura_id: 1, eccedenza: '100.00', eccedenza_disponibile: '40.00',
        eccedenza_cliente: '100.00', totale_a_pagare: '500.00', ...riga,
      },
    },
    global: { stubs: STUBS },
  })
}
const importo = () => w.findComponent(InputNumber).props('modelValue')

afterEach(() => {
  w?.unmount()
  atto = null
  vi.clearAllMocks()
})

describe('SistemazioneDrawer: importo proposto', () => {
  it("propone la parte disponibile, non l'intera eccedenza", () => {
    apri()
    expect(importo()).toBe(40)
  })

  it('disponibile a zero: il campo nasce vuoto', () => {
    apri({ eccedenza_disponibile: '0.00' })
    expect(importo()).toBeNull()
  })

  it('la posizione netta a debito si mostra col segno', () => {
    apri({ eccedenza_cliente: '-30.00' })
    expect(w.text()).toMatch(/-30,00/)
    expect(w.text()).toContain('pagamenti.eccedenze.posizione_netta_aiuto')
  })
})

describe('SistemazioneDrawer: chi viene avvisato', () => {
  const azione = (key) =>
    w.findComponent({ name: 'RowActionsMenu' }).props('actions').find((a) => a.key === key)

  async function conferma(destinazione) {
    atto = { id: 9, stato: 'BOZZA', destinazione, fattura_destinazione_id: 77 }
    apri()
    azione('conferma').command()
    w.findComponent({ name: 'ConfermaSistemazioneDialog' }).vm.$emit('confermata', {})
    await flushPromises()
  }

  async function annulla(stato) {
    atto = { id: 9, stato, destinazione: 'RIPORTO', fattura_destinazione_id: 77 }
    apri()
    azione('annulla').command()
    w.findComponent({ name: 'MotivoDialog' }).vm.$emit('conferma', 'sbagliato')
    await flushPromises()
  }

  it('riporto confermato: avvisa sulla fattura di destinazione', async () => {
    await conferma('RIPORTO')
    expect(emitDataChanged).toHaveBeenCalledExactlyOnceWith('fattura', 77)
  })

  it('compensazione confermata: nessun avviso', async () => {
    await conferma('COMPENSAZIONE')
    expect(emitDataChanged).not.toHaveBeenCalled()
  })

  it('riporto annullato: avvisa da confermato, non da bozza', async () => {
    await annulla('BOZZA')
    expect(emitDataChanged).not.toHaveBeenCalled()
    w.unmount()
    await annulla('CONFERMATA')
    expect(emitDataChanged).toHaveBeenCalledExactlyOnceWith('fattura', 77)
  })

  it("l'export parte dall'evento che il dialogo emette", () => {
    apri()
    w.findComponent({ name: 'ExportDialog' }).vm.$emit('export', 'xlsx')
    expect(onExportConfirm).toHaveBeenCalledWith('xlsx')
  })
})
