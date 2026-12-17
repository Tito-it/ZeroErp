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
//  2. la tabella del solo SUPER_ADMIN: gli altri senza «Nuovo» e col motivo al drawer
// ------------------------------------------------------------

import { describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

const risposta = (data) => ({ data: { data } })
vi.mock('../api/configTables', () => ({
  listConfigTables: vi.fn(async () => risposta({
    results: [
      { rel: 'config.aspetti_beni', schema: 'config', ammette_righe_nuove: true },
      { rel: 'magazzino.causali', schema: 'magazzino', ammette_righe_nuove: false },
      { rel: 'pagamenti.centri_riscossione', schema: 'pagamenti', ammette_righe_nuove: true, solo_super_admin: true },
    ],
  })),
  getConfigTableMetadata: vi.fn(async () => risposta({ columns: [] })),
  listConfigRecords: vi.fn(async () => risposta({ results: [], count: 0 })),
}))

const { monta } = await import('../../../test/montaggio')
const { default: ConfigTablePanel } = await import('./ConfigTablePanel.vue')
const { default: PageActionsBar } = await import('./PageActionsBar.vue')
const { default: GenericConfigDrawer } = await import('./GenericConfigDrawer.vue')
const { useAuthStore } = await import('../../stores/auth')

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

  it.each([[true], [false]])('2. la tabella del solo SUPER_ADMIN, per chi lo e\' = %s', async (superAdmin) => {
    setActivePinia(createPinia())
    useAuthStore().user = { is_super_admin: superAdmin }
    const w = monta(ConfigTablePanel, {}, {
      global: { stubs: { DataTable: true, Column: true, GenericConfigDrawer: true, FiltriLista: true } },
    })
    await flushPromises()
    const scegli = async (tabella) => {
      await w.findAll('.config-panel-item').find((v) => v.text().includes(tabella)).trigger('click')
      await flushPromises()
    }
    const motivo = () => w.findComponent(GenericConfigDrawer).props('motivoSolaLettura')
    await scegli('centri_riscossione')
    expect(w.findComponent(PageActionsBar).html().includes('common.new')).toBe(superAdmin)
    expect(motivo()).toBe(superAdmin ? '' : 'config_panel.solo_super_admin')
    await scegli('aspetti_beni')
    expect(motivo()).toBe('')
  })
})
