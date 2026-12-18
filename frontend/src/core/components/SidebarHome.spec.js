// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Quando la home della sidebar chiede di chiudere il menu a comparsa
//        (evento `navigate`, che `AppLayout` usa per chiudere il drawer su
//        telefono e tablet).
//
// ⭐ Il difetto che pinna (rilievo di Tid, 2026-12-18): scegliere un'area
//    chiudeva il menu, e sul telefono andava riaperto subito per scegliere la
//    pagina dell'area. Chiude solo la scelta di una pagina.
//
// Indice test:
//   1) ⭐ un'area: il menu resta aperto e passa all'area
//   2) la Home: e' una pagina, il menu si chiude
// ------------------------------------------------------------

import { describe, it, expect, vi, beforeEach } from 'vitest'
import { createPinia, setActivePinia } from 'pinia'

import SidebarHome from './SidebarHome.vue'
import { useAuthStore } from '../../stores/auth'
import { useNavigationStore } from '../../stores/navigation'
import { monta } from '../../../test/montaggio'

const push = vi.fn()
vi.mock('vue-router', () => ({
  useRoute: () => ({ path: '/', query: {} }),
  useRouter: () => ({ push }),
}))

function montaHome() {
  useAuthStore().user = { is_super_admin: true }
  return monta(SidebarHome)
}

describe('SidebarHome — quando il menu a comparsa si chiude', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    push.mockClear()
  })

  it('1) un\'area: il menu resta aperto e passa all\'area', async () => {
    const w = montaHome()
    const aree = w.findAll('.sidebar-item').filter(v => !v.classes('sidebar-item-testa'))
    expect(aree.length).toBeGreaterThan(0)
    await aree[0].trigger('click')
    expect(useNavigationStore().currentDomain).not.toBeNull()
    expect(w.emitted('navigate')).toBeUndefined()
  })

  it('2) la Home: e\' una pagina, il menu si chiude', async () => {
    const w = montaHome()
    await w.find('.sidebar-item-testa').trigger('click')
    expect(w.emitted('navigate')).toHaveLength(1)
  })
})
