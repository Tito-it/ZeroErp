// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il nome di un file dalla risposta di download (`extractFileName`).
//
// Indice test:
//  1. le forme di Content-Disposition; `filename*` vince su `filename`;
//     virgolette e barre protette (`\"`) tornano quelle del nome
//  2. ⛔ un `filename*` malformato non solleva: si ripiega su `filename`
//  3. senza nome leggibile: `null`, e il ripiego e' del chiamante
// ------------------------------------------------------------
import { describe, expect, it } from 'vitest'
import { extractFileName } from './download'

const risposta = (cd) => ({ headers: { 'content-disposition': cd } })

describe('extractFileName', () => {
  it.each([
    ['attachment; filename="P-1.pdf"', 'P-1.pdf'],
    ['inline; filename=P-1.pdf', 'P-1.pdf'],
    ['attachment; filename="x.pdf"; filename*=UTF-8\'\'Offerta%20%E2%82%AC.pdf', 'Offerta €.pdf'],
    ['attachment; filename*=utf-8\'\'a.csv; size=3', 'a.csv'],
    ['attachment; filename="Atto \\"A\\"; bozza.pdf"', 'Atto "A"; bozza.pdf'],
    ['attachment; filename="a\\\\b.pdf"', 'a\\b.pdf'],
  ])('1. %s', (cd, atteso) => {
    expect(extractFileName(risposta(cd))).toBe(atteso)
  })

  it('2. codifica malformata: il nome semplice', () => {
    expect(extractFileName(risposta('attachment; filename="x.pdf"; filename*=UTF-8\'\'%E2%82.pdf'))).toBe('x.pdf')
  })

  it.each([[undefined], [{}], [{ headers: {} }], [risposta('attachment')]])('3. senza nome', (r) => {
    expect(extractFileName(r)).toBe(null)
  })
})
