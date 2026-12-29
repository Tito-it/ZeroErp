// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: che cosa manda il drawer del listino in modifica. Il DB ricontrolla
//        la coppia utility / tipo ogni volta che arriva, anche uguale: con il
//        tipo spento nelle Matrici, mandarla sempre farebbe rifiutare la
//        correzione della sola descrizione.
// Indice test:
//   1) cambiata la descrizione: utility e tipo non viaggiano
//   2) cambiato il tipo: viaggiano in coppia
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'

const DETTAGLIO = {
  id: 7, codice: 'L7', descrizione: 'Prima', utility_id: 5, tipologia_id: 6,
  tipologia_codice: 'SERVIZI', tipologia_descrizione: 'Servizi', attivo: true, ha_storia: true,
}
const store = { fetchDetail: vi.fn(async () => DETTAGLIO), update: vi.fn(async () => ({ data: { data: {} } })) }
vi.mock('vue-router', () => ({
  useRoute: () => ({ query: {} }),
  useRouter: () => ({ push: vi.fn(), replace: vi.fn() }),
}))
vi.mock('../stores/listini', () => ({ useListiniStore: () => store }))
vi.mock('../../core/composables/useUtilityDefaultId', async () => {
  const { ref } = await import('vue')
  return { useUtilityDefaultId: () => ({ id: ref(null), load: async () => {} }) }
})

const { monta } = await import('../../../test/montaggio')
const { default: ListinoDrawer } = await import('./ListinoDrawer.vue')

const AppDrawerFinto = defineComponent({
  name: 'AppDrawerFinto',
  emits: ['save'],
  setup(_, { slots }) { return () => h('div', slots.default?.()) },
})
const TipologiaFinta = defineComponent({
  name: 'TipologiaFinta',
  props: ['modelValue', 'utilityId', 'voceCorrente'],
  emits: ['update:modelValue'],
  setup: () => () => h('div'),
})

async function apri() {
  const w = monta(ListinoDrawer, { visible: false, mode: 'edit', listinoId: 7 }, {
    global: { stubs: {
      AppDrawer: AppDrawerFinto, TipologiaListinoSelect: TipologiaFinta,
      UtilityPerRuoloSelect: true, ListinoVersioniTab: true,
    } },
  })
  await w.setProps({ visible: true })
  await flushPromises()
  return w
}
async function salva(w) {
  w.findComponent(AppDrawerFinto).vm.$emit('save')
  await flushPromises()
  return store.update.mock.calls[0]
}

describe('ListinoDrawer, salvataggio in modifica', () => {
  beforeEach(() => { store.update.mockClear() })

  it('la sola descrizione non porta con se\' utility e tipo', async () => {
    const w = await apri()
    expect(w.findComponent(TipologiaFinta).props('voceCorrente'))
      .toEqual({ id: 6, codice: 'SERVIZI', descrizione: 'Servizi' })
    await w.findAllComponents({ name: 'InputText' }).at(-1).setValue('Dopo')
    expect(await salva(w)).toEqual([7, { descrizione: 'Dopo' }])
  })

  it('il tipo cambiato viaggia con la sua utility', async () => {
    const w = await apri()
    w.findComponent(TipologiaFinta).vm.$emit('update:modelValue', 5)
    await flushPromises()
    expect(await salva(w)).toEqual([7, { descrizione: 'Prima', utility_id: 5, tipologia_id: 5 }])
  })
})
