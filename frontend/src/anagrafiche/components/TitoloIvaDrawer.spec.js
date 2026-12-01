// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il tipo che il titolo IVA HA GIA', nella tendina del `TitoloIvaDrawer`
//        in modifica: la voce viene dal dettaglio col BB `voceDalDettaglio`
//        (2026-12-01), cosi' un tipo che la natura del soggetto non ammette
//        piu' resta leggibile («non attiva») invece di un campo vuoto.
// Note: si monta il drawer vero; sono finti i contorni: la lettura del
//       dettaglio e dei lookup, le due sottoliste (BB `useDrawerTabLista`,
//       provato nel suo spec), il guscio e i componenti figli.
//
// Indice test:
//  1. in modifica: la voce porta l'id e la descrizione del tipo dal dettaglio
//  2. in creazione: nessuna voce
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, ref } from 'vue'
import { flushPromises } from '@vue/test-utils'

const getTitolo = vi.fn()
vi.mock('../api/anagrafiche', async (originale) => ({
  ...(await originale()),
  getSoggettoTitoloIva: (...a) => getTitolo(...a),
  lookupTipiTitoloIvaAmmessi: () => Promise.resolve({ data: { data: [] } }),
}))
vi.mock('../../core/apiCore', async (originale) => ({
  ...(await originale()),
  lookupCodici: () => Promise.resolve({ data: { data: { results: [] } } }),
  listEmittentiFiscali: () => Promise.resolve({ data: { data: [] } }),
}))
vi.mock('vue-router', () => ({
  useRoute: () => ({ path: '/anagrafiche/soggetti', query: {}, fullPath: '/anagrafiche/soggetti' }),
}))
vi.mock('../../core/composables/useDrawerTabLista', () => ({
  useDrawerTabLista: () => ({
    onConfigLoaded: () => {}, pageActions: ref([]),
    perimetroBloccato: ref(false), reloadAll: () => {},
  }),
}))

const { monta } = await import('../../../test/montaggio')
const { default: TitoloIvaDrawer } = await import('./TitoloIvaDrawer.vue')

const AppDrawerFinto = defineComponent({
  name: 'AppDrawerFinto',
  setup: (_, { slots }) => () => h('div', [slots.default?.()]),
})
const LookupSelectFinta = defineComponent({
  name: 'LookupSelectFinta',
  props: {
    modelValue: { type: null, default: null },
    lookupKey: { type: String, default: '' },
    voceCorrente: { type: Object, default: null },
  },
  render: () => null,
})
const Vuoto = defineComponent({ render: () => null })

async function tendinaTipo(props) {
  const w = monta(TitoloIvaDrawer, { visible: false, soggettoId: 'u-1', ...props }, {
    global: {
      stubs: {
        AppDrawer: AppDrawerFinto,
        LookupSelect: LookupSelectFinta,
        AppDialog: Vuoto,
        IvaSelect: Vuoto,
        DrawerTabLista: Vuoto,
        RowActionsMenu: Vuoto,
        EmittenteFiscaleField: Vuoto,
        ArticoloLookup: Vuoto,
      },
    },
  })
  await w.setProps({ visible: true })
  await flushPromises()
  return w.findAllComponents(LookupSelectFinta)
    .find((s) => s.props('lookupKey').endsWith('.titoli_iva.tipi'))
}

describe('TitoloIvaDrawer — il tipo che il titolo ha', () => {
  beforeEach(() => getTitolo.mockReset())

  it('1. in modifica: la voce dal dettaglio', async () => {
    getTitolo.mockResolvedValue({
      data: {
        data: {
          id: 12, tipo_titolo_iva_id: 4, tipo_descrizione: 'Esportatore abituale',
          ambito: 'TUTTO', emittente_fiscale_id: 1,
        },
      },
    })
    const tendina = await tendinaTipo({ titoloId: 12 })
    expect(getTitolo).toHaveBeenCalledWith('u-1', 12)
    expect(tendina.props('modelValue')).toBe(4)
    expect(tendina.props('voceCorrente')).toEqual({ id: 4, descrizione: 'Esportatore abituale' })
  })

  it('2. in creazione: nessuna voce', async () => {
    const tendina = await tendinaTipo({ titoloId: null })
    expect(getTitolo).not.toHaveBeenCalled()
    expect(tendina.props('voceCorrente')).toBeNull()
  })
})
