// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: ogni rotta ha il suo nome nei due locales. Testata, linguetta e
//        briciole lo leggono da `nav.<domain>` e `nav_menu.<domain>.<menuKey>`.
// Note: la chiave mancante non da' errori: a video esce la chiave grezza. Cosi'
//       il primo cliente entrato dal portale leggeva `nav.portale` (2026-12-11).
//
// Indice test:
//   1) ogni dominio dichiarato da una rotta ha `nav.<domain>`
//   2) ogni voce dichiarata da una rotta ha `nav_menu.<domain>.<menuKey>`
// ------------------------------------------------------------

import { describe, expect, it } from 'vitest'
import { creaRouter } from './index'
import en from '../locales/en.json'
import it_ from '../locales/it.json'

const META = creaRouter('/').getRoutes().map(r => r.meta).filter(m => m.domain)

describe.each([['it', it_], ['en', en]])('etichette delle rotte (%s)', (_lingua, messaggi) => {
  it('ogni dominio ha la sua voce in `nav`', () => {
    const mancanti = META.filter(m => !messaggi.nav[m.domain]).map(m => m.domain)
    expect([...new Set(mancanti)]).toEqual([])
  })

  it('ogni `menuKey` ha la sua voce in `nav_menu`', () => {
    const mancanti = META
      .filter(m => m.menuKey && typeof messaggi.nav_menu[m.domain]?.[m.menuKey] !== 'string')
      .map(m => `${m.domain}.${m.menuKey}`)
    expect([...new Set(mancanti)]).toEqual([])
  })
})
