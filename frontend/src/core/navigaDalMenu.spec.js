// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: `navigaDalMenu` — l'intenzione dichiarata e la navigazione forzata
//        (giro 3 di brief-fe-content-tab-piu-schede-stessa-pagina):
//   1) verso un'altra pagina: push forzato, nuova voce di cronologia
//   2) verso la pagina a video: push forzato che SOSTITUISCE la voce, o ogni
//      clic lascerebbe un «Indietro» che non porta da nessuna parte
//   3) Ctrl+clic e tasto centrale dichiarano una scheda nuova
// ------------------------------------------------------------

import { describe, it, expect, beforeEach, vi } from 'vitest'
import { createPinia, setActivePinia } from 'pinia'
import { createMemoryHistory, createRouter } from 'vue-router'
import { navigaDalMenu } from './navigaDalMenu'
import { INTENZIONE, useTabsStore } from '../stores/tabs'

const Vuota = { render: () => null }

// Il router su una history di memoria, gia' su `partenza`, con le scritture
// della cronologia osservate.
async function creaRouter(partenza) {
  const history = createMemoryHistory()
  const router = createRouter({
    history,
    routes: [
      { path: '/a', component: Vuota },
      { path: '/b', component: Vuota },
    ],
  })
  await router.push(partenza)
  const cronologia = { push: vi.spyOn(history, 'push'), replace: vi.spyOn(history, 'replace') }
  const voci = []
  router.afterEach((to) => voci.push(to.fullPath))
  return { router, cronologia, voci }
}

describe('navigaDalMenu', () => {
  beforeEach(() => setActivePinia(createPinia()))

  it('1) verso un\'altra pagina: una voce in piu\' nella cronologia', async () => {
    const { router, cronologia, voci } = await creaRouter('/a')
    await navigaDalMenu(router, '/b')
    expect(voci).toEqual(['/b'])
    expect(cronologia.push).toHaveBeenCalledTimes(1)
    expect(cronologia.replace).not.toHaveBeenCalled()
    expect(useTabsStore().prendiIntenzione('/b')).toBe(INTENZIONE.MENU)
  })

  it('2) ⭐ verso la pagina a video: la navigazione gira, la cronologia non cresce', async () => {
    const { router, cronologia, voci } = await creaRouter('/a')
    await navigaDalMenu(router, '/a')
    // Il guard gira (e' il motivo di `force`)...
    expect(voci).toEqual(['/a'])
    // ...ma la voce si sostituisce: nessun doppione di '/a'.
    expect(cronologia.push).not.toHaveBeenCalled()
    expect(cronologia.replace).toHaveBeenCalledTimes(1)
  })

  it('3) Ctrl+clic e tasto centrale chiedono una scheda nuova', async () => {
    const { router } = await creaRouter('/a')
    await navigaDalMenu(router, '/b', { ctrlKey: true, button: 0 })
    expect(useTabsStore().prendiIntenzione('/b')).toBe(INTENZIONE.NUOVA)
    await navigaDalMenu(router, '/a', { button: 1 })
    expect(useTabsStore().prendiIntenzione('/a')).toBe(INTENZIONE.NUOVA)
  })
})
