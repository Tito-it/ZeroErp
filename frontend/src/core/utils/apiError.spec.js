// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: `eAccessoNegato` — il rifiuto (401/403) che i lettori ambientali
//        nascondono, distinto da ogni altro errore (estratto 2026-10-31).
//        `chiaveLinkNonVerificato` — il link che nessuno ha giudicato.
//
// Indice test:
//   1) 401 e 403 sono un rifiuto
//   2) ogni altro errore non lo e' (5xx, 404, rete senza risposta, null)
//   3) 429, rete e guasto: il link non e' stato giudicato, con la sua frase
//   4) un rifiuto del server e' un giudizio: nessuna frase
// ------------------------------------------------------------

import { describe, it, expect } from 'vitest'
import { chiaveLinkNonVerificato, eAccessoNegato } from './apiError'

const errore = (status) => ({ response: { status } })

describe('eAccessoNegato', () => {
  it('1) 401 e 403 sono un rifiuto', () => {
    expect(eAccessoNegato(errore(401))).toBe(true)
    expect(eAccessoNegato(errore(403))).toBe(true)
  })

  it('2) ogni altro errore non lo e\'', () => {
    expect(eAccessoNegato(errore(500))).toBe(false)
    expect(eAccessoNegato(errore(404))).toBe(false)
    expect(eAccessoNegato(new Error('Network Error'))).toBe(false)
    expect(eAccessoNegato(null)).toBe(false)
  })
})

describe('chiaveLinkNonVerificato', () => {
  it('3) 429, rete e guasto: il link non e\' stato giudicato', () => {
    expect(chiaveLinkNonVerificato(errore(429))).toBe('auth.link_too_many_requests')
    expect(chiaveLinkNonVerificato(errore(500))).toBe('auth.link_check_failed')
    expect(chiaveLinkNonVerificato(errore(503))).toBe('auth.link_check_failed')
    expect(chiaveLinkNonVerificato(new Error('Network Error'))).toBe('auth.link_check_failed')
  })

  it('4) un rifiuto del server e\' un giudizio', () => {
    expect(chiaveLinkNonVerificato(errore(400))).toBe('')
    expect(chiaveLinkNonVerificato(errore(404))).toBe('')
  })
})
