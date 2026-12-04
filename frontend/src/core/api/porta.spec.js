// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: `leggiBaseDellaPorta` (P-PERCORSO-2 di brief-db-accessi-area-
//        clienti, §5.14.6 punto 5): la base della pagina dalla risposta di
//        `GET /core/porta/`, e `/` quando la domanda fallisce o la risposta
//        non e' un percorso.
//
// Indice test:
//   1) la base della porta (`/Rossi/`) com'e' arrivata
//   2) risposta senza base, o che non e' un percorso → `/`
//   3) domanda fallita → `/`, detto in console
// ------------------------------------------------------------

import { describe, it, expect, vi, beforeEach } from 'vitest'

const apiGet = vi.fn()
vi.mock('../api', () => ({ default: { get: (...a) => apiGet(...a) } }))

const { leggiBaseDellaPorta } = await import('./porta')

describe('leggiBaseDellaPorta', () => {
  beforeEach(() => { apiGet.mockReset() })

  it('1) la base della porta com\'e\' arrivata', async () => {
    apiGet.mockResolvedValue({ data: { data: { base: '/Rossi/' } } })
    expect(await leggiBaseDellaPorta()).toBe('/Rossi/')
    expect(apiGet).toHaveBeenCalledWith('/core/porta/')
  })

  it('2) senza base, o con una base che non e\' un percorso → «/»', async () => {
    for (const data of [{}, { base: null }, { base: 'https://altro.example/' }]) {
      apiGet.mockResolvedValue({ data: { data } })
      expect(await leggiBaseDellaPorta()).toBe('/')
    }
  })

  it('3) domanda fallita → «/», detto in console', async () => {
    apiGet.mockRejectedValue(new Error('rete'))
    const errore = vi.spyOn(console, 'error').mockImplementation(() => {})
    try {
      expect(await leggiBaseDellaPorta()).toBe('/')
      expect(errore).toHaveBeenCalledTimes(1)
    } finally {
      errore.mockRestore()
    }
  })
})
