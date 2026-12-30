// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il dialog che si scarica alla prima apertura: quando si carica, come si
//        apre, e che cosa succede se il file non arriva.
//
// Indice test:
//  1) chiuso non carica niente; alla prima apertura carica, monta chiuso e apre
//  2) alla riapertura non ricarica, e il dialog e' lo stesso
//  3) attributi e chiusura passano fra chiamante e dialog
//  4) file non caricato: avviso, stato richiuso, e il clic dopo riprova
//  5) richiuso durante l'attesa: non si apre, e un errore non dice niente
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'
import { h, watch } from 'vue'
import { monta } from '../../../test/montaggio'

const errore = vi.fn()
vi.mock('../composables/useNotify', () => ({ useNotify: () => ({ error: errore }) }))

const { default: Dialog } = await import('./DialogAllaPrimaApertura.vue')

const passaggi = []
const Finto = {
  props: ['visible', 'evento'],
  emits: ['update:visible'],
  setup(p) {
    watch(() => p.visible, v => passaggi.push(v))
    return () => h('div')
  },
}

beforeEach(() => {
  errore.mockReset()
  passaggi.length = 0
  vi.spyOn(console, 'error').mockImplementation(() => {})
})

describe('DialogAllaPrimaApertura', () => {
  it('1) carica alla prima apertura, e il dialog vede il passaggio ad aperto', async () => {
    const carica = vi.fn(async () => ({ default: Finto }))
    const w = monta(Dialog, { visible: false, carica })
    await flushPromises()
    expect(carica).not.toHaveBeenCalled()
    await w.setProps({ visible: true })
    await flushPromises()
    expect(carica).toHaveBeenCalledTimes(1)
    expect(w.findComponent(Finto).props('visible')).toBe(true)
    expect(passaggi).toEqual([true])
  })

  it('2) alla riapertura non ricarica', async () => {
    const carica = vi.fn(async () => ({ default: Finto }))
    const w = monta(Dialog, { visible: true, carica })
    await flushPromises()
    const primo = w.findComponent(Finto).vm
    await w.setProps({ visible: false })
    await w.setProps({ visible: true })
    await flushPromises()
    expect(carica).toHaveBeenCalledTimes(1)
    expect(w.findComponent(Finto).vm).toBe(primo)
    expect(passaggi).toEqual([true, false, true])
  })

  it('3) attributi e chiusura passano', async () => {
    const evento = { titolo: 'X' }
    const w = monta(Dialog, { visible: true, carica: async () => ({ default: Finto }), evento })
    await flushPromises()
    expect(w.findComponent(Finto).props('evento')).toEqual(evento)
    w.findComponent(Finto).vm.$emit('update:visible', false)
    expect(w.emitted('update:visible')).toEqual([[false]])
  })

  it('4) file non caricato: lo dice, richiude, e il clic dopo riprova', async () => {
    const carica = vi.fn().mockRejectedValueOnce(new Error('chunk')).mockResolvedValue({ default: Finto })
    const w = monta(Dialog, { visible: true, carica })
    await flushPromises()
    expect(errore).toHaveBeenCalledWith('core.dialog_alla_prima_apertura.caricamento_fallito')
    expect(w.emitted('update:visible')).toEqual([[false]])
    await w.setProps({ visible: false })
    await w.setProps({ visible: true })
    await flushPromises()
    expect(w.findComponent(Finto).props('visible')).toBe(true)
  })

  it('5) richiuso durante l’attesa non si apre, e un errore tace', async () => {
    let arriva
    const w = monta(Dialog, { visible: true, carica: () => new Promise((r) => { arriva = r }) })
    await w.setProps({ visible: false })
    arriva({ default: Finto })
    await flushPromises()
    expect(w.findComponent(Finto).props('visible')).toBe(false)

    let rifiuta
    const w2 = monta(Dialog, { visible: true, carica: () => new Promise((_, r) => { rifiuta = r }) })
    await w2.setProps({ visible: false })
    rifiuta(new Error('chunk'))
    await flushPromises()
    expect(errore).not.toHaveBeenCalled()
  })
})
