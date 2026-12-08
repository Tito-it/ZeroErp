// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: quali drawer chiude una navigazione e quali un cambio di scheda
//        (`navigazioneDrawer.js`, giro 4 di brief-fe-content-tab-piu-schede-
//        stessa-pagina, D4, 2026-12-07).
//
// Indice test:
//   1) ⭐ cambio di scheda (attivata prima di navigare): nessun drawer di scheda si chiude
//   2) ⭐ navigazione verso un'altra pagina: si chiude la scheda di partenza, le altre no
//   3) navigazione verso la home (rotta senza scheda): si chiude la scheda di partenza
//   4) la query ripulita sulla stessa pagina non chiude niente
//   5) navigazione rifiutata dal guard: niente
//   6) il segnale del cambio di scheda chiude solo i drawer fuori da ogni scheda
//   7) ⭐ si lascia una scheda col pallino: si chiede, e la risposta decide
//   8) niente domanda: scheda senza pallino, cambio di scheda, query ripulita
//   9) niente domanda senza nessuno che la mostri (fuori dal layout)
// ------------------------------------------------------------
import { afterEach, describe, expect, it, vi } from 'vitest'
import { createApp } from 'vue'
import { SCHEDA_NUOVA, creaNavigazioneDrawer } from './navigazioneDrawer'
import { registraConfermaUscita } from '../core/confermaUscita'
import { registraDrawerChiudibile } from '../core/composables/useDrawerChiusuraGlobale'
import { SCHEDA_KEY } from '../core/scheda'
import { cambioScheda } from '../stores/tabs'

// Un drawer registrato nella chiusura globale, dentro la scheda `scheda` (o
// fuori da ogni scheda con `null`). `chiuso` dice se l'hanno chiuso.
const rimozioni = []
function drawer(scheda) {
  const d = { chiuso: false }
  const app = createApp({})
  if (scheda) app.provide(SCHEDA_KEY, scheda)
  rimozioni.push(app.runWithContext(() => registraDrawerChiudibile(() => { d.chiuso = true })))
  return d
}

const pagina = (path) => ({ path, name: path, meta: { domain: 'vendite' } })
const HOME = { path: '/', name: 'home', meta: { domain: 'home' } }

function scenario(attivaAllInizio, { sporche = [] } = {}) {
  const tabs = {
    activeTabId: attivaAllInizio,
    tabs: ['A', 'B', 'C'].map((id) => ({ id, dirty: sporche.includes(id) })),
  }
  const nav = creaNavigazioneDrawer(() => tabs)
  rimozioni.push(nav.smetti)
  return { tabs, nav }
}

afterEach(() => {
  while (rimozioni.length) rimozioni.pop()()
})

describe('navigazioneDrawer', () => {
  it('1) cambio di scheda: nessun drawer di scheda si chiude', () => {
    const a = drawer('A')
    const b = drawer('B')
    // Il clic sulla linguetta attiva B, poi naviga verso il suo percorso.
    const { tabs, nav } = scenario('A')
    tabs.activeTabId = 'B'
    nav.prima()
    nav.dopo(pagina('/ordini'), pagina('/preventivi'))
    expect(a.chiuso).toBe(false)
    expect(b.chiuso).toBe(false)
  })

  it('2) navigazione verso un\'altra pagina: chiude la partenza, le altre schede no', () => {
    const a = drawer('A')
    const b = drawer('B')
    const c = drawer('C')
    const senza = drawer(null)
    // Il menu naviga; il guard attiva la scheda d'arrivo durante la navigazione.
    const { tabs, nav } = scenario('A')
    nav.prima()
    tabs.activeTabId = 'B'
    nav.dopo(pagina('/ordini'), pagina('/preventivi'))
    expect(a.chiuso).toBe(true)
    expect(senza.chiuso).toBe(true)
    expect(b.chiuso).toBe(false)
    expect(c.chiuso).toBe(false)
  })

  it('3) navigazione verso la home: chiude la scheda di partenza', () => {
    const a = drawer('A')
    const b = drawer('B')
    const { nav } = scenario('A')
    nav.prima()
    nav.dopo(HOME, pagina('/preventivi'))
    expect(a.chiuso).toBe(true)
    expect(b.chiuso).toBe(false)
  })

  it('4) la query ripulita sulla stessa pagina non chiude niente', () => {
    const a = drawer('A')
    const senza = drawer(null)
    const { nav } = scenario('A')
    nav.prima()
    nav.dopo(pagina('/preventivi'), pagina('/preventivi'))
    expect(a.chiuso).toBe(false)
    expect(senza.chiuso).toBe(false)
  })

  it('5) navigazione rifiutata dal guard: niente', () => {
    const a = drawer('A')
    const { nav } = scenario('A')
    nav.prima()
    nav.dopo(pagina('/ordini'), pagina('/preventivi'), new Error('annullata'))
    expect(a.chiuso).toBe(false)
  })

  it('6) il cambio di scheda chiude solo i drawer fuori da ogni scheda', () => {
    const a = drawer('A')
    const senza = drawer(null)
    scenario('A')
    cambioScheda.emetti('B', 'A')
    expect(a.chiuso).toBe(false)
    expect(senza.chiuso).toBe(true)
  })

  // ⭐ 2026-12-08 (collaudo del giro 4, Tid): prima di perdere le modifiche.
  describe('la conferma prima di lasciare una scheda col pallino', () => {
    function conConferma(risposta) {
      const chiedi = vi.fn(async () => risposta)
      rimozioni.push(registraConfermaUscita(chiedi))
      return chiedi
    }

    it('7) si lascia una scheda col pallino: si chiede, e la risposta decide', async () => {
      const chiedi = conConferma(false)
      const { nav } = scenario('A', { sporche: ['A'] })
      nav.prima()
      expect(await nav.primaDiLasciare(pagina('/ordini'), pagina('/preventivi'), SCHEDA_NUOVA)).toBe(false)
      expect(await nav.primaDiLasciare(HOME, pagina('/preventivi'), null)).toBe(false)
      expect(chiedi).toHaveBeenCalledTimes(2)
      chiedi.mockResolvedValue(true)
      expect(await nav.primaDiLasciare(pagina('/ordini'), pagina('/preventivi'), 'B')).toBe(true)
    })

    it('8) niente domanda: scheda senza pallino, cambio di scheda, query ripulita', async () => {
      const chiedi = conConferma(false)
      const pulita = scenario('A', { sporche: ['B'] })
      pulita.nav.prima()
      expect(await pulita.nav.primaDiLasciare(pagina('/ordini'), pagina('/preventivi'), 'B')).toBe(true)
      // Cambio di scheda: la scheda d'arrivo e' gia' attiva quando si naviga.
      const cambio = scenario('A', { sporche: ['A'] })
      cambio.tabs.activeTabId = 'B'
      cambio.nav.prima()
      expect(await cambio.nav.primaDiLasciare(pagina('/ordini'), pagina('/preventivi'), 'B')).toBe(true)
      const query = scenario('A', { sporche: ['A'] })
      query.nav.prima()
      expect(await query.nav.primaDiLasciare(pagina('/preventivi'), pagina('/preventivi'), 'A')).toBe(true)
      expect(chiedi).not.toHaveBeenCalled()
    })

    it('9) niente domanda senza nessuno che la mostri (fuori dal layout)', async () => {
      const { nav } = scenario('A', { sporche: ['A'] })
      nav.prima()
      expect(await nav.primaDiLasciare(pagina('/ordini'), pagina('/preventivi'), SCHEDA_NUOVA)).toBe(true)
    })
  })
})
