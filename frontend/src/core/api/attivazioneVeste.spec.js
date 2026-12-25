// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Il corpo della conferma delle porte dei link con password
//        (`corpoPassword`, regola del 2, 2026-12-08): le vesti e l'iscrizione
//        da se' mandano la password con gli stessi nomi, e senza password
//        (il flusso con un clic) non mandano i campi.
//
// Indice test:
//   1) con la password: i due campi coi nomi del BE
//   2) senza password: nessun campo
//   3) ⭐ le porte delle vesti e quella dell'iscrizione mandano la stessa password
//   4) ⛔ la verifica di ogni porta manda il token nel corpo, mai nel percorso
// ------------------------------------------------------------

import { describe, it, expect, vi, beforeEach } from 'vitest'

const apiPost = vi.fn()
vi.mock('../api', () => ({ default: { post: (...a) => apiPost(...a), get: vi.fn() } }))

const { corpoPassword, PORTE_ATTIVAZIONE } = await import('./attivazioneVeste')
const { validaTokenResetPassword } = await import('./password')
const { PORTA_ISCRIZIONE } = await import('../../anagrafiche/api/iscrizione')

const PASSWORD = { newPassword: 'Segreta-1', newPasswordConfirm: 'Segreta-1' }

describe('corpoPassword', () => {
  beforeEach(() => { apiPost.mockReset() })

  it('1) con la password: i due campi coi nomi del BE', () => {
    expect(corpoPassword(PASSWORD)).toEqual({ new_password: 'Segreta-1', new_password_confirm: 'Segreta-1' })
  })

  it('2) senza password: nessun campo', () => {
    expect(corpoPassword({ newPassword: '', newPasswordConfirm: '' })).toEqual({})
    expect(corpoPassword()).toEqual({})
  })

  it('3) le porte delle vesti e quella dell\'iscrizione mandano la stessa password', async () => {
    await PORTE_ATTIVAZIONE.PORTALE.conferma('tok', PASSWORD)
    await PORTA_ISCRIZIONE.conferma('tok', PASSWORD)
    await PORTA_ISCRIZIONE.conferma('tok', { newPassword: '' })
    expect(apiPost.mock.calls).toEqual([
      ['/portale/attivazione/conferma/', { token: 'tok', new_password: 'Segreta-1', new_password_confirm: 'Segreta-1' }],
      ['/auth/iscrizione/conferma/', { token: 'tok', new_password: 'Segreta-1', new_password_confirm: 'Segreta-1' }],
      ['/auth/iscrizione/conferma/', { token: 'tok' }],
    ])
  })

  it('4) la verifica di ogni porta manda il token nel corpo, mai nel percorso', async () => {
    for (const porta of [...Object.values(PORTE_ATTIVAZIONE), PORTA_ISCRIZIONE]) await porta.valida('tok')
    await validaTokenResetPassword('tok')
    expect(apiPost.mock.calls).toEqual([
      ['/auth/attivazione-validate/', { token: 'tok' }],
      ['/portale/attivazione/validate/', { token: 'tok' }],
      ['/shop/attivazione/validate/', { token: 'tok' }],
      ['/auth/iscrizione/link/', { token: 'tok' }],
      ['/auth/password-reset-validate/', { token: 'tok' }],
    ])
  })
})
