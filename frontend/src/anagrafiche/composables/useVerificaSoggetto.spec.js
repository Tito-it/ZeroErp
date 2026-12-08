// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il gesto «Verifica» del soggetto (punto 7 di
//        brief-db-accessi-area-clienti, 2026-12-08): si mostra a chi ha `TUTTO`
//        sul cliente, chiede conferma, chiama il verbo solo all'accetto e
//        avvisa il chiamante solo dopo la risposta buona.
// Note: finti l'auth, la conferma (si cattura l'`onAccept`), l'handler e l'API.
//
// Indice test:
//  1. livello TUTTO sul cliente: il gesto si vede; LETTURA o BLOCCATO no
//  2. la conferma: il verbo parte solo all'accetto, poi `onVerificato`
//  3. il verbo rifiuta (handler -> null): `onVerificato` non parte
//  4. il messaggio della proposta sostituisce quello di default
// ------------------------------------------------------------

import { describe, it, expect, vi, beforeEach } from 'vitest'

const stato = vi.hoisted(() => ({ readonly: false, blocked: false, esito: { verificato: true } }))
const confirmAction = vi.hoisted(() => vi.fn())
const verificaSoggetto = vi.hoisted(() => vi.fn(async () => ({})))

vi.mock('vue-i18n', () => ({ useI18n: () => ({ t: (k) => k }) }))
vi.mock('../../stores/auth', () => ({
  useAuthStore: () => ({
    isObjectReadonly: (area, model) => area === 'anagrafiche' && model === 'cliente' && stato.readonly,
    isObjectBlocked: (area, model) => area === 'anagrafiche' && model === 'cliente' && stato.blocked,
  }),
}))
vi.mock('../../core/composables/useApiHandler', async () => {
  const { ref } = await import('vue')
  return {
    useApiHandler: () => ({
      loading: ref(false),
      execute: vi.fn(async (fn) => { await fn(); return stato.esito }),
    }),
  }
})
vi.mock('../../core/composables/useConfirmAction', () => ({
  useConfirmAction: () => ({ confirmAction }),
}))
vi.mock('../api/anagrafiche', () => ({ verificaSoggetto }))

const { useVerificaSoggetto } = await import('./useVerificaSoggetto')

beforeEach(() => {
  stato.readonly = false
  stato.blocked = false
  stato.esito = { verificato: true }
  confirmAction.mockClear()
  verificaSoggetto.mockClear()
})

describe('useVerificaSoggetto', () => {
  it('1. il gesto si vede solo col livello TUTTO sul cliente', () => {
    expect(useVerificaSoggetto().puoVerificare.value).toBe(true)
    stato.readonly = true
    expect(useVerificaSoggetto().puoVerificare.value).toBe(false)
    stato.readonly = false
    stato.blocked = true
    expect(useVerificaSoggetto().puoVerificare.value).toBe(false)
  })

  it('2. il verbo parte solo all\'accetto, poi onVerificato', async () => {
    const onVerificato = vi.fn()
    useVerificaSoggetto().chiediVerifica('sog-1', { onVerificato })
    expect(verificaSoggetto).not.toHaveBeenCalled()
    const { header, message, onAccept } = confirmAction.mock.calls[0][0]
    expect(header).toBe('anagrafiche.soggetti.verifica')
    expect(message).toBe('anagrafiche.soggetti.verifica_conferma')
    await onAccept()
    expect(verificaSoggetto).toHaveBeenCalledWith('sog-1')
    expect(onVerificato).toHaveBeenCalledWith({ verificato: true })
  })

  it('3. il verbo rifiuta: onVerificato non parte', async () => {
    stato.esito = null
    const onVerificato = vi.fn()
    useVerificaSoggetto().chiediVerifica('sog-1', { onVerificato })
    await confirmAction.mock.calls[0][0].onAccept()
    expect(onVerificato).not.toHaveBeenCalled()
  })

  it('4. la proposta porta il suo messaggio', () => {
    useVerificaSoggetto().chiediVerifica('sog-1', { messaggio: 'proposta' })
    expect(confirmAction.mock.calls[0][0].message).toBe('proposta')
  })
})
