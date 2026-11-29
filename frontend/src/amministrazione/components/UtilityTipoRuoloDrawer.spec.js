// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il drawer della riga di matrice utility × tipo ruolo
//        (`config.utilities_tipi_ruolo`), dopo il ritiro di `override_attivo`
//        (2026-11-29, §12.8 e §13.1 di brief-db-utility-gestite-dall-emittente):
//        il tab «Utilizzo» legge le aziende della riga solo quando l'operatore
//        ci entra, e rende lo stato dell'AZIENDA, non piu' quello della sua
//        riga (sempre vero, D-U-11).
// Note: si monta il drawer vero, col suo store della lista e
//       `useDrawerTabLista` veri. Sono finti i CONTORNI: il client HTTP
//       (`../api/utilitiesTipiRuolo`), lo store CRUD della matrice (tiene il
//       dettaglio), il guscio `AppDrawer`, il guscio `DrawerTabLista` (il vero
//       chiede la config del catalogo) e `LookupSelect` (chiede i lookup).
//
// Indice test:
//   1) ⭐ aperto in modifica, tab «Dati»: nessuna lettura dell'utilizzo
//   2) entrando nel tab «Utilizzo»: legge le aziende DELLA riga, e le righe arrivano alla lista
//   3) la lista ha la cella dello stato dell'azienda e non quella di `override_attivo`
//   4) il salvataggio in modifica manda il solo `attivo`
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'

const store = {
  fetchDetail: vi.fn(),
  update: vi.fn(),
  create: vi.fn(),
}

vi.mock('vue-router', () => ({
  useRoute: () => ({ query: {} }),
  useRouter: () => ({ push: vi.fn(), replace: vi.fn() }),
}))
vi.mock('../stores/utilitiesTipiRuolo', () => ({
  useUtilitiesTipiRuoloStore: () => store,
}))
vi.mock('../api/utilitiesTipiRuolo', () => ({
  listUtilityTipoRuoloUsage: vi.fn(),
}))

const { listUtilityTipoRuoloUsage } = await import('../api/utilitiesTipiRuolo')
const { monta } = await import('../../../test/montaggio')
const { default: UtilityTipoRuoloDrawer } = await import('./UtilityTipoRuoloDrawer.vue')

const AppDrawerFinto = defineComponent({
  name: 'AppDrawerFinto',
  emits: ['save', 'update:visible'],
  setup(_, { slots }) {
    return () => h('div', slots.default?.())
  },
})

// Il guscio della lista: una riga per elemento, e per ogni riga gli slot
// `cell-*` che il drawer gli passa. Cosi' il test vede QUALI celle il drawer
// dichiara, senza la config del catalogo.
const DrawerTabListaFinto = defineComponent({
  name: 'DrawerTabListaFinto',
  props: { rows: { type: Array, default: () => [] } },
  setup(props, { slots }) {
    return () => h('div', { class: 'lista-finta' }, props.rows.map((r) =>
      h('div', { class: 'riga', 'data-id': r.emittente_id },
        Object.keys(slots)
          .filter((nome) => nome.startsWith('cell-'))
          .map((nome) => h('span', { class: nome }, slots[nome]({ data: r }))))))
  },
})

const RIGA = { id: 4, utility_id: 1, tipo_ruolo_id: 2, attivo: true }
const AZIENDA = {
  emittente_id: 1, emittente_codice: 'EF-001', emittente_descrizione: 'Sede principale',
  emittente_attivo: true, override_id: 99,
}

// Il watch del drawer parte all'APERTURA: si monta chiuso e si apre.
async function apri() {
  const w = monta(UtilityTipoRuoloDrawer, { visible: false, mode: 'edit', recordId: RIGA.id }, {
    global: {
      stubs: {
        AppDrawer: AppDrawerFinto,
        DrawerTabLista: DrawerTabListaFinto,
        LookupSelect: true,
      },
    },
  })
  await w.setProps({ visible: true })
  await flushPromises()
  return w
}

// Il tab «Utilizzo» e' il secondo, e c'e' solo in modifica.
async function entraInUtilizzo(w) {
  const tabs = w.findAll('[role="tab"]')
  expect(tabs).toHaveLength(2)
  await tabs[1].trigger('click')
  await flushPromises()
}

describe('UtilityTipoRuoloDrawer — tab «Utilizzo» dopo il ritiro di override_attivo', () => {
  beforeEach(() => {
    store.fetchDetail.mockReset().mockResolvedValue({ ...RIGA })
    store.update.mockReset().mockResolvedValue({ ...RIGA })
    store.create.mockReset()
    listUtilityTipoRuoloUsage.mockReset()
    listUtilityTipoRuoloUsage.mockResolvedValue({ data: { data: { results: [AZIENDA], count: 1 } } })
  })

  it('1) aperto in modifica, tab «Dati»: nessuna lettura dell\'utilizzo', async () => {
    await apri()
    expect(store.fetchDetail).toHaveBeenCalledWith(RIGA.id)
    expect(listUtilityTipoRuoloUsage).not.toHaveBeenCalled()
  })

  it('2) entrando nel tab «Utilizzo»: legge le aziende DELLA riga', async () => {
    const w = await apri()
    await entraInUtilizzo(w)
    expect(listUtilityTipoRuoloUsage).toHaveBeenCalled()
    expect(listUtilityTipoRuoloUsage.mock.calls[0][0]).toBe(RIGA.id)
    expect(w.findAll('.riga').map((r) => r.attributes('data-id'))).toEqual(['1'])
  })

  it('3) la cella e\' lo stato dell\'azienda, non quella di override_attivo', async () => {
    const w = await apri()
    await entraInUtilizzo(w)
    const riga = w.find('.riga[data-id="1"]')
    expect(riga.find('.cell-emittente_attivo').exists()).toBe(true)
    expect(riga.find('.cell-override_attivo').exists()).toBe(false)
  })

  it('4) il salvataggio in modifica manda il solo `attivo`', async () => {
    const w = await apri()
    await w.findComponent(AppDrawerFinto).vm.$emit('save')
    await flushPromises()
    expect(store.update).toHaveBeenCalledWith(RIGA.id, { attivo: true })
    expect(w.emitted('saved')).toBeTruthy()
  })
})
