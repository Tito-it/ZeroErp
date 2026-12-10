// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Le note di UNA riga nello store delle note di vendita (§7 riga 3 di
//        brief-db-righe-documento-posizione-descrizione-note, 2026-12-09):
//        `rigaFiltro` va sul filo come `target_riga_id`; non e' un filtro
//        della lista, quindi il `reset()` del cambio di padre non lo tocca;
//        a `null` la lista torna a tutte le note del documento. Le note del
//        catalogo non lo conoscono.
// Note: ⚠️ Si finge l'API (`listNotePerPercorso`); lo store e' vero.
//
// Indice test:
//  1) con la riga: `target_riga_id` sul filo, e sopravvive al reset
//  2) senza riga: nessun `target_riga_id`
//  3) le note del catalogo non hanno `rigaFiltro`
// ------------------------------------------------------------
import { describe, it, expect, vi, beforeEach } from 'vitest'
import { effectScope } from 'vue'
import { createPinia, setActivePinia } from 'pinia'

const listNotePerPercorso = vi.fn(async () => ({ data: { data: { results: [], count: 0 } } }))
vi.mock('../api/notes', () => ({ listNotePerPercorso: (...a) => listNotePerPercorso(...a) }))

const { useNoteListaStore } = await import('./noteLista')

function storeIn(codice) {
  const scope = effectScope()
  return scope.run(() => useNoteListaStore(codice))
}

describe('noteLista — le note di una riga', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    listNotePerPercorso.mockClear()
  })

  it('1) con la riga: `target_riga_id` sul filo, e sopravvive al reset', async () => {
    const store = storeIn('vendite.note')
    store.rigaFiltro = 21
    store.reset()
    store.padreId = '/vendite/ordini/7'
    store.emittenteId = 3
    await store.fetchList()
    expect(store.rigaFiltro).toBe(21)
    const [padre, params] = listNotePerPercorso.mock.calls.at(-1)
    expect(padre).toBe('/vendite/ordini/7')
    expect(params).toMatchObject({ target_riga_id: 21, emittente_fiscale_id: 3 })
  })

  it('2) senza riga: nessun `target_riga_id`', async () => {
    const store = storeIn('vendite.note')
    store.padreId = '/vendite/ordini/7'
    store.emittenteId = 3
    await store.fetchList()
    expect(listNotePerPercorso.mock.calls.at(-1)[1]).not.toHaveProperty('target_riga_id')
  })

  it('3) le note del catalogo non hanno `rigaFiltro`', () => {
    expect('rigaFiltro' in storeIn('catalogo.note')).toBe(false)
  })
})
