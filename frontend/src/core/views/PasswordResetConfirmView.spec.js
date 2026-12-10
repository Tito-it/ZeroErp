// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: L'apertura di un link di reset della password: il form, il link che
//        non vale, e il 429 o un guasto, che del link non dicono niente.
// Note: si monta la vista vera; e' finta solo l'API.
//
// Indice test:
//   1) link buono → il form
//   2) link che non vale → la frase, e la strada per chiederne uno nuovo
//   3) 429 → «troppe richieste», senza invito a chiedere un link nuovo
//   4) rete o guasto del server → «non verificato», idem
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'

const validaTokenResetPassword = vi.fn()
vi.mock('../api/password', () => ({
  validaTokenResetPassword: (...a) => validaTokenResetPassword(...a),
  confermaResetPassword: vi.fn(),
}))
vi.mock('vue-router', () => ({
  useRoute: () => ({ params: { token: 'tok' } }),
  useRouter: () => ({ push: vi.fn() }),
}))

const { monta } = await import('../../../test/montaggio')
const { default: PasswordResetConfirmView } = await import('./PasswordResetConfirmView.vue')

const apri = async () => {
  const w = monta(PasswordResetConfirmView, {}, { global: { stubs: { RouterLink: true } } })
  await flushPromises()
  return w
}
const versoNuovoLink = (w) => w.find('router-link-stub[to="/password-reset"]').exists()

describe('reset password: apertura del link', () => {
  // Con le graffe: una funzione resa da `beforeEach` vitest la chiama a fine test.
  beforeEach(() => {
    validaTokenResetPassword.mockReset()
  })

  it('1) link buono → il form', async () => {
    validaTokenResetPassword.mockResolvedValue({ data: { data: { valid: true } } })
    const w = await apri()
    expect(validaTokenResetPassword).toHaveBeenCalledWith('tok')
    expect(w.find('form').exists()).toBe(true)
  })

  it('2) link che non vale → la frase e un link nuovo da chiedere', async () => {
    validaTokenResetPassword.mockResolvedValue({ data: { data: { valid: false } } })
    const w = await apri()
    expect(w.find('.login-error').text()).toBe('auth.reset_token_invalid')
    expect(versoNuovoLink(w)).toBe(true)
    expect(w.find('form').exists()).toBe(false)
  })

  it('3) 429 → troppe richieste, non link non valido', async () => {
    validaTokenResetPassword.mockRejectedValue({ response: { status: 429 } })
    const w = await apri()
    expect(w.find('.login-error').text()).toBe('auth.link_too_many_requests')
    expect(versoNuovoLink(w)).toBe(false)
    expect(w.find('form').exists()).toBe(false)
  })

  it.each([
    ['nessuna risposta', new Error('Network Error')],
    ['500', { response: { status: 500 } }],
  ])('4) %s → non verificato, non link non valido', async (_, guasto) => {
    validaTokenResetPassword.mockRejectedValue(guasto)
    const w = await apri()
    expect(w.find('.login-error').text()).toBe('auth.link_check_failed')
    expect(versoNuovoLink(w)).toBe(false)
    expect(w.find('form').exists()).toBe(false)
  })
})
