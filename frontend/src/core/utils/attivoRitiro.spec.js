// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il delta di `attivo` e del ritiro (`attivoRitiro.js`).
//
// Indice test:
//  1. niente di cambiato: vuoto, anche con due `Date` diverse dello stesso giorno
//  2. data messa, tolta, e interruttore spento
// ------------------------------------------------------------
import { describe, expect, it } from 'vitest'
import { deltaAttivoRitiro } from './attivoRitiro'

describe('deltaAttivoRitiro', () => {
  it('1. niente di cambiato: vuoto, anche con due Date dello stesso giorno', () => {
    expect(deltaAttivoRitiro({ attivo: true, obsoleto_dal: null }, { attivo: true, obsoleto_dal: null })).toEqual({})
    expect(deltaAttivoRitiro(
      { attivo: true, obsoleto_dal: new Date(2026, 11, 1) },
      { attivo: true, obsoleto_dal: new Date(2026, 11, 1) },
    )).toEqual({})
  })

  it('2. data messa, tolta, e interruttore spento', () => {
    const inUso = { attivo: true, obsoleto_dal: null }
    const ritirato = { attivo: true, obsoleto_dal: new Date(2026, 11, 1) }
    expect(deltaAttivoRitiro(ritirato, inUso)).toEqual({ obsoleto_dal: '2026-12-01' })
    expect(deltaAttivoRitiro(inUso, ritirato)).toEqual({ obsoleto_dal: null })
    expect(deltaAttivoRitiro({ attivo: false, obsoleto_dal: null }, inUso)).toEqual({ attivo: false })
  })
})
