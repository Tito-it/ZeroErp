// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la scelta fra le schede di una pagina gia' aperta (giro 3 di
//        brief-fe-content-tab-piu-schede-stessa-pagina, §5.2, 2026-12-07):
//        che cosa `SceltaSchedaDialog` mostra e che cosa risponde al guard.
// Note: ⚠️ Si monta il dialog VERO con lo store VERO; si finge solo la cornice
//       `AppDialog`, come in `ChiudiSchedeDialog.spec`.
//
// Indice test:
//  1) si apre con la richiesta e mostra solo le schede di quella pagina
//  2) una riga risponde `{ vai }`
//  3) «Apri nuova scheda» risponde `{ nuova: true }`
//  4) «Annulla» risponde null
// ------------------------------------------------------------
import { describe, it, expect, vi, beforeEach } from 'vitest'
import { defineComponent, nextTick } from 'vue'
import { createPinia, setActivePinia } from 'pinia'

import SceltaSchedaDialog from './SceltaSchedaDialog.vue'
import { useTabsStore } from '../../stores/tabs'
import { monta } from '../../../test/montaggio'

vi.mock('../navigation', () => ({
  DOMAIN_MENUS: {},
  flattenMenu: () => [],
  resolveTabIcon: () => null,
  resolveTabDisplayLabel: (tab) => `${tab.label}#${tab.numero}`,
}))

const CorniceFinta = defineComponent({
  name: 'AppDialog',
  props: { visible: { type: Boolean, default: false } },
  emits: ['save', 'cancel', 'update:visible'],
  template: '<div v-if="visible"><slot /></div>',
})

let tabs

async function apri() {
  const wrapper = monta(SceltaSchedaDialog, {}, { global: { stubs: { AppDialog: CorniceFinta } } })
  const risposta = tabs.chiediSceltaScheda('/vendite/preventivi')
  await nextTick()
  return { wrapper, cornice: wrapper.findComponent(CorniceFinta), risposta }
}

describe('SceltaSchedaDialog', () => {
  beforeEach(() => {
    sessionStorage.clear()
    setActivePinia(createPinia())
    tabs = useTabsStore()
    tabs.openTab({ path: '/vendite/preventivi', label: 'Preventivi', domain: 'v' })
    tabs.openTab({ path: '/vendite/ordini', label: 'Ordini', domain: 'v' })
    tabs.openTab({ path: '/vendite/preventivi', label: 'Preventivi', domain: 'v', nuova: true })
  })

  it('1) si apre con la richiesta e mostra solo le schede di quella pagina', async () => {
    const { wrapper, cornice } = await apri()
    expect(cornice.props('visible')).toBe(true)
    const righe = wrapper.findAll('.scelta-scheda-voce')
    expect(righe.map(r => r.text())).toEqual(['Preventivi#1', 'Preventivi#2'])
  })

  it('2) una riga risponde `{ vai }`', async () => {
    const { wrapper, risposta } = await apri()
    await wrapper.findAll('.scelta-scheda-voce')[0].trigger('click')
    expect(await risposta).toEqual({ vai: tabs.tabs[0].id })
  })

  it('3) «Apri nuova scheda» risponde `{ nuova: true }`', async () => {
    const { cornice, risposta } = await apri()
    cornice.vm.$emit('save')
    expect(await risposta).toEqual({ nuova: true })
  })

  it('4) «Annulla» risponde null', async () => {
    const { cornice, risposta } = await apri()
    cornice.vm.$emit('cancel')
    expect(await risposta).toBeNull()
    await nextTick()
    expect(cornice.props('visible')).toBe(false)
  })
})
