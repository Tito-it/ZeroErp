// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la ricerca universale è del solo operatore, in una sede
//        (`ui.ricercaDisponibile`): la topbar la legge per mostrarsi, e
//        `openSearchDrawer` la rispetta, così anche la scorciatoia (R-PROFILO-1
//        di brief-db-accessi-area-clienti).
//
// Indice test:
//   1) per veste: l'operatore apre la ricerca, cliente, fornitore, client API e
//      chi non ha ancora il profilo no
//   2) la regola segue la sessione: il cambio di veste la ricalcola
// ------------------------------------------------------------

import { beforeEach, describe, expect, it } from 'vitest'
import { createPinia, setActivePinia } from 'pinia'
import { useAuthStore } from './auth'
import { useUiStore } from './ui'

beforeEach(() => {
  setActivePinia(createPinia())
})

describe('ricerca universale, solo per l\'operatore', () => {
  it.each([
    ['OPERATORE', true],
    ['CLIENTE', false],
    ['FORNITORE_PORTALE', false],
    ['API_CLIENT', false],
    [null, false],
  ])('1) veste %s → %s', (ruolo, attesa) => {
    useAuthStore().user = ruolo ? { ruolo_applicativo: ruolo } : null
    const ui = useUiStore()

    expect(ui.ricercaDisponibile).toBe(attesa)
    ui.openSearchDrawer()
    expect(ui.searchDrawerVisible).toBe(attesa)
  })

  it('2) il cambio di veste la ricalcola', () => {
    const auth = useAuthStore()
    const ui = useUiStore()
    auth.user = { ruolo_applicativo: 'OPERATORE' }
    expect(ui.ricercaDisponibile).toBe(true)

    auth.user = { ruolo_applicativo: 'CLIENTE' }
    expect(ui.ricercaDisponibile).toBe(false)
    ui.openSearchDrawer()
    expect(ui.searchDrawerVisible).toBe(false)
  })
})
