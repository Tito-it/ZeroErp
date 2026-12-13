// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il link «Iscriviti» sotto il login della porta (punto
//        `LOGIN_PORTA_LINK`) e la regola che decide se l'iscrizione e' aperta
//        (`iscrizioneAperta`, condivisa con la pagina `/iscrizione`).
//        Un link verso una pagina chiusa e' un invito a vuoto; un errore del
//        modulo mostrato sul login fermerebbe chi vuole solo entrare.
//
// Indice test:
//  1. iscrizioneAperta: serve almeno una utility e almeno una natura
//  2. modulo aperto: il link c'e' e porta alla rotta `iscrizione`
//  3. nessuna utility aperta: niente link
//  4. modulo che non si legge: niente link, nessun errore
// ------------------------------------------------------------

import { describe, expect, it, vi, beforeEach } from 'vitest'
import { flushPromises } from '@vue/test-utils'

vi.mock('../api/iscrizione', async (originale) => ({
  ...(await originale()),
  getModuloIscrizione: vi.fn(),
}))

const { monta } = await import('../../../test/montaggio')
const { default: IscrizioneLinkLogin } = await import('./IscrizioneLinkLogin.vue')
const iscrizione = await import('../api/iscrizione')

const APERTO = { utilities: [{ utility_id: 3 }], nature: [{ id: 12 }] }

async function monte() {
  const w = monta(IscrizioneLinkLogin, {}, {
    global: { stubs: { RouterLink: { name: 'RouterLink', props: ['to'], template: '<a class="link-finto"><slot /></a>' } } },
  })
  await flushPromises()
  return w
}

// ⚠️ Con le graffe: una funzione RESTITUITA da `beforeEach` Vitest la chiama
//    come pulizia a fine test, e `mockReset()` restituisce il mock stesso — il
//    test 4 lo vedeva chiamato una seconda volta, fuori dal componente.
beforeEach(() => { iscrizione.getModuloIscrizione.mockReset() })

describe('iscrizioneAperta', () => {
  it('1. serve almeno una utility e almeno una natura', () => {
    expect(iscrizione.iscrizioneAperta(APERTO)).toBe(true)
    expect(iscrizione.iscrizioneAperta({ ...APERTO, utilities: [] })).toBe(false)
    expect(iscrizione.iscrizioneAperta({ ...APERTO, nature: [] })).toBe(false)
    expect(iscrizione.iscrizioneAperta({})).toBe(false)
    expect(iscrizione.iscrizioneAperta(null)).toBe(false)
  })
})

describe('IscrizioneLinkLogin', () => {
  it('2. modulo aperto: il link verso la rotta iscrizione', async () => {
    iscrizione.getModuloIscrizione.mockResolvedValue({ data: { data: APERTO } })
    const w = await monte()
    const link = w.findComponent({ name: 'RouterLink' })
    expect(link.exists()).toBe(true)
    expect(link.props('to')).toEqual({ name: 'iscrizione' })
  })

  it('3. nessuna utility aperta: niente link', async () => {
    iscrizione.getModuloIscrizione.mockResolvedValue({ data: { data: { ...APERTO, utilities: [] } } })
    const w = await monte()
    expect(w.find('.link-finto').exists()).toBe(false)
  })

  it('4. modulo che non si legge: niente link, nessun errore', async () => {
    iscrizione.getModuloIscrizione.mockRejectedValue(new Error('E_PORTA_NON_TROVATA'))
    const w = await monte()
    expect(w.find('.link-finto').exists()).toBe(false)
    expect(w.text()).toBe('')
  })
})
