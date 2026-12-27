// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: `risolviBersaglio` — dal bersaglio di un errore a una destinazione,
//        con l'id nella FORMA dichiarata (2026-11-11, S-BE-1: ARTICOLO e
//        PROMO_ARTICOLO, il padre spento del require ATTIVO; 2026-12-09,
//        R-F-3: SOGGETTO, il cliente da verificare).
//
// Indice test:
//  1) ARTICOLO: l'id uuid resta stringa, si va alla lista col deep-link `?open=`
//  2) ARTICOLO: un id numerico non e' un articolo → nessun pulsante
//  3) PROMO_ARTICOLO: l'id diventa numero, lista promo col deep-link
//  4) un tipo numerico (FATTURA) con un uuid → nessun pulsante
//  5) area bloccata a chi legge → nessun pulsante
//  6) un tipo che nessuna schermata apre dal solo id (LISTINO_VERSIONE) → nessun pulsante
//  7) SOGGETTO (2026-12-09, R-F-3): uuid, lista Soggetti col deep-link; area
//     anagrafiche bloccata o id numerico → nessun pulsante
//  8) PSP: lista PSP col deep-link, area pagamenti
//  9) ISTANZA_UTILITY: l'id della rotta e' quello del suo soggetto
// ------------------------------------------------------------
import { describe, expect, it, vi } from 'vitest'

vi.mock('./apiCore', () => ({
  getIstanzaUtilityLookupById: vi.fn(async (id) => ({
    data: { data: id === 5 ? { soggetto_id: 'uuid-soggetto' } : null },
  })),
}))
import { BERSAGLIO_TIPI, risolviBersaglio } from './bersagli'

const UUID = '019bbee2-5f6a-704f-bbd0-34ed84db252d'
const libero = { isAreaBlocked: () => false, isSuperAdmin: false }

describe('risolviBersaglio', () => {
  it('1) ARTICOLO: uuid, lista articoli col deep-link', () => {
    const r = risolviBersaglio({ tipo: BERSAGLIO_TIPI.ARTICOLO, id: UUID }, libero)
    expect(r).toMatchObject({
      tipo: 'ARTICOLO', id: UUID, rotta: { name: 'catalogo-articoli', queryKey: 'open' },
    })
  })

  it('2) ARTICOLO: un id numerico non e\' un articolo', () => {
    expect(risolviBersaglio({ tipo: 'ARTICOLO', id: '42' }, libero)).toBeNull()
  })

  it('3) PROMO_ARTICOLO: id numerico, lista promo', () => {
    const r = risolviBersaglio({ tipo: BERSAGLIO_TIPI.PROMO_ARTICOLO, id: '12' }, libero)
    expect(r).toMatchObject({ id: 12, rotta: { name: 'vendite-promo-articoli', queryKey: 'open' } })
  })

  it('4) un tipo numerico con un uuid → null', () => {
    expect(risolviBersaglio({ tipo: 'FATTURA', id: UUID }, libero)).toBeNull()
  })

  it('5) area bloccata → null', () => {
    const bloccato = { isAreaBlocked: (area) => area === 'catalogo', isSuperAdmin: false }
    expect(risolviBersaglio({ tipo: 'ARTICOLO', id: UUID }, bloccato)).toBeNull()
  })

  it('6) LISTINO_VERSIONE non si apre dal solo id → null', () => {
    expect(risolviBersaglio({ tipo: 'LISTINO_VERSIONE', id: '3' }, libero)).toBeNull()
  })

  it('7) SOGGETTO: uuid, lista Soggetti; area bloccata o id numerico → null', () => {
    const r = risolviBersaglio({ tipo: BERSAGLIO_TIPI.SOGGETTO, id: UUID }, libero)
    expect(r).toMatchObject({
      tipo: 'SOGGETTO', id: UUID, rotta: { name: 'anagrafiche-soggetti', queryKey: 'open' },
    })
    const bloccato = { isAreaBlocked: (area) => area === 'anagrafiche', isSuperAdmin: false }
    expect(risolviBersaglio({ tipo: 'SOGGETTO', id: UUID }, bloccato)).toBeNull()
    expect(risolviBersaglio({ tipo: 'SOGGETTO', id: '42' }, libero)).toBeNull()
  })

  it('8) PSP: id numerico, lista PSP; area pagamenti bloccata → null', () => {
    expect(risolviBersaglio({ tipo: 'PSP', id: '12' }, libero)).toMatchObject({
      id: 12, rotta: { name: 'pagamenti-psp', queryKey: 'open' },
    })
    const bloccato = { isAreaBlocked: (area) => area === 'pagamenti', isSuperAdmin: false }
    expect(risolviBersaglio({ tipo: 'PSP', id: '12' }, bloccato)).toBeNull()
  })

  it('9) ISTANZA_UTILITY: apre la scheda del suo soggetto', async () => {
    const r = risolviBersaglio({ tipo: 'ISTANZA_UTILITY', id: '5' }, libero)
    expect(r.rotta).toEqual({ name: 'anagrafiche-soggetti', queryKey: 'open' })
    expect(await r.traduciId(r.id)).toBe('uuid-soggetto')
    expect(await r.traduciId(6)).toBeNull()
  })
})
