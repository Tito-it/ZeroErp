// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: le aziende proposte dal drawer della categoria–listino (giro T12 di
//        brief-db-revisione-anagrafiche, D-T12-1): una categoria–listino NUOVA
//        e' una radice, e un'azienda ritirata (`ritirato`, calcolato dal DB
//        alla data operativa) non si propone; in MODIFICA il campo e' fermo e
//        deve ancora mostrare la sua azienda, anche se ritirata.
// Note: si monta il drawer vero; sono finti solo i contorni — il lookup delle
//       aziende (risponde come axios), lo store, il guscio `AppDrawer` e le
//       `LookupSelect`, che parlano col backend per conto loro.
//
// Indice test:
//   1) creazione: la ritirata non e' fra le aziende proposte
//   2) modifica: l'elenco resta intero, e la ritirata della riga c'e'
// ------------------------------------------------------------

import { describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'

const IN_USO = { soggetto_ruolo_id: 10, ragione_sociale: 'Azienda in uso', ritirato: false }
const RITIRATA = { soggetto_ruolo_id: 20, ragione_sociale: 'Azienda ritirata', ritirato: true }

vi.mock('../../core/apiCore', async (originale) => ({
  ...(await originale()),
  listEmittentiFiscali: () => Promise.resolve({ data: { data: { results: [IN_USO, RITIRATA] } } }),
}))
vi.mock('../api/categorieClientiListini', async (originale) => ({
  ...(await originale()),
  lookupCategorieListiniTipiVariazione: () => Promise.resolve({ data: { data: [] } }),
}))
const fetchDetail = vi.fn()
vi.mock('../stores/categorieClientiListini', () => ({
  useCategorieClientiListiniStore: () => ({
    fetchDetail: (...a) => fetchDetail(...a),
    create: vi.fn(),
    update: vi.fn(),
  }),
}))

const { monta } = await import('../../../test/montaggio')
const { default: Drawer } = await import('./CategoriaClienteListinoDrawer.vue')
const { default: Select } = await import('primevue/select')

const AppDrawerFinto = defineComponent({
  name: 'AppDrawerFinto',
  setup(_, { slots }) { return () => h('div', slots.default?.()) },
})
const Vuoto = defineComponent({ render: () => null })

async function apri(props) {
  const w = monta(Drawer, { visible: false, ...props }, {
    global: { stubs: { AppDrawer: AppDrawerFinto, LookupSelect: Vuoto } },
  })
  await w.setProps({ visible: true })
  await flushPromises()
  return w
}
// Il select dell'azienda: l'unico che sceglie per `soggetto_ruolo_id`.
const aziende = (w) => w.findAllComponents(Select)
  .find((s) => s.props('optionValue') === 'soggetto_ruolo_id')
  .props('options').map((o) => o.soggetto_ruolo_id)

describe('CategoriaClienteListinoDrawer — le aziende proposte (giro T12)', () => {
  it('creazione: la ritirata non e\' fra le aziende proposte', async () => {
    const w = await apri({ mode: 'create' })
    expect(aziende(w)).toEqual([IN_USO.soggetto_ruolo_id])
  })

  it('modifica: l\'elenco resta intero, e la ritirata della riga c\'e\'', async () => {
    fetchDetail.mockResolvedValue({
      categoria_cliente_id: 1, utility_id: 2, emittente_soggetto_ruolo_id: RITIRATA.soggetto_ruolo_id,
      classe_utenza_id: null, listino_id: 3, valido_dal: '2026-01-01', attivo: true,
      non_editable_fields: ['emittente_soggetto_ruolo_id'],
    })
    const w = await apri({ mode: 'edit', recordId: 7 })
    expect(aziende(w)).toEqual([IN_USO.soggetto_ruolo_id, RITIRATA.soggetto_ruolo_id])
  })
})
