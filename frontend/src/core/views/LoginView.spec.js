// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Il passo della SCELTA del login (B5 di brief-db-accessi-area-clienti
//        §5.5.8, D-BE4-1): con più vesti sulla porta la vista chiede per chi
//        entrare, un pulsante per soggetto, dopo la password o dopo il
//        codice; la scelta apre la sessione, una sfida scaduta riporta alla
//        password. E il canale dalla porta della pagina (2026-12-11).
// Note: si monta la vista vera; sono finte le azioni dello store e il router.
//
// Indice test:
//   1) la password con più vesti → l'elenco dei soggetti, niente campi
//   2) il clic su un soggetto → scegliVeste con la sfida e la veste, poi dentro
//   3) una sfida scaduta alla scelta → torna alla password, col messaggio
//   4) il codice con più vesti → l'elenco dopo il codice
//   5) scelta in corso → «torna al login» è spento
//   5) senza porta → nome utente, canale ADMIN, nessun link di cambio
//   6) porta con un percorso → email, canale PORTALE, nessun link di cambio,
//      anche se l'ultimo login del browser era ADMIN
//   7) porta solo host → PORTALE, e il link passa all'accesso operatori
//      svuotando i campi
//   8) il punto dei link della porta: c'e' solo per l'accesso dei clienti, e
//      un tentativo di login non lo rismonta (rileggerebbe il modulo)
// ------------------------------------------------------------

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

const push = vi.fn()
vi.mock('vue-router', () => ({
  useRouter: () => ({ push }),
  useRoute: () => ({ query: {} }),
}))

const { monta } = await import('../../../test/montaggio')
const { useAuthStore } = await import('../../stores/auth')
const { registraPortaDellaPagina } = await import('../portaDellaPagina')
const { default: LoginView } = await import('./LoginView.vue')

const VESTI = [
  { identita_id: 7, ruolo_applicativo: 'CLIENTE', denominazione: 'Alfa Srl' },
  { identita_id: 8, ruolo_applicativo: 'FORNITORE_PORTALE', denominazione: 'Beta Spa' },
]

const montaVista = () =>
  monta(LoginView, {}, { global: { stubs: { RouterLink: true, LinkInformazioni: true } } })

async function entraConLaPassword(w) {
  await w.find('input#identificativo').setValue('tid')
  await w.find('input[type="password"]').setValue('pw')
  await w.find('form').trigger('submit')
  await flushPromises()
}

const soggetti = (w) => w.findAll('button').filter((b) => b.text().includes('Srl') || b.text().includes('Spa'))

describe('login «per chi» (B5)', () => {
  let auth
  beforeEach(() => {
    setActivePinia(createPinia())
    push.mockReset()
    auth = useAuthStore()
    auth.login = vi.fn()
    auth.completaSecondoPasso = vi.fn()
    auth.scegliVeste = vi.fn().mockResolvedValue(undefined)
  })

  it('1) la password con più vesti → l\'elenco dei soggetti, niente campi', async () => {
    auth.login.mockResolvedValue({ secondoPasso: false, sceltaVeste: true, sfida: 'scelta-1', vesti: VESTI })
    const w = montaVista()
    await entraConLaPassword(w)
    expect(w.find('input[type="password"]').exists()).toBe(false)
    expect(w.text()).toContain('auth.scelta_veste.chiedi')
    expect(soggetti(w).map((b) => b.text())).toEqual([
      expect.stringContaining('Alfa Srl'),
      expect.stringContaining('Beta Spa'),
    ])
    expect(push).not.toHaveBeenCalled()
  })

  it('2) il clic su un soggetto → scegliVeste con la sfida e la veste, poi dentro', async () => {
    auth.login.mockResolvedValue({ secondoPasso: false, sceltaVeste: true, sfida: 'scelta-1', vesti: VESTI })
    const w = montaVista()
    await entraConLaPassword(w)
    await soggetti(w)[1].trigger('click')
    await flushPromises()
    expect(auth.scegliVeste).toHaveBeenCalledWith('scelta-1', 8)
    expect(push).toHaveBeenCalledWith('/')
  })

  it('3) una sfida scaduta alla scelta → torna alla password, col messaggio', async () => {
    auth.login.mockResolvedValue({ secondoPasso: false, sceltaVeste: true, sfida: 'scelta-1', vesti: VESTI })
    auth.scegliVeste.mockRejectedValue({
      response: { status: 401, data: { error: { code: 'E_TOTP_SFIDA_NON_VALIDA' } } },
    })
    const w = montaVista()
    await entraConLaPassword(w)
    await soggetti(w)[0].trigger('click')
    await flushPromises()
    expect(w.find('input[type="password"]').exists()).toBe(true)
    expect(w.find('.login-error').text()).toBe('auth.secondo_fattore.sfida_scaduta')
    expect(push).not.toHaveBeenCalled()
  })

  it('5) mentre si entra non si torna alla password', async () => {
    auth.login.mockResolvedValue({ secondoPasso: false, sceltaVeste: true, sfida: 'scelta-1', vesti: VESTI })
    auth.scegliVeste.mockReturnValue(new Promise(() => {}))
    const w = montaVista()
    await entraConLaPassword(w)
    const annulla = w.findAll('button').find((b) => b.text() === 'auth.back_to_login')
    expect(annulla.element.disabled).toBe(false)
    await soggetti(w)[0].trigger('click')
    expect(annulla.element.disabled).toBe(true)
  })

  it('4) il codice con più vesti → l\'elenco dopo il codice', async () => {
    auth.login.mockResolvedValue({ secondoPasso: true, sfida: 'codice-1' })
    auth.completaSecondoPasso.mockResolvedValue({
      codiciRecuperoRimasti: null, sceltaVeste: true, sfida: 'scelta-2', vesti: VESTI,
    })
    const w = montaVista()
    await entraConLaPassword(w)
    await w.find('input#codice').setValue('123456')
    await w.find('form').trigger('submit')
    await flushPromises()
    expect(auth.completaSecondoPasso).toHaveBeenCalledWith('codice-1', { codice: '123456' })
    expect(soggetti(w)).toHaveLength(2)
    await soggetti(w)[0].trigger('click')
    await flushPromises()
    expect(auth.scegliVeste).toHaveBeenCalledWith('scelta-2', 7)
  })
})

