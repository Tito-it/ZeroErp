// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: «Nuovo» nel pannello delle tabelle di configurazione segue
//        `ammette_righe_nuove` della lista (brief-db-revisione-magazzino
//        §15.6): dove le righe arrivano col programma il gesto non c'e'.
// Note: si monta il pannello vero, con la barra delle azioni vera; sono finti
//       le API, la tabella e il drawer del record.
//
// Indice test:
//  1. la tabella che le ammette mostra «Nuovo»; l'altra no, anche tornando indietro
// ------------------------------------------------------------

import { describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'

const risposta = (data) => ({ data: { data } })
vi.mock('../api/configTables', () => ({
  listConfigTables: vi.fn(async () => risposta({
    results: [
      { rel: 'config.aspetti_beni', schema: 'config', ammette_righe_nuove: true },
      { rel: 'magazzino.causali', schema: 'magazzino', ammette_righe_nuove: false },
    ],
  })),
  getConfigTableMetadata: vi.fn(async () => risposta({ columns: [] })),
  listConfigRecords: vi.fn(async () => risposta({ results: [], count: 0 })),
}))

const { monta } = await import('../../../test/montaggio')
const { default: ConfigTablePanel } = await import('./ConfigTablePanel.vue')
const { default: PageActionsBar } = await import('./PageActionsBar.vue')

describe('ConfigTablePanel — «Nuovo»', () => {
  it('1. segue `ammette_righe_nuove` della tabella scelta', async () => {
    const w = monta(ConfigTablePanel, {}, {
      global: { stubs: { DataTable: true, Column: true, GenericConfigDrawer: true, FiltriLista: true } },
    })
    await flushPromises()
    const scegli = async (tabella) => {
      const voce = w.findAll('.config-panel-item').find((v) => v.text().includes(tabella))
      await voce.trigger('click')
      await flushPromises()
      return w.findComponent(PageActionsBar).html().includes('common.new')
    }
    expect(await scegli('aspetti_beni')).toBe(true)
    expect(await scegli('magazzino.causali')).toBe(false)
    expect(await scegli('aspetti_beni')).toBe(true)
  })
})
