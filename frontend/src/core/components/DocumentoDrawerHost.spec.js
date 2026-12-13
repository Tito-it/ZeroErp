// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: L'apertura del drawer quando il CHUNK non si carica (deploy nuovo con
//        la tab vecchia, rete caduta). Prima il `catch` taceva: il clic non
//        apriva niente, senza un messaggio, e il `visible` del genitore restava
//        true — il clic successivo sullo stesso documento non riscattava il
//        watch.
// Note: il registro e' finto (ne serve solo `load`); il toast e' spiato su
//       `useNotify`, il contorno.
//
// Indice test:
//  1) chunk che fallisce: toast d'errore e `update:visible` false al genitore
//  2) un'apertura sorpassata che fallisce non dice niente
// ------------------------------------------------------------

import { describe, it, expect, vi, beforeEach } from 'vitest'
import { flushPromises } from '@vue/test-utils'

const voci = {}
vi.mock('../drawerEntita', () => ({ drawerEntita: (tipo) => voci[tipo] ?? null }))

const errore = vi.fn()
vi.mock('../composables/useNotify', () => ({
  useNotify: () => ({ error: errore, success: vi.fn(), info: vi.fn(), warn: vi.fn() }),
}))

const { default: DocumentoDrawerHost } = await import('./DocumentoDrawerHost.vue')
const { monta } = await import('../../../test/montaggio')

beforeEach(() => {
  errore.mockReset()
  for (const k of Object.keys(voci)) delete voci[k]
  vi.spyOn(console, 'error').mockImplementation(() => {})
})

describe('DocumentoDrawerHost — il drawer che non si carica', () => {
  it('chunk che fallisce: toast e il genitore richiuso', async () => {
    voci.FATTURA = { idProp: 'fatturaId', load: () => Promise.reject(new Error('chunk')) }
    const w = monta(DocumentoDrawerHost, { visible: true, tipoCodice: 'FATTURA', docId: 7 })
    await flushPromises()
    expect(errore).toHaveBeenCalledWith('core.documento_drawer.caricamento_fallito')
    expect(w.emitted('update:visible')).toEqual([[false]])
  })

  it('un\'apertura sorpassata che fallisce non dice niente', async () => {
    let rifiuta
    voci.FATTURA = { idProp: 'fatturaId', load: () => new Promise((_, r) => { rifiuta = r }) }
    voci.CONTRATTO = { idProp: 'contrattoId', load: () => new Promise(() => {}) }
    const w = monta(DocumentoDrawerHost, { visible: true, tipoCodice: 'FATTURA', docId: 7 })
    await flushPromises()
    await w.setProps({ tipoCodice: 'CONTRATTO', docId: 8 })
    rifiuta(new Error('chunk'))
    await flushPromises()
    expect(errore).not.toHaveBeenCalled()
    expect(w.emitted('update:visible')).toBeUndefined()
  })
})