describe('il canale dalla porta della pagina', () => {
  let auth
  const etichetta = (w) => w.find('input#identificativo').attributes('placeholder')
  const linkCambio = (w) => w.find('#cambia-canale')

  beforeEach(() => {
    setActivePinia(createPinia())
    push.mockReset()
    auth = useAuthStore()
    auth.login = vi.fn().mockResolvedValue({ secondoPasso: false })
  })
  afterEach(() => registraPortaDellaPagina(null))

  it('5) senza porta → nome utente, canale ADMIN, nessun link', async () => {
    const w = montaVista()
    expect(etichetta(w)).toBe('auth.username')
    expect(linkCambio(w).exists()).toBe(false)
    await entraConLaPassword(w)
    expect(auth.login).toHaveBeenCalledWith('tid', 'pw', 'ADMIN')
  })

  it('6) porta con un percorso → email, canale PORTALE, nessun link', async () => {
    auth.setLoginChannel('ADMIN')
    registraPortaDellaPagina({ base: '/Rossi/', porta: true })
    const w = montaVista()
    expect(etichetta(w)).toBe('common.email')
    expect(linkCambio(w).exists()).toBe(false)
    await entraConLaPassword(w)
    expect(auth.login).toHaveBeenCalledWith('tid', 'pw', 'PORTALE')
    expect(push).toHaveBeenCalledWith('/')
  })

  it("7) porta solo host → PORTALE, e il link passa all'accesso operatori", async () => {
    registraPortaDellaPagina({ base: '/', porta: true })
    const w = montaVista()
    expect(etichetta(w)).toBe('common.email')
    await w.find('input#identificativo').setValue('ada@example.it')
    await linkCambio(w).trigger('click')
    expect(etichetta(w)).toBe('auth.username')
    expect(w.find('input#identificativo').element.value).toBe('')
    expect(linkCambio(w).text()).toBe('auth.accesso_clienti')
    await entraConLaPassword(w)
    expect(auth.login).toHaveBeenCalledWith('tid', 'pw', 'ADMIN')
  })

  it('8) il punto dei link della porta: solo per i clienti, e non si rismonta al login', async () => {
    let montaggi = 0
    const PuntoFinto = {
      name: 'PuntoEstensione',
      props: ['punto'],
      setup() { montaggi += 1 },
      template: '<i class="punto-finto" />',
    }
    // Un login che resta in corso, poi fallisce: `loading` va e torna.
    let rifiuta
    auth.login = vi.fn(() => new Promise((_, no) => { rifiuta = no }))
    registraPortaDellaPagina({ base: '/', porta: true })
    const w = monta(LoginView, {}, {
      global: { stubs: { RouterLink: true, LinkInformazioni: true, PuntoEstensione: PuntoFinto } },
    })
    const punto = () => w.findComponent({ name: 'PuntoEstensione' })
    expect(punto().props('punto')).toBe('login.porta.link')

    await w.find('input#identificativo').setValue('ada@example.it')
    await w.find('input[type="password"]').setValue('pw')
    await w.find('form').trigger('submit')
    await flushPromises()
    expect(punto().exists()).toBe(true)
    rifiuta({ response: { status: 401, data: { error: { code: 'E_LOGIN_NON_VALIDO' } } } })
    await flushPromises()
    expect(punto().exists()).toBe(true)
    expect(montaggi).toBe(1)

    // L'accesso degli operatori non lo monta.
    await linkCambio(w).trigger('click')
    expect(punto().exists()).toBe(false)
  })
})
