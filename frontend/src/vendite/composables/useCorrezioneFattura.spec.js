// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: le due azioni della correzione di una fattura numerata
//        (`useCorrezioneFattura`): quale si vede, quando e' spenta, che cosa
//        parte e che cosa succede a un rifiuto.
// Note: finti il client API, le notifiche e la conferma.
//
// Indice test:
//  1. si puo' correggere: «Correggi» acceso, col permesso dichiarato
//  2. un motivo la spegne, con la frase e i suoi valori
//  3. in correzione c'e' solo «Chiudi correzione»
//  4. apri: parte il motivo con la chiave del gesto, e chi ospita rilegge
//  5. apri rifiutata sul campo: il dialog resta aperto e niente si rilegge
//  6. apri rifiutata per altro: il dialog si chiude e si rilegge
//  7. chiudi: passa dalla conferma, e il plafond scoperto si dice
//  8. chiudi rifiutata: nessun esito positivo, e si rilegge
//  9. un dettaglio senza `correzione` non ha azioni
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'
import { defineComponent, h, ref } from 'vue'

const api = vi.hoisted(() => ({ apriCorrezione: vi.fn(), chiudiCorrezione: vi.fn() }))
const notify = vi.hoisted(() => ({
  success: vi.fn(), info: vi.fn(), warn: vi.fn(), error: vi.fn(),
  systemError: vi.fn(), errorConAzioni: vi.fn(),
}))
const conferma = vi.hoisted(() => ({ confirmAction: vi.fn() }))
vi.mock('../api/fatture', () => api)
vi.mock('../../core/composables/useNotify', () => ({ useNotify: () => notify }))
vi.mock('../../core/composables/useConfirmAction', () => ({ useConfirmAction: () => conferma }))

const { monta } = await import('../../../test/montaggio')
const { useCorrezioneFattura } = await import('./useCorrezioneFattura')

const MOTIVO = {
  codice: 'E_CORREZIONE_STATO_NON_AMMESSO', reason: 'STATO_NON_AMMESSO',
  reason_key: 'vendite.fatture.correzione_reason.stato_non_ammesso', valori: ['12', 'Registrata'],
}
const rifiuto = (error) => Promise.reject({ response: { status: 409, data: { error } } })

function usa(correzione) {
  const onCambiata = vi.fn()
  let c
  monta(defineComponent({
    setup() {
      c = useCorrezioneFattura({
        dettaglio: ref(correzione === undefined ? {} : { correzione }), getId: () => 7, onCambiata,
      })
      return () => h('div')
    },
  }), {})
  return { c, onCambiata, azione: () => c.azioni.value[0] }
}

const LIBERA = { aperta: null, motivi: [] }
const APERTA = { aperta: { id: 3 }, motivi: [{ reason: 'CORREZIONE_GIA_APERTA' }] }

describe('useCorrezioneFattura', () => {
  beforeEach(() => vi.clearAllMocks())

  it('1. si puo\' correggere', () => {
    const { azione } = usa(LIBERA)
    expect(azione()).toMatchObject({
      key: 'correggi', disabled: false, action: 'correggi_fattura_numerata', hideWhenReadonly: true,
    })
  })

  it('2. un motivo la spegne, con la sua frase', () => {
    const { azione } = usa({ aperta: null, motivi: [MOTIVO] })
    expect(azione().disabled).toBe(true)
    expect(azione().tooltip).toBeTruthy()
  })

  it('3. in correzione c\'e\' solo la chiusura', () => {
    const { c } = usa(APERTA)
    expect(c.azioni.value.map((a) => a.key)).toEqual(['chiudi_correzione'])
    expect(c.azioni.value[0].disabled).toBe(false)
  })

  it('4. apri manda il motivo con la chiave del gesto', async () => {
    api.apriCorrezione.mockResolvedValue({ data: { data: { correzione_id: 3 } } })
    const { c, onCambiata, azione } = usa(LIBERA)
    azione().command()
    expect(c.motivoVisibile.value).toBe(true)
    await c.apri('prezzo sbagliato')
    expect(api.apriCorrezione).toHaveBeenCalledWith(
      7, { motivo: 'prezzo sbagliato' },
      { headers: { 'Idempotency-Key': expect.any(String) } },
    )
    expect(c.motivoVisibile.value).toBe(false)
    expect(onCambiata).toHaveBeenCalledWith(7)
  })

  it('5. rifiuto sul campo: il dialog resta', async () => {
    api.apriCorrezione.mockImplementation(() => rifiuto({
      code: 'E_CORREZIONE_MOTIVO_OBBLIGATORIO', message: 'x', fields: ['motivo'],
    }))
    const { c, onCambiata, azione } = usa(LIBERA)
    azione().command()
    await c.apri('  ')
    expect(c.motivoVisibile.value).toBe(true)
    expect(onCambiata).not.toHaveBeenCalled()
  })

  it('6. rifiuto per altro: si chiude e si rilegge', async () => {
    api.apriCorrezione.mockImplementation(() => rifiuto({ code: 'E_CORREZIONE_GIA_APERTA', message: 'x' }))
    const { c, onCambiata, azione } = usa(LIBERA)
    azione().command()
    await c.apri('prezzo')
    expect(c.motivoVisibile.value).toBe(false)
    expect(onCambiata).toHaveBeenCalledWith(7)
  })

  it('7. chiudi passa dalla conferma e dice il plafond scoperto', async () => {
    api.chiudiCorrezione.mockResolvedValue({ data: { data: { righe_scoperte: 2 } } })
    const { onCambiata, azione } = usa(APERTA)
    azione().command()
    expect(api.chiudiCorrezione).not.toHaveBeenCalled()
    await conferma.confirmAction.mock.calls[0][0].onAccept()
    await flushPromises()
    expect(api.chiudiCorrezione).toHaveBeenCalledWith(
      7, { headers: { 'Idempotency-Key': expect.any(String) } })
    expect(notify.success).toHaveBeenCalledOnce()
    expect(notify.warn).toHaveBeenCalledOnce()
    expect(onCambiata).toHaveBeenCalledWith(7)
  })

  it('8. chiudi rifiutata: nessun esito positivo, e si rilegge', async () => {
    api.chiudiCorrezione.mockImplementation(() => rifiuto({ code: 'E_CORREZIONE_TESTATA_DIVERSA', message: 'x' }))
    const { onCambiata, azione } = usa(APERTA)
    azione().command()
    await conferma.confirmAction.mock.calls[0][0].onAccept()
    expect(notify.success).not.toHaveBeenCalled()
    expect(onCambiata).toHaveBeenCalledWith(7)
  })

  it('9. senza `correzione` nessuna azione', () => {
    expect(usa(undefined).c.azioni.value).toEqual([])
  })
})
