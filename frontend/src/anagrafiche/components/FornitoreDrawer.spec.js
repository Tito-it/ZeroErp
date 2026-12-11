// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il regime fiscale che il fornitore HA GIA', nella tendina del
//        `FornitoreDrawer` in modifica: la voce viene dal dettaglio col BB
//        `voceDalDettaglio` (forma `VOCE_REGIME_FISCALE`, 2026-12-01), cosi'
//        un regime spento dopo la scelta resta leggibile.
// Note: si monta il drawer vero; sono finti i contorni: lo store, la nascita
//       del ruolo (BB `useNascitaRuolo`, provato nel suo spec; qui serve solo
//       la modifica), il lettore dei codici, il guscio e le tendine.
//
// Indice test:
//  1. il dettaglio col regime: la voce porta codice interno (il valore),
//     codice a video e descrizione, distinti
//  2. fornitore senza regime (un privato): nessuna voce
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, ref } from 'vue'
import { flushPromises } from '@vue/test-utils'

const fetchDetail = vi.fn()
vi.mock('../stores/fornitori', () => ({
  useFornitoriStore: () => ({ fetchDetail: (...a) => fetchDetail(...a), update: vi.fn(), create: vi.fn() }),
}))
vi.mock('../composables/useNascitaRuolo', () => ({
  useNascitaRuolo: () => ({
    soggetto: ref(null), inAttesa: ref(false),
    fotografia: () => ({}), reset: () => {}, avvia: () => {},
    contattoValido: () => true, payload: () => ({}), motivoPermesso: ref(undefined),
  }),
}))
vi.mock('../../core/composables/useCodiceField', () => ({
  useCodiceField: () => ({ loaded: ref(true), load: () => Promise.resolve() }),
}))

const { monta } = await import('../../../test/montaggio')
const { default: FornitoreDrawer } = await import('./FornitoreDrawer.vue')

const AppDrawerFinto = defineComponent({
  name: 'AppDrawerFinto',
  setup: (_, { slots }) => () => h('div', [slots.default?.()]),
})
const LookupSelectFinta = defineComponent({
  name: 'LookupSelectFinta',
  props: {
    modelValue: { type: null, default: null },
    rel: { type: String, default: '' },
    voceCorrente: { type: Object, default: null },
  },
  render: () => null,
})
const Vuoto = defineComponent({ render: () => null })

async function voceRegime(dettaglio) {
  fetchDetail.mockResolvedValue({ id: 5, ...dettaglio })
  const w = monta(FornitoreDrawer, { visible: false, mode: 'edit', fornitoreId: 5 }, {
    global: {
      stubs: {
        AppDrawer: AppDrawerFinto,
        LookupSelect: LookupSelectFinta,
        SoggettoPreviewBadges: Vuoto,
        NascitaSoggettoSezione: Vuoto,
        SceltaSoggettoResolver: Vuoto,
        NascitaRecapitiSezione: Vuoto,
      },
    },
  })
  await w.setProps({ visible: true })
  await flushPromises()
  return w.findAllComponents(LookupSelectFinta)
    .find((s) => s.props('rel') === 'config.regimi_fiscali')
}

describe('FornitoreDrawer — il regime fiscale che il fornitore ha', () => {
  beforeEach(() => fetchDetail.mockReset())

  it('1. la voce dal dettaglio: codice interno, codice a video e descrizione distinti', async () => {
    // Costruito apposta con codice e codice interno diversi: nel seed coincidono.
    const tendina = await voceRegime({
      regime_fiscale_rf: 'RF93',
      regime_fiscale_codice: 'E2E-RF93',
      regime_fiscale_descrizione: 'Regime di prova',
    })
    expect(tendina.props('modelValue')).toBe('RF93')
    expect(tendina.props('voceCorrente')).toEqual({
      codice_interno: 'RF93', codice: 'E2E-RF93', descrizione: 'Regime di prova',
    })
  })

  it('2. fornitore senza regime: nessuna voce', async () => {
    const tendina = await voceRegime({ regime_fiscale_rf: null })
    expect(tendina.props('voceCorrente')).toBeNull()
  })
})
