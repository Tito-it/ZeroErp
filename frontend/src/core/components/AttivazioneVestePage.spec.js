// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la pagina pubblica dei link con password (BB `AttivazioneVestePage`)
//        sul CONTRATTO della porta (2026-12-08, regola del 2, ok Tid):
//        `valida`, `conferma`, e `esito` facoltativo. Le vesti hanno solo il
//        successo e vanno al login; l'iscrizione da se' ha tre esiti, e solo
//        la conferma completata porta al login.
// Note: porte finte; si finge il router (la pagina va al login col timer).
//
// Indice test:
//  1. link valido con password: la conferma riceve token e password
//  2. senza `esito` (le vesti): la frase di successo della sezione e il login
//  3. con `esito` che non porta al login: la frase della porta, nessun salto
//  4. conferma rifiutata col link ancora buono: l'errore, il form resta
//  5. link che non vale: la frase della sezione, nessun form
//  6. la porta dell'iscrizione: token nel corpo, l'esito dalla risposta
//  7. 429 all'apertura: «troppe richieste», non «link non valido»
//  8. 429, rete o guasto alla ri-verifica dopo una conferma rifiutata: l'errore, il form resta
//  9. rete o guasto all'apertura: «non verificato», non «link non valido»
// ------------------------------------------------------------

import { afterEach, describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'

const push = vi.fn()
vi.mock('vue-router', () => ({
  useRoute: () => ({ params: { token: 'tok123' } }),
  useRouter: () => ({ push }),
}))
vi.mock('../api', () => ({ default: { get: vi.fn(), post: vi.fn() } }))

const { monta } = await import('../../../test/montaggio')
const { default: AttivazioneVestePage } = await import('./AttivazioneVestePage.vue')
const { PORTA_ISCRIZIONE } = await import('../../anagrafiche/api/iscrizione')
const { default: api } = await import('../api')

const MESSAGGI = {
  auth: { link_too_many_requests: 'Troppe richieste', link_check_failed: 'Link non verificato' },
  prova: {
    activation_welcome: 'Scegli la password',
    activate_btn: 'Attiva',
    activation_success: 'Fatto, accedi',
    activation_token_invalid: 'Link non valido',
  },
}
const ok = (data) => Promise.resolve({ data: { data } })

function porta(over = {}) {
  return {
    i18n: 'prova',
    valida: vi.fn(() => ok({ valid: true, requires_password: true })),
    conferma: vi.fn(() => ok({})),
    ...over,
  }
}

async function montaConPassword(p) {
  const w = monta(AttivazioneVestePage, { porta: p }, { messages: MESSAGGI })
  await flushPromises()
  const [pw, conferma] = w.findAll('input[type="password"]')
  await pw.setValue('Segreta-2026!')
  await conferma.setValue('Segreta-2026!')
  await w.find('form').trigger('submit')
  await flushPromises()
  return w
}

afterEach(() => {
  vi.useRealTimers()
  push.mockClear()
})

describe('AttivazioneVestePage — il contratto della porta', () => {
  it('1. link valido con password: la conferma riceve token e password', async () => {
    const p = porta()
    await montaConPassword(p)
    expect(p.valida).toHaveBeenCalledWith('tok123')
    expect(p.conferma).toHaveBeenCalledWith('tok123', {
      newPassword: 'Segreta-2026!', newPasswordConfirm: 'Segreta-2026!',
    })
  })

  it('2. senza esito: la frase di successo della sezione e il login', async () => {
    vi.useFakeTimers()
    const w = await montaConPassword(porta())
    expect(w.text()).toContain('Fatto, accedi')
    vi.runAllTimers()
    expect(push).toHaveBeenCalledWith('/login')
  })

  it('3. con esito che non porta al login: la frase della porta, nessun salto', async () => {
    vi.useFakeTimers()
    const w = await montaConPassword(porta({
      esito: () => ({ messaggio: 'Decide l\'azienda', versoLogin: false }),
    }))
    expect(w.text()).toContain('Decide l\'azienda')
    vi.runAllTimers()
    expect(push).not.toHaveBeenCalled()
  })

  it('4. conferma rifiutata col link ancora buono: l\'errore, il form resta', async () => {
    const errore = { response: { data: { error: { code: 'E_X', message: 'Password debole' } } } }
    const w = await montaConPassword(porta({ conferma: vi.fn(() => Promise.reject(errore)) }))
    expect(w.text()).toContain('Password debole')
    expect(w.findAll('input[type="password"]')).toHaveLength(2)
  })

  it('5. link che non vale: la frase della sezione, nessun form', async () => {
    const w = monta(AttivazioneVestePage, {
      porta: porta({ valida: vi.fn(() => Promise.reject({ response: { status: 400 } })) }),
    }, { messages: MESSAGGI })
    await flushPromises()
    expect(w.text()).toContain('Link non valido')
    expect(w.find('form').exists()).toBe(false)
  })

  it('6. la porta dell\'iscrizione: token nel corpo, l\'esito dalla risposta', async () => {
    api.post.mockResolvedValue({ data: { data: { esito: 'RICHIESTA', message: 'Decide l\'azienda' } } })
    const res = await PORTA_ISCRIZIONE.conferma('tok123', { newPassword: 'a', newPasswordConfirm: 'a' })
    expect(api.post).toHaveBeenCalledWith('/auth/iscrizione/conferma/', { token: 'tok123', new_password: 'a', new_password_confirm: 'a' })
    expect(PORTA_ISCRIZIONE.esito(res)).toEqual({ messaggio: 'Decide l\'azienda', versoLogin: false })
    expect(PORTA_ISCRIZIONE.esito({ data: { data: { esito: 'CONFERMATA', message: 'ok' } } }))
      .toEqual({ messaggio: 'ok', versoLogin: true })
  })

  it('7. 429 all\'apertura: troppe richieste, non link non valido', async () => {
    const w = monta(AttivazioneVestePage, {
      porta: porta({ valida: vi.fn(() => Promise.reject({ response: { status: 429 } })) }),
    }, { messages: MESSAGGI })
    await flushPromises()
    expect(w.text()).toContain('Troppe richieste')
    expect(w.text()).not.toContain('Link non valido')
    expect(w.find('form').exists()).toBe(false)
  })

  const GUASTI = [['nessuna risposta', new Error('Network Error')], ['500', { response: { status: 500 } }]]

  it.each(GUASTI)('9. %s all\'apertura: non verificato, non link non valido', async (_, guasto) => {
    const w = monta(AttivazioneVestePage, {
      porta: porta({ valida: vi.fn(() => Promise.reject(guasto)) }),
    }, { messages: MESSAGGI })
    await flushPromises()
    expect(w.text()).toContain('Link non verificato')
    expect(w.text()).not.toContain('Link non valido')
    expect(w.find('form').exists()).toBe(false)
  })

  it.each([['429', { response: { status: 429 } }], ...GUASTI])('8. %s alla ri-verifica: l\'errore della conferma, il form resta', async (_, guasto) => {
    const errore = { response: { data: { error: { code: 'E_X', message: 'Password debole' } } } }
    const w = await montaConPassword(porta({
      valida: vi.fn()
        .mockImplementationOnce(() => ok({ valid: true, requires_password: true }))
        .mockImplementationOnce(() => Promise.reject(guasto)),
      conferma: vi.fn(() => Promise.reject(errore)),
    }))
    expect(w.text()).toContain('Password debole')
    expect(w.findAll('input[type="password"]')).toHaveLength(2)
  })
})
