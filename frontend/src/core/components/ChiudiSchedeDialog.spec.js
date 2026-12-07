// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la scelta delle schede da chiudere oltre il limite (Tid, 2026-11-29):
//        che cosa `ChiudiSchedeDialog` propone e che cosa risponde al guard.
// Note: ⚠️ Si monta il dialog VERO con lo store VERO; si finge solo la cornice
//       `AppDialog` (si prova la scelta, non il chrome).
//
// Indice test:
//  1) si apre con la richiesta, e la piu' vecchia e' spuntata
//  2) la conferma risponde con le schede spuntate
//  3) «Annulla» risponde null e non chiude niente
//  4) senza spunte la conferma e' spenta
//  5) una scheda spuntata con modifiche non salvate fa rosso il pulsante
//  6) ⭐ con la pagina gia' aperta (D10): «vai a questa scheda» solo sulle sue
//     righe, e risponde `{ vai }` senza chiudere niente
// ------------------------------------------------------------
import { describe, it, expect, vi, beforeEach } from 'vitest'
import { defineComponent, nextTick } from 'vue'
import { createPinia, setActivePinia } from 'pinia'

import ChiudiSchedeDialog from './ChiudiSchedeDialog.vue'
import { useTabsStore } from '../../stores/tabs'
import { TABS } from '../constants'
import { monta } from '../../../test/montaggio'

vi.mock('../navigation', () => ({
  DOMAIN_MENUS: {},
  flattenMenu: () => [],
  resolveTabIcon: () => null,
  resolveTabDisplayLabel: (tab) => tab.label,
}))

const CorniceFinta = defineComponent({
  name: 'AppDialog',
  props: {
    visible: { type: Boolean, default: false },
    saveDisabled: { type: Boolean, default: false },
    saveSeverity: { type: String, default: null },
  },
  emits: ['save', 'cancel', 'update:visible'],
  template: '<div v-if="visible"><slot /></div>',
})

let tabs

function riempi() {
  for (let i = 1; i <= TABS.MAX_OPEN; i++) tabs.openTab({ path: `/d/p${i}`, label: `Scheda ${i}`, domain: 'd' })
}

async function apri(opzioni) {
  const wrapper = monta(ChiudiSchedeDialog, {}, { global: { stubs: { AppDialog: CorniceFinta } } })
  const risposta = tabs.chiediSchedeDaChiudere(opzioni)
  await nextTick()
  return { wrapper, cornice: wrapper.findComponent(CorniceFinta), risposta }
}

function spunte(wrapper) {
  return wrapper.findAll('input[type="checkbox"]')
}

describe('ChiudiSchedeDialog', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    tabs = useTabsStore()
    riempi()
  })

  it('1) si apre con la richiesta, e la piu\' vecchia e\' spuntata', async () => {
    const { wrapper, cornice } = await apri()
    expect(cornice.props('visible')).toBe(true)
    const caselle = spunte(wrapper)
    expect(caselle).toHaveLength(TABS.MAX_OPEN)
    expect(caselle.map(c => c.element.checked)).toEqual(caselle.map((_, i) => i === 0))
    expect(wrapper.text()).toContain('Scheda 1')
  })

  it('2) la conferma risponde con le schede spuntate', async () => {
    const { wrapper, cornice, risposta } = await apri()
    await spunte(wrapper)[3].setValue(true)
    cornice.vm.$emit('save')
    await expect(risposta).resolves.toEqual([tabs.tabs[0].id, tabs.tabs[3].id])
    await nextTick()
    expect(cornice.props('visible')).toBe(false)
  })

  it('3) «Annulla» risponde null e non chiude niente', async () => {
    const { cornice, risposta } = await apri()
    cornice.vm.$emit('cancel')
    await expect(risposta).resolves.toBeNull()
    expect(tabs.tabs).toHaveLength(TABS.MAX_OPEN)
  })

  it('4) senza spunte la conferma e\' spenta', async () => {
    const { wrapper, cornice } = await apri()
    expect(cornice.props('saveDisabled')).toBe(false)
    await spunte(wrapper)[0].setValue(false)
    expect(cornice.props('saveDisabled')).toBe(true)
  })

  it('5) una scheda spuntata con modifiche non salvate fa rosso il pulsante', async () => {
    tabs.tabs[5].dirty = true
    const { wrapper, cornice } = await apri()
    expect(cornice.props('saveSeverity')).toBeNull()
    expect(wrapper.text()).toContain('tabs.chiudi_schede.modifiche')
    await spunte(wrapper)[5].setValue(true)
    expect(cornice.props('saveSeverity')).toBe('danger')
  })

  // Giro 3 di brief-fe-content-tab-piu-schede-stessa-pagina (2026-12-07).
  it('6) ⭐ con la pagina gia\' aperta: «vai a questa scheda» solo sulle sue righe', async () => {
    const { wrapper, risposta } = await apri({ pagina: '/d/p3' })
    const vai = wrapper.findAll('button.app-action-btn')
    expect(vai).toHaveLength(1)
    await vai[0].trigger('click')
    expect(await risposta).toEqual({ vai: tabs.tabs[2].id })
    expect(tabs.tabs).toHaveLength(TABS.MAX_OPEN)
  })

  it('6-bis) senza pagina, nessun «vai»: la dialog di sempre', async () => {
    const { wrapper } = await apri()
    expect(wrapper.findAll('button.app-action-btn')).toHaveLength(0)
  })
})
