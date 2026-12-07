// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Fissa il riassunto dei filtri di una scheda (D12 di
//        brief-fe-content-tab-piu-schede-stessa-pagina, 2026-12-07): il testo
//        cercato e il numero dei filtri attivi, lo stesso del segno dei
//        filtri della lista.
//
// Indice test:
//  1. ricerca e filtri, separati
//  2. il numero e' quello di `segnoFiltri`: un valore neutro non conta
//  3. niente che restringe: «nessun filtro»
//  4. uno store senza `filters` (pagina non convertita, vista non montata): vuoto
// ------------------------------------------------------------
import { describe, expect, it } from 'vitest'
import { riassuntoDaStore } from './useRiassuntoScheda'

// La traduzione finta dice chiave, parametri e numero.
const t = (k, p = {}, n) => `${k}${p.testo ? `:${p.testo}` : ''}${n !== undefined ? `:${n}` : ''}`

function store(filters) {
  return {
    filters,
    chiaviFiltro: ['stato', 'cliente', 'storico'],
    filtriDefault: { stato: null, cliente: null, storico: true },
    filtriNeutri: { storico: false },
  }
}

describe('riassuntoDaStore', () => {
  it('ricerca e filtri, separati', () => {
    expect(riassuntoDaStore(store({ search: ' rossi ', stato: 'BOZZA', cliente: 4, storico: true }), t))
      .toBe('tabs.riassunto.ricerca:rossi · tabs.riassunto.filtri:3')
  })

  it('il numero e\' quello di `segnoFiltri`: un valore neutro non conta', () => {
    expect(riassuntoDaStore(store({ search: '', stato: 'BOZZA', cliente: null, storico: false }), t))
      .toBe('tabs.riassunto.filtri:1')
  })

  it('niente che restringe: «nessun filtro»', () => {
    expect(riassuntoDaStore(store({ search: '', stato: null, cliente: null, storico: false }), t))
      .toBe('tabs.riassunto.nessuno')
  })

  it('uno store senza `filters`: vuoto', () => {
    expect(riassuntoDaStore(null, t)).toBe('')
    expect(riassuntoDaStore({}, t)).toBe('')
  })
})
