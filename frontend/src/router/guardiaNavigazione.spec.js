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
//   3) sessione morta al ricaricamento → login, e le schede salvate di chi
//      c'era prima non le ripristina chi entra dopo (B-24)
//   3-bis) chi non ha mai avuto una sessione, o e' uscito col logout → login
//      senza motivo, con la destinazione
//   4) area clienti: ogni veste arriva alla sua casa, una pagina che non e'
//      della sua veste ci riporta, e un indirizzo sbagliato resta nell'area;
//      le pagine d'errore dell'operatore restano a lui e a chi non ha un'area
//   5) area clienti: nessuna scheda si apre
//   6) area clienti: parte chiara, l'operatore scuro, la scelta salvata vince
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { createApp } from 'vue'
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
const { azzeraAccess, dimenticaSessione, impostaAccess, MOTIVO_USCITA } = await import('../core/sessione')

const { rinnovaAccess } = await import('../core/api')
const { autoResetPlugin } = await import('../core/pinia-plugins/auto-reset')
const { session, STORAGE_KEYS, userScopedKey } = await import('../core/storage')
const { useTabsStore } = await import('../stores/tabs')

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

describe('guard: sessione morta', () => {
  it('3) le schede di chi c\'era prima non restano a chi entra dopo', async () => {
    // Il plugin vero, come in `main.js`: `use` ha effetto solo su un'app.
    const pinia = createPinia()
    pinia.use(autoResetPlugin)
    createApp({}).use(pinia)
    setActivePinia(pinia)
    // Una sessione c'era, e nessuno l'ha chiusa.
    impostaAccess('x', { annuncia: false })
    azzeraAccess()
    rinnovaAccess.mockRejectedValueOnce(new Error('401')).mockRejectedValueOnce(new Error('401'))
    // Come dopo un ricaricamento: lo store non e' ancora nato, la fila c'e'.
    session.set(STORAGE_KEYS.OPEN_TABS, JSON.stringify({
      tabs: [{ path: '/anagrafiche/clienti', label: 'Clienti' }], activeIndex: 0,
    }))
    const router = creaRouter('/')
    await router.push('/change-password')
    expect(router.currentRoute.value.query).toEqual({
      reason: MOTIVO_USCITA.SESSIONE_SCADUTA, redirect: '/change-password',
    })
    expect(session.get(STORAGE_KEYS.OPEN_TABS)).toBeNull()
    expect(useTabsStore().tabs).toEqual([])
  })

  it.each([
    ['mai entrato', () => localStorage.clear()],
    ['uscito col logout', () => { impostaAccess('x', { annuncia: false }); dimenticaSessione() }],
  ])('3-bis) %s → login senza motivo', async (_, prima) => {
    setActivePinia(createPinia())
    prima()
    azzeraAccess()
    rinnovaAccess.mockReset().mockRejectedValue(new Error('401'))
    const router = creaRouter('/')
    await router.push('/')
    expect(router.currentRoute.value.name).toBe('login')
    expect(router.currentRoute.value.query).toEqual({})
    await router.push('/change-password')
    expect(router.currentRoute.value.query).toEqual({ redirect: '/change-password' })
  })
})

describe('guard: area clienti', () => {
  const entra = (ruolo) => apiGet.mockImplementation(async (url) => {
    if (url !== '/core/me/') throw new Error(url)
    return { data: { data: { ruolo_applicativo: ruolo, utente: { auth_user_id: 7 } } } }
  })

  beforeEach(() => {
    setActivePinia(createPinia())
    azzeraAccess()
    localStorage.clear()
    apiGet.mockReset()
    // Un rifiuto «una volta» non consumato dal test di prima arriverebbe qui.
    rinnovaAccess.mockReset()
  })

  it.each([
    ['CLIENTE', '/', 'portale-home'],
    ['CLIENTE', '/portale/carrello', 'portale-carrello'],
    ['CLIENTE', '/portale/non-esiste', 'portale-catchall'],
    ['CLIENTE', '/non-esiste', 'portale-home'],
    ['CLIENTE', '/forbidden', 'portale-home'],
    ['FORNITORE_PORTALE', '/', 'portale-profile'],
    ['FORNITORE_PORTALE', '/portale', 'portale-profile'],
    ['FORNITORE_PORTALE', '/portale/carrello', 'portale-profile'],
    ['FORNITORE_PORTALE', '/non-esiste', 'portale-profile'],
    ['API_CLIENT', '/', 'forbidden'],
    ['OPERATORE', '/non-esiste', 'not-found'],
  ])('4) %s su %s → %s', async (ruolo, path, attesa) => {
    entra(ruolo)
    const router = creaRouter('/')
    await router.push(path)
    expect(router.currentRoute.value.name).toBe(attesa)
  })

  it('5) nessuna scheda si apre', async () => {
    entra('CLIENTE')
    const router = creaRouter('/')
    await router.push('/portale/ordini')
    expect(useTabsStore().tabs).toEqual([])
  })

  it('6) il tema di partenza e\' della veste, la scelta salvata vince', async () => {
    const scuro = () => document.documentElement.classList.contains('p-dark')
    entra('CLIENTE')
    await creaRouter('/').push('/portale')
    expect(scuro()).toBe(false)

    setActivePinia(createPinia())
    entra('OPERATORE')
    await creaRouter('/').push('/change-password')
    expect(scuro()).toBe(true)

    setActivePinia(createPinia())
    localStorage.setItem(userScopedKey(STORAGE_KEYS.DARK_MODE, 7), 'true')
    entra('CLIENTE')
    await creaRouter('/').push('/portale')
    expect(scuro()).toBe(true)
  })
})
