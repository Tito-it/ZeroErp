// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la RIAPERTURA IN MODIFICA del `ContrattoDrawer` dopo la creazione.
//        La creazione emette `saved` senza chiudere, e il padre
//        (`useDrawerSavedListRefresh` → `editRow`) cambia `mode` e id col
//        drawer gia' visibile: il dettaglio del contratto nato va letto.
// ⛔ Fino al 2026-12-01 il drawer guardava il solo `visible`: restava il form
//    della creazione, senza dettaglio (stesso difetto di `ClienteDrawer`,
//    trovato da Tid al collaudo del cliente).
// Note: si monta il drawer vero, figli compresi; finti lo store e i lettori
//       dei default, che vanno in rete.
//
// Indice test:
//  1. aperto in creazione, il padre lo porta in modifica sul contratto nato:
//     il dettaglio si legge, una volta, per quell'id
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { ref } from 'vue'
import { flushPromises } from '@vue/test-utils'

const fetchDetail = vi.fn()
vi.mock('../stores/contratti', () => ({
  useContrattiStore: () => ({
    fetchDetail: (...a) => fetchDetail(...a), create: vi.fn(), update: vi.fn(),
  }),
}))
vi.mock('../../core/composables/useParameterDefaults', () => ({
  useParameterDefaults: () => ({ defaults: ref({}), load: () => Promise.resolve() }),
}))
vi.mock('../../core/composables/useUtilityDefaultId', () => ({
  useUtilityDefaultId: () => ({ id: ref(null), load: () => Promise.resolve() }),
}))
vi.mock('../api/formDefaults', async (originale) => ({
  ...(await originale()),
  getContrattoFormDefaults: () => Promise.resolve({ data: { data: {} } }),
}))
vi.mock('vue-router', () => ({
  useRoute: () => ({ path: '/vendite/contratti', query: {}, fullPath: '/vendite/contratti' }),
  useRouter: () => ({ push: vi.fn() }),
}))

const { monta } = await import('../../../test/montaggio')
const { default: ContrattoDrawer } = await import('./ContrattoDrawer.vue')

describe('ContrattoDrawer — dopo la creazione, la modifica', () => {
  beforeEach(() => fetchDetail.mockReset().mockResolvedValue({ id: 77 }))

  it('1. il padre lo porta in modifica sul contratto nato: il dettaglio si legge', async () => {
    const w = monta(ContrattoDrawer, { visible: false, mode: 'create' })
    await w.setProps({ visible: true })
    await flushPromises()
    expect(fetchDetail).not.toHaveBeenCalled()
    await w.setProps({ mode: 'edit', contrattoId: 77 })
    await flushPromises()
    expect(fetchDetail).toHaveBeenCalledTimes(1)
    expect(fetchDetail).toHaveBeenCalledWith(77)
  })
})
