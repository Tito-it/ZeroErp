// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: `leggiPortaDellaPagina` (P-PERCORSO-2 di brief-db-accessi-area-
//        clienti, §5.14.6 punto 5): la base della pagina, e se e' di una
//        porta, dalla risposta di `GET /core/porta/`; `/` senza porta quando
//        la domanda fallisce o la risposta non e' un percorso.
//
// Indice test:
//   1) la porta (`/Rossi/`, o solo host) com'e' arrivata
//   2) risposta senza base, o che non e' un percorso → `/` senza porta
//   3) domanda fallita → `/` senza porta, detto in console
// ------------------------------------------------------------

import { describe, it, expect, vi, beforeEach } from 'vitest'

const apiGet = vi.fn()
vi.mock('../api', () => ({ default: { get: (...a) => apiGet(...a) } }))

const { leggiPortaDellaPagina } = await import('./porta')

const SENZA_PORTA = { base: '/', porta: false }

describe('leggiPortaDellaPagina', () => {
  beforeEach(() => { apiGet.mockReset() })

  it('1) la porta com\'e\' arrivata', async () => {
    for (const data of [{ base: '/Rossi/', porta: true }, { base: '/', porta: true }, SENZA_PORTA]) {
      apiGet.mockResolvedValue({ data: { data } })
      expect(await leggiPortaDellaPagina()).toEqual(data)
    }
    expect(apiGet).toHaveBeenCalledWith('/core/porta/')
  })

  it('2) senza base, o con una base che non e\' un percorso → «/» senza porta', async () => {
    for (const data of [{}, { base: null, porta: true }, { base: 'https://altro.example/', porta: true }]) {
      apiGet.mockResolvedValue({ data: { data } })
      expect(await leggiPortaDellaPagina()).toEqual(SENZA_PORTA)
    }
  })

  it('3) domanda fallita → «/» senza porta, detto in console', async () => {
    apiGet.mockRejectedValue(new Error('rete'))
    const errore = vi.spyOn(console, 'error').mockImplementation(() => {})
    try {
      expect(await leggiPortaDellaPagina()).toEqual(SENZA_PORTA)
      expect(errore).toHaveBeenCalledTimes(1)
    } finally {
      errore.mockRestore()
    }
  })
})
