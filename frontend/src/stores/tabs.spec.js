// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: oltre il limite l'operatore sceglie quali schede chiudere (Tid,
//        2026-11-29) — quando serve far posto, che si propone la piu'
//        vecchia, che la richiesta risponda sempre e solo con schede aperte.
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { createPinia, setActivePinia } from 'pinia'
import { TABS } from '../core/constants'
import { useTabsStore } from './tabs'

vi.mock('../core/navigation', () => ({ DOMAIN_MENUS: {}, resolveTabIcon: () => null }))
vi.mock('../core/storage', () => ({ session: { get: () => null, set: () => {}, remove: () => {} }, STORAGE_KEYS: {} }))

function riempi(tabs, n = TABS.MAX_OPEN) {
  for (let i = 1; i <= n; i++) tabs.openTab({ path: `/d/p${i}`, domain: 'd' })
}

describe('tabs: scelta delle schede da chiudere oltre il limite', () => {
  let tabs
  beforeEach(() => {
    setActivePinia(createPinia())
    tabs = useTabsStore()
  })

  it('sotto il limite non serve far posto', () => {
    riempi(tabs, TABS.MAX_OPEN - 1)
    expect(tabs.serveFarePosto('/d/nuova')).toBe(false)
  })

  it('al limite serve far posto', () => {
    riempi(tabs)
    expect(tabs.serveFarePosto('/d/nuova')).toBe(true)
  })

  it('al limite una scheda gia\' aperta si riattiva, non serve far posto', () => {
    riempi(tabs)
    expect(tabs.serveFarePosto('/d/p3')).toBe(false)
  })

  it('openTab oltre il limite non apre: la scelta non si salta', () => {
    riempi(tabs)
    expect(tabs.openTab({ path: '/d/nuova', domain: 'd' })).toBeNull()
    expect(tabs.tabs).toHaveLength(TABS.MAX_OPEN)
  })

  it('propone la piu\' vecchia, non l\'attiva ne\' l\'ultima', () => {
    riempi(tabs)
    tabs.activateTab(tabs.tabs[2].id)
    tabs.chiediSchedeDaChiudere()
    expect(tabs.richiestaChiusura?.proposta).toBe(tabs.tabs[0].id)
  })

  it('risponde con le schede scelte e si svuota', async () => {
    riempi(tabs)
    const scelte = [tabs.tabs[1].id, tabs.tabs[4].id]
    const promessa = tabs.chiediSchedeDaChiudere()
    tabs.richiestaChiusura.rispondi(scelte)
    await expect(promessa).resolves.toEqual(scelte)
    expect(tabs.richiestaChiusura).toBeNull()
  })

  it('«Annulla» o nessuna scelta rispondono null', async () => {
    riempi(tabs)
    const annullata = tabs.chiediSchedeDaChiudere()
    tabs.richiestaChiusura.rispondi(null)
    await expect(annullata).resolves.toBeNull()
    const vuota = tabs.chiediSchedeDaChiudere()
    tabs.richiestaChiusura.rispondi([])
    await expect(vuota).resolves.toBeNull()
  })

  it('un id di una scheda non piu\' aperta non conta: non libera posto', async () => {
    riempi(tabs)
    const promessa = tabs.chiediSchedeDaChiudere()
    tabs.richiestaChiusura.rispondi(['tab-che-non-esiste'])
    await expect(promessa).resolves.toBeNull()
  })

  it('una seconda richiesta chiude la prima con null, o resterebbe appesa', async () => {
    riempi(tabs)
    const prima = tabs.chiediSchedeDaChiudere()
    const seconda = tabs.chiediSchedeDaChiudere()
    await expect(prima).resolves.toBeNull()
    expect(tabs.richiestaChiusura).not.toBeNull()
    tabs.richiestaChiusura.rispondi(null)
    await expect(seconda).resolves.toBeNull()
  })

  it('chiuse le scelte, la nuova si apre in coda ed e\' l\'attiva', () => {
    riempi(tabs)
    const chiuse = [tabs.tabs[0].id, tabs.tabs[1].id]
    for (const id of chiuse) tabs.removeTab(id)
    const nuova = tabs.openTab({ path: '/d/nuova', domain: 'd' })
    expect(tabs.tabs).toHaveLength(TABS.MAX_OPEN - 1)
    expect(tabs.tabs.some(t => chiuse.includes(t.id))).toBe(false)
    expect(tabs.tabs.at(-1).path).toBe('/d/nuova')
    expect(tabs.activeTabId).toBe(nuova.id)
  })
})
