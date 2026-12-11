// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Il canale di login dalla porta della pagina, e la pagina che serve
//        anche l'operatore (porta solo host).
//
// Indice test:
//   1) senza porta, o prima della consegna → ADMIN, pagina dell'operatore
//   2) porta con un percorso → PORTALE, niente operatore
//   3) porta solo host → PORTALE, e anche l'operatore
// ------------------------------------------------------------

import { afterEach, describe, expect, it } from 'vitest'
import { canaleDellaPagina, paginaAncheOperatore, registraPortaDellaPagina } from './portaDellaPagina'

describe('portaDellaPagina', () => {
  afterEach(() => registraPortaDellaPagina(null))

  it('1) senza porta, o prima della consegna → ADMIN', () => {
    expect([canaleDellaPagina(), paginaAncheOperatore()]).toEqual(['ADMIN', true])
    registraPortaDellaPagina({ base: '/', porta: false })
    expect([canaleDellaPagina(), paginaAncheOperatore()]).toEqual(['ADMIN', true])
  })

  it('2) porta con un percorso → PORTALE, niente operatore', () => {
    registraPortaDellaPagina({ base: '/Rossi/', porta: true })
    expect([canaleDellaPagina(), paginaAncheOperatore()]).toEqual(['PORTALE', false])
  })

  it("3) porta solo host → PORTALE, e anche l'operatore", () => {
    registraPortaDellaPagina({ base: '/', porta: true })
    expect([canaleDellaPagina(), paginaAncheOperatore()]).toEqual(['PORTALE', true])
  })
})
