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
*/

import { afterEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, ref } from 'vue'
import { mount } from '@vue/test-utils'

vi.mock('vue-i18n', async (importOriginal) => ({
  ...(await importOriginal()),
  useI18n: () => ({ t: (k) => k, te: () => true }),
}))
vi.mock('../../core/composables/useApiHandler', () => ({
  useApiHandler: () => ({ execute: vi.fn(), loading: ref(false), campiErrati: ref([]) }),
}))
vi.mock('../../core/composables/useReadonlyMode', () => ({
  useInjectReadonly: () => ref(false),
}))
vi.mock('../../core/composables/useDrawerTabLista', () => ({
  useDrawerTabLista: () => ({ paginatorProps: {}, reloadAll: vi.fn() }),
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
  ...Object.fromEntries([
    'Button', 'Message', 'Select', 'Tag', 'Textarea', 'MotivoDialog',
    'DrawerEntityHeader', 'DrawerTabLista', 'ExportDialog', 'FatturaLookup',
    'RowActionsMenu', 'ConfermaSistemazioneDialog',
  ].map((nome) => [nome, vuoto(nome)])),
}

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

afterEach(() => w?.unmount())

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
