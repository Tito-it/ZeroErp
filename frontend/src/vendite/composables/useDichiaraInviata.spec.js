// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: l'azione «Dichiara inviata» di una fattura (`useDichiaraInviata`):
//        quando e' spenta, che cosa parte e che cosa succede a un rifiuto.
// Note: finti il client API, le notifiche e la conferma.
//
// Indice test:
//  1. si puo' dichiarare: acceso, col permesso dichiarato
//  2. un motivo la spegne, con la frase e i suoi valori
//  3. non parte senza conferma; la conferma e' quella forte
//  4. confermata: parte con la chiave del gesto, e chi ospita rilegge
//  5. rifiutata: nessun esito positivo, e si rilegge lo stesso
//  6. un dettaglio senza `dichiara_inviata` non ha azioni
//  7. i sei motivi del database hanno un testo, in italiano e in inglese
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'
import { defineComponent, h, ref } from 'vue'

const api = vi.hoisted(() => ({ dichiaraFatturaInviata: vi.fn() }))
const notify = vi.hoisted(() => ({
  success: vi.fn(), info: vi.fn(), warn: vi.fn(), error: vi.fn(),
  systemError: vi.fn(), errorConAzioni: vi.fn(),
}))
const conferma = vi.hoisted(() => ({ confirmAction: vi.fn() }))
vi.mock('../api/fatture', () => api)
vi.mock('../../core/composables/useNotify', () => ({ useNotify: () => notify }))
vi.mock('../../core/composables/useConfirmAction', () => ({ useConfirmAction: () => conferma }))

const { monta } = await import('../../../test/montaggio')
const { useDichiaraInviata } = await import('./useDichiaraInviata')

const CHIAVE = 'vendite.fatture.dichiara_inviata_reason'
const MOTIVO = {
  codice: 'E_DICHIARA_INVIATA_INVIO_IN_CORSO', reason: 'INVIO_IN_CORSO',
  reason_key: `${CHIAVE}.invio_in_corso`, valori: ['12', 'In invio'],
}

function usa(dichiaraInviata) {
  const onCambiata = vi.fn()
  let c
  monta(defineComponent({
    setup() {
      c = useDichiaraInviata({
        dettaglio: ref(dichiaraInviata === undefined ? {} : { dichiara_inviata: dichiaraInviata }),
        getId: () => 7, onCambiata,
      })
      return () => h('div')
    },
  }), {}, { messages: { vendite: { fatture: { dichiara_inviata_reason: { invio_in_corso: 'Fattura {0}, stato {1}' } } } } })
  return { c, onCambiata, azione: () => c.azioni.value[0] }
}

describe('useDichiaraInviata', () => {
  beforeEach(() => vi.clearAllMocks())

  it('1. si puo\' dichiarare', () => {
    const { c, azione } = usa({ motivi: [] })
    expect(c.azioni.value).toHaveLength(1)
    expect(azione()).toMatchObject({
      key: 'dichiara_inviata', disabled: false, action: 'dichiara_fatture_inviate', hideWhenReadonly: true,
    })
    expect(azione().tooltip).toBeUndefined()
  })

  it('2. un motivo la spegne, con la frase e i suoi valori', () => {
    const { azione } = usa({ motivi: [MOTIVO] })
    expect(azione().disabled).toBe(true)
    expect(azione().tooltip).toBe('Fattura 12, stato In invio')
  })

  it('3. non parte senza conferma', () => {
    const { azione } = usa({ motivi: [] })
    azione().command()
    expect(api.dichiaraFatturaInviata).not.toHaveBeenCalled()
    expect(conferma.confirmAction).toHaveBeenCalledWith(expect.objectContaining({ danger: true }))
  })

  it('4. confermata: parte con la chiave del gesto, e si rilegge', async () => {
    api.dichiaraFatturaInviata.mockResolvedValueOnce({ data: { data: { fattura_id: 7, fattura_sdi_id: 3, tentativo_num: 1 } } })
    const { azione, onCambiata } = usa({ motivi: [] })
    azione().command()
    conferma.confirmAction.mock.calls[0][0].onAccept()
    await flushPromises()
    const [id, config] = api.dichiaraFatturaInviata.mock.calls[0]
    expect(id).toBe(7)
    expect(config.headers['Idempotency-Key']).toBeTruthy()
    expect(notify.success).toHaveBeenCalledTimes(1)
    expect(onCambiata).toHaveBeenCalledWith(7)
  })

  it('5. rifiutata: nessun esito positivo, e si rilegge lo stesso', async () => {
    api.dichiaraFatturaInviata.mockRejectedValueOnce({
      response: { status: 409, data: { error: { code: 'E_DICHIARA_INVIATA_GIA_INVIATA', message: 'Già inviata.' } } },
    })
    const { azione, onCambiata } = usa({ motivi: [] })
    azione().command()
    conferma.confirmAction.mock.calls[0][0].onAccept()
    await flushPromises()
    expect(notify.success).not.toHaveBeenCalled()
    expect(onCambiata).toHaveBeenCalledWith(7)
  })

  it('6. un dettaglio senza `dichiara_inviata` non ha azioni', () => {
    expect(usa(undefined).c.azioni.value).toEqual([])
  })

  it('7. i sei motivi del database hanno un testo', async () => {
    const { default: itJson } = await import('../../locales/it.json')
    const { default: enJson } = await import('../../locales/en.json')
    const motivi = [
      'fattura_non_trovata', 'fattura_senza_numero', 'fattura_in_correzione', 'fattura_gia_inviata',
      'fattura_scartata', 'invio_in_corso',
    ]
    for (const lingua of [itJson, enJson]) {
      for (const m of motivi) expect(typeof lingua.vendite.fatture.dichiara_inviata_reason[m], m).toBe('string')
      expect(typeof lingua.vendite.fatture.dichiara_inviata.conferma).toBe('string')
    }
  })
})
