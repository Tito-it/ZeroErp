// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: l'anteprima di un documento da vedere a video (`useAnteprimaDocumento`).
//
// Indice test:
//  1. la lettura fissa la SUA sorgente, anche se lo store ne ha gia' un'altra
//  2. il titolo provvisorio: quello del chiamante, o «Anteprima»
//  3. senza id non si apre niente
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'

const store = vi.hoisted(() => ({ sorgente: null, setSorgente: null, anteprima: null }))
vi.mock('../stores/documentiPerSorgente', () => ({ useDocumentiPerSorgenteStore: () => store }))
vi.mock('vue-i18n', () => ({ useI18n: () => ({ t: (k) => k }) }))

const { useAnteprimaDocumento } = await import('./useAnteprimaDocumento')

describe('useAnteprimaDocumento', () => {
  beforeEach(() => {
    store.sorgente = null
    store.setSorgente = (code, id) => { store.sorgente = `${code}/${id}` }
    store.anteprima = vi.fn(async () => store.sorgente)
  })

  it('1. legge la sorgente del clic, non quella rimasta nello store', async () => {
    const { fileDaVedere, vediAnteprima } = useAnteprimaDocumento()
    vediAnteprima('FATTURA', 7)
    store.setSorgente('PREVENTIVO', 1)
    expect(await fileDaVedere.value.carica()).toBe('FATTURA/7')
    expect(store.anteprima).toHaveBeenCalledWith({})
  })

  it('2. il titolo provvisorio', () => {
    const { fileDaVedere, vediAnteprima } = useAnteprimaDocumento()
    vediAnteprima('FATTURA', 7)
    expect(fileDaVedere.value.nome).toBe('core.anteprima_file.titolo')
    vediAnteprima('FATTURA', 7, { nome: 'Vedi bozza' })
    expect(fileDaVedere.value.nome).toBe('Vedi bozza')
  })

  it('3. senza id resta chiuso', () => {
    const { fileDaVedere, vediAnteprima } = useAnteprimaDocumento()
    vediAnteprima('FATTURA', null)
    expect(fileDaVedere.value).toBe(null)
  })
})
