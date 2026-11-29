// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: «Rendi predefinita» e la data di ritiro (giro T12 di
//        brief-db-revisione-anagrafiche, D-T12-4): il gestore globale e una
//        data di ritiro non stanno sulla stessa azienda, nemmeno futura. Il
//        riepilogo del BE lo dice (`emittente_con_data_ritiro`) e il pulsante
//        si spegne col motivo, prima del rifiuto del DB.
// Note: lo STORE e' quello vero (`emittentiFiscaliBA`), cosi' si prova anche
//       la lettura della chiave del riepilogo; finta e' l'API, che risponde
//       come axios. Finti anche il BB `useDrawerTabLista` (scrive il padre
//       nello store e chiama `fetchExtra`, cio' che qui conta) e il guscio
//       `DrawerTabLista`, che rende il solo slot `testata`.
//
// Indice test:
//   1) senza data di ritiro: pulsante acceso, nessun motivo
//   2) con la data: pulsante spento, col motivo
//   3) azienda che e' gia' la predefinita: spento, ma senza il motivo del ritiro
// ------------------------------------------------------------

import { describe, expect, it, vi } from 'vitest'
import { defineComponent, h, ref } from 'vue'
import { flushPromises } from '@vue/test-utils'

const summary = vi.fn()
vi.mock('../api/emittentiFiscali', async (originale) => ({
  ...(await originale()),
  getEmittenteBillingAccountSummary: (...a) => summary(...a),
  listEmittenteBillingAccount: vi.fn(),
  impostaEmittentePredefinito: vi.fn(),
}))
vi.mock('../../core/composables/useDrawerTabLista', () => ({
  useDrawerTabLista: (store, opts) => {
    store[opts.parentField] = opts.parentId()
    opts.fetchExtra()
    return {
      searchText: ref(''), onPage: () => {}, onSort: () => {}, paginatorProps: {},
      tablePage: 0, listaRef: ref(null), dirty: false, onConfigLoaded: () => {},
      pageActions: [], perimetroBloccato: false,
    }
  },
}))

const { monta } = await import('../../../test/montaggio')
const { default: Tab } = await import('./EmittenteFiscaleBillingAccountTab.vue')

const DrawerTabListaFinto = defineComponent({
  name: 'DrawerTabListaFinto',
  setup(_, { slots }) { return () => h('div', slots.testata?.()) },
})

async function apri(datiSummary) {
  summary.mockResolvedValue({ data: { data: datiSummary } })
  const w = monta(Tab, { emittenteId: 5 }, {
    global: { stubs: { DrawerTabLista: DrawerTabListaFinto } },
  })
  await flushPromises()
  return w
}
const pulsante = (w) => w.find('button')
const motivo = 'amministrazione.emittenti_fiscali.ba_predefinita_ritiro'

describe('EmittenteFiscaleBillingAccountTab — «Rendi predefinita» e il ritiro (D-T12-4)', () => {
  it('senza data di ritiro: pulsante acceso, nessun motivo', async () => {
    const w = await apri({ has_default: false, count_specifici: 0, emittente_con_data_ritiro: false })
    expect(summary).toHaveBeenCalledWith(5)
    expect(pulsante(w).attributes('disabled')).toBeUndefined()
    expect(w.text()).not.toContain(motivo)
  })

  it('con la data: pulsante spento, col motivo', async () => {
    const w = await apri({ has_default: false, count_specifici: 3, emittente_con_data_ritiro: true })
    expect(pulsante(w).attributes('disabled')).toBeDefined()
    expect(w.text()).toContain(motivo)
  })

  it('azienda che e\' gia\' la predefinita: spento, ma senza il motivo del ritiro', async () => {
    const w = await apri({ has_default: true, count_specifici: 0, emittente_con_data_ritiro: false })
    expect(pulsante(w).attributes('disabled')).toBeDefined()
    expect(w.text()).not.toContain(motivo)
  })
})
