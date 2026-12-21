// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio della spia degli allegati (`AllegatiSpia`) e della sua resa
//        nelle liste (`formato = allegati` di `CellaConfigurabile`): la
//        graffetta col numero dove ce n'e' almeno uno, niente a zero e sul
//        null, e in lista non e' il numero come testo.
//
// Indice test:
//  1. un numero: la graffetta, il numero, il nome per chi non vede
//  2. zero e null: niente
//  3. CellaConfigurabile `formato=allegati`: la spia; non e' testo
// ------------------------------------------------------------
import { describe, expect, it } from 'vitest'
import AllegatiSpia from './AllegatiSpia.vue'
import CellaConfigurabile, { testoCella } from './CellaConfigurabile.vue'
import { MANAGE_ICONS } from '../constants'
import { monta } from '../../../test/montaggio'

const GRAFFETTA = `.${MANAGE_ICONS.ALLEGATI.split(' ').pop()}`

describe('AllegatiSpia', () => {
  it('1. un numero: graffetta, numero e nome', () => {
    const spia = monta(AllegatiSpia, { numero: 2 }).find('.allegati-spia')
    expect(spia.exists()).toBe(true)
    expect(spia.find(GRAFFETTA).exists()).toBe(true)
    expect(spia.text()).toBe('2')
    expect(spia.attributes('role')).toBe('img')
    expect(spia.attributes('aria-label')).toBeTruthy()
  })

  it.each([[0], [null], [undefined]])('2. %s: niente', (numero) => {
    expect(monta(AllegatiSpia, { numero }).find('.allegati-spia').exists()).toBe(false)
  })

  it('3. CellaConfigurabile formato=allegati: la spia, non testo', () => {
    const col = { codice: 'allegati', campo_sorgente: 'allegati_count', formato: 'allegati', tipo_dato: 'numeric' }
    const con = monta(CellaConfigurabile, { col, data: { allegati_count: 3 } })
    expect(con.find('.allegati-spia').exists()).toBe(true)
    expect(con.text()).toBe('3')
    const senza = monta(CellaConfigurabile, { col, data: { allegati_count: 0 } })
    expect(senza.find('.allegati-spia').exists()).toBe(false)
    expect(senza.text()).toBe('')
    expect(testoCella(col, { allegati_count: 3 })).toBeNull()
  })
})
