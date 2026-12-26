// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: l'anteprima dentro la dialog di emissione (`DocumentoEmissioneDialog`).
// Note: finti il guscio `AppDialog`, lo store dei documenti e il riquadro che
//       disegna il file (ha il suo spec, `AnteprimaFileDialog.spec.js`).
//
// Indice test:
//  1. il rifiuto dell'anteprima dice il messaggio del backend. ⚠️ La rotta e'
//     `responseType: 'blob'`: anche il corpo dell'errore e' un Blob
//  2. senza un messaggio leggibile resta la frase della dialog
//  3. l'errore di un'apertura gia' chiusa e riaperta non copre l'anteprima nuova
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'

const anteprima = vi.hoisted(() => vi.fn())
vi.mock('../stores/documentiPerSorgente', () => ({
  useDocumentiPerSorgenteStore: () => ({ setSorgente: vi.fn(), anteprima }),
}))

const { monta } = await import('../../../test/montaggio')
const { default: DocumentoEmissioneDialog } = await import('./DocumentoEmissioneDialog.vue')

const Guscio = defineComponent({
  props: { visible: Boolean },
  setup: (props, { slots }) => () => (props.visible ? h('div', slots.default?.()) : null),
})
const Riquadro = defineComponent({
  name: 'RiquadroFinto', props: ['blob'], render: () => null,
})

async function apri() {
  const w = monta(DocumentoEmissioneDialog, {
    visible: false, sorgenteCode: 'PREVENTIVO', sorgenteId: 5, header: 'h', confirmLabel: 'c',
  }, {
    global: { stubs: { AppDialog: Guscio, AnteprimaFile: Riquadro, AnteprimaFileDialog: true } },
  })
  await w.setProps({ visible: true })
  return w
}
const rifiuto = (corpo) => ({ response: { data: new Blob([corpo]) } })

describe('DocumentoEmissioneDialog — l\'anteprima', () => {
  beforeEach(() => { anteprima.mockReset() })

  it('1. il rifiuto si dice col messaggio del backend', async () => {
    anteprima.mockRejectedValue(rifiuto(JSON.stringify({ error: { message: 'manca il template' } })))
    const w = await apri()
    await vi.waitFor(() => expect(w.text()).toContain('manca il template'))
  })

  it('2. senza messaggio leggibile, la frase della dialog', async () => {
    anteprima.mockRejectedValue(rifiuto('<html>502</html>'))
    const w = await apri()
    await vi.waitFor(() => expect(w.text()).toContain('documenti.emissione.anteprima_errore'))
  })

  it('3. l\'errore di prima non copre l\'anteprima di dopo', async () => {
    let rifiuta
    anteprima.mockReturnValueOnce(new Promise((_, no) => { rifiuta = no }))
    const w = await apri()
    await w.setProps({ visible: false })
    const blob = new Blob(['%PDF'], { type: 'application/pdf' })
    anteprima.mockResolvedValueOnce({ blob })
    await w.setProps({ visible: true })
    rifiuta(rifiuto(JSON.stringify({ error: { message: 'vecchio' } })))
    await flushPromises()
    await new Promise((r) => setTimeout(r, 20))
    expect(w.text()).not.toContain('vecchio')
    expect(w.findComponent(Riquadro).props('blob')).toStrictEqual(blob)
  })
})
