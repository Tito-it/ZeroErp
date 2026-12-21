// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: vedere un file senza scaricarlo (`AnteprimaFileDialog` col vero
//        `AnteprimaFile`). Finti: il guscio `AppDialog` e gli object URL, che
//        jsdom non ha.
//
// Indice test:
//  1. legge il PDF, lo mostra, e «Scarica» usa il file gia' letto
//  2. un'immagine e un testo hanno il loro riquadro
//  3. la lettura rifiutata si dice nel dialog, col messaggio del backend
//  4. il file chiuso prima della risposta non compare sotto quello dopo
//  5. il browser che non disegna i PDF lo dice
//  6. chiuso, l'object URL si rilascia
// ------------------------------------------------------------
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'

const downloadBlob = vi.hoisted(() => vi.fn())
vi.mock('../utils/download', () => ({ downloadBlob }))

const { monta } = await import('../../../test/montaggio')
const { default: AnteprimaFileDialog } = await import('./AnteprimaFileDialog.vue')

const Guscio = defineComponent({
  props: { visible: Boolean, header: { type: String, default: '' } },
  setup: (props, { slots }) => () => (props.visible
    ? h('div', [h('h1', props.header), slots.default?.(), slots.footer?.({ chiudi: () => {} })])
    : null),
})
const pdf = new Blob(['%PDF'], { type: 'application/pdf' })

function apri(file) {
  return monta(AnteprimaFileDialog, { file }, { global: { stubs: { AppDialog: Guscio } } })
}

describe('AnteprimaFileDialog', () => {
  beforeEach(() => {
    downloadBlob.mockReset()
    URL.createObjectURL = vi.fn(() => 'blob:finto')
    URL.revokeObjectURL = vi.fn()
  })
  afterEach(() => { delete navigator.pdfViewerEnabled })

  it('1. mostra il PDF, e «Scarica» non lo rilegge', async () => {
    const carica = vi.fn(async () => ({ blob: pdf, fileName: 'P-1.pdf' }))
    const w = apri({ nome: 'x', carica })
    await flushPromises()
    expect(w.find('iframe').attributes('src')).toBe('blob:finto')
    expect(w.find('h1').text()).toBe('P-1.pdf')
    await w.findAll('button').find((b) => b.text().includes('anteprima_file.scarica')).trigger('click')
    expect(downloadBlob).toHaveBeenCalledWith(pdf, 'P-1.pdf')
    expect(carica).toHaveBeenCalledTimes(1)
  })

  it('2. immagine e testo', async () => {
    const w = apri({ nome: 'a.png', carica: async () => new Blob(['x'], { type: 'image/png' }) })
    await flushPromises()
    expect(w.find('img').exists()).toBe(true)
    await w.setProps({ file: { nome: 'a.txt', carica: async () => new Blob(['ciao <b>'], { type: 'text/plain' }) } })
    await vi.waitFor(() => expect(w.find('pre').text()).toBe('ciao <b>'))
  })

  it('3. il rifiuto si dice, e non c\'e\' niente da scaricare', async () => {
    const corpo = new Blob([JSON.stringify({ error: { message: 'file mancante' } })])
    const w = apri({ nome: 'a.pdf', carica: () => Promise.reject({ response: { data: corpo } }) })
    await vi.waitFor(() => expect(w.text()).toContain('file mancante'))
    expect(w.find('iframe').exists()).toBe(false)
    expect(w.findAll('button').find((b) => b.text().includes('anteprima_file.scarica')).attributes('disabled')).toBeDefined()
  })

  it('4. una risposta tardiva non e\' del file dopo', async () => {
    let tardi
    const w = apri({ nome: 'primo.pdf', carica: () => new Promise((r) => { tardi = r }) })
    await w.setProps({ file: null })
    await w.setProps({ file: { nome: 'secondo.pdf', carica: async () => pdf } })
    tardi({ blob: pdf, fileName: 'primo.pdf' })
    await flushPromises()
    expect(w.find('h1').text()).toBe('secondo.pdf')
  })

  it('5. senza visualizzatore PDF: lo dice', async () => {
    Object.defineProperty(navigator, 'pdfViewerEnabled', { value: false, configurable: true })
    const w = apri({ nome: 'a.pdf', carica: async () => pdf })
    await flushPromises()
    expect(w.find('iframe').exists()).toBe(false)
    expect(w.text()).toContain('core.anteprima_file.pdf_non_disegnabile')
  })

  it('6. chiuso, l\'object URL si rilascia', async () => {
    const w = apri({ nome: 'a.pdf', carica: async () => pdf })
    await flushPromises()
    await w.setProps({ file: null })
    await flushPromises()
    expect(URL.revokeObjectURL).toHaveBeenCalledWith('blob:finto')
  })
})
