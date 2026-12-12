// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il guard del router quando la sessione e' viva nel cookie ma il
//        profilo (`/core/me/`) non si legge: si arriva al login col motivo e ci
//        si resta, senza il giro login → home → login (2026-12-11).
// Note: router vero (`creaRouter`); e' finto solo il client HTTP.
//
// Indice test:
//   1) dalla home → login col motivo, il profilo chiesto una volta sola
//   2) da una pagina interna → anche la destinazione in `redirect`
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { createPinia, setActivePinia } from 'pinia'

const apiGet = vi.fn()
vi.mock('../core/api', async () => {
  const { impostaAccess } = await import('../core/sessione')
  const corpo = btoa(JSON.stringify({ exp: Math.floor(Date.now() / 1000) + 3600 }))
  return {
    default: { get: (...a) => apiGet(...a), post: vi.fn() },
    // Il cookie del refresh e' vivo: ogni rinnovo riesce.
    rinnovaAccess: vi.fn(async () => impostaAccess(`x.${corpo}.y`, { annuncia: false })),
  }
})

const { creaRouter } = await import('./index')
const { azzeraAccess, MOTIVO_USCITA } = await import('../core/sessione')

const profiliChiesti = () => apiGet.mock.calls.filter(([url]) => url === '/core/me/').length

describe('guard: sessione viva, profilo non letto', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    azzeraAccess()
    apiGet.mockReset().mockRejectedValue(new Error('400'))
  })

  it('1) dalla home → login col motivo, un solo tentativo', async () => {
    const router = creaRouter('/')
    await router.push('/')
    expect(router.currentRoute.value.name).toBe('login')
    expect(router.currentRoute.value.query).toEqual({ reason: MOTIVO_USCITA.PROFILO_NON_LETTO })
    expect(profiliChiesti()).toBe(1)
  })

  it('2) da una pagina interna → la destinazione resta in `redirect`', async () => {
    const router = creaRouter('/')
    await router.push('/change-password')
    expect(router.currentRoute.value.query).toEqual({
      reason: MOTIVO_USCITA.PROFILO_NON_LETTO, redirect: '/change-password',
    })
    expect(profiliChiesti()).toBe(1)
  })
})
