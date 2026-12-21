// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: quali file si vedono nel browser, e con che tipo (`anteprimaFile`).
//
// Indice test:
//  1. il tipo dal MIME dichiarato, o dall'estensione se il MIME manca
//  2. ⛔ HTML e formati d'ufficio non si mostrano, nemmeno col nome di un PDF
//  3. il blob da mostrare porta il solo tipo deciso qui
// ------------------------------------------------------------
import { describe, expect, it } from 'vitest'
import { ANTEPRIMA, perAnteprima, tipoAnteprima } from './anteprimaFile'

describe('anteprimaFile', () => {
  it.each([
    ['a.pdf', 'application/pdf', ANTEPRIMA.PDF],
    ['senza-estensione', 'application/pdf', ANTEPRIMA.PDF],
    ['foto.JPG', '', ANTEPRIMA.IMMAGINE],
    ['foto.png', 'application/octet-stream', ANTEPRIMA.IMMAGINE],
    ['dati.csv', 'text/csv; charset=utf-8', ANTEPRIMA.TESTO],
  ])('1. %s (%s) → %s', (nome, mime, atteso) => {
    expect(tipoAnteprima(nome, mime)).toBe(atteso)
  })

  it.each([
    ['pagina.html', 'text/html'],
    ['finto.pdf', 'text/html'],
    ['lettera.docx', ''],
    ['', undefined],
  ])('2. %s (%s) non si mostra', (nome, mime) => {
    expect(tipoAnteprima(nome, mime)).toBe(null)
    expect(perAnteprima(new Blob(['x'], { type: mime || '' }), nome)).toBe(null)
  })

  it('3. il tipo del blob si riscrive', () => {
    expect(perAnteprima(new Blob(['x']), 'a.pdf').type).toBe('application/pdf')
  })
})
