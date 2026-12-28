// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: le righe di dettaglio della ricerca universale: il fornitore e' una
//        riga per azienda, e ogni riga dice la sua (2026-12-27).
//
// Indice test:
//  1. fornitore di due aziende: due righe, ciascuna con la sua azienda
//  2. cliente e generico: nessuna colonna dell'azienda
// ------------------------------------------------------------
import { describe, expect, it, vi } from 'vitest'
import { ref } from 'vue'

const righe = ref([])
vi.mock('../../composables/useSearchDetail', () => ({
  useSearchDetail: () => ({ detailRows: righe, loading: ref(false) }),
}))
const { monta } = await import('../../../../test/montaggio')
const { default: SearchDetailTable } = await import('./SearchDetailTable.vue')

const monte = (variant) => monta(SearchDetailTable, { row: { soggetto_id: 'u' }, variant }, {
  global: { stubs: { DetailActions: true } },
})

describe('SearchDetailTable — l\'azienda del fornitore', () => {
  it('1. due aziende: due righe, ciascuna con la sua', () => {
    righe.value = [
      { fornitore_id: 1, codice: 'F-1', attivo: true, emittente_ragione_sociale: 'Alfa srl' },
      { fornitore_id: 2, codice: 'F-2', attivo: true, emittente_ragione_sociale: 'Beta srl' },
    ]
    const w = monte('fornitore')
    expect(w.text()).toContain('search.detail_company')
    const testi = w.findAll('tbody tr').map((r) => r.text())
    expect(testi).toHaveLength(2)
    expect(testi[0]).toContain('Alfa srl')
    expect(testi[1]).toContain('Beta srl')
  })

  it('2. cliente e generico: nessuna colonna', () => {
    righe.value = [{ codice: 'X' }]
    for (const v of ['cliente', 'generic']) {
      expect(monte(v).text()).not.toContain('search.detail_company')
    }
  })
})
