// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Fissa la scheda di una navigazione (`apriSchedaDellaRotta`, giro 3
//        di brief-fe-content-tab-piu-schede-stessa-pagina, 2026-12-07): le
//        decisioni D3 (menu, Ctrl+clic), D6/D13 (link con query), D10 (una
//        dialog sola per clic al limite).
//
// Indice test:
//  1. pagina senza flag: dal menu si riattiva la scheda aperta, nessuna dialog
//  2. pagina col flag non ancora aperta: si apre, nessuna dialog
//  3. dal menu con la pagina aperta: la dialog di scelta (nuova, vai, annulla)
//  4. Ctrl+clic: una scheda nuova senza dialog, col suo numero
//  5. link: con query una scheda nuova, senza query la scheda della pagina;
//     la scheda attiva che naviga su se stessa resta li'; ⭐ i soli parametri
//     di presentazione (`?tab=`) non sono un link diretto (2026-12-08)
//  6. al limite: solo la dialog di chiusura, con «vai» per le schede della pagina
//  7. un'intenzione dichiarata per un altro percorso non vale
//  8. ⭐ l'ultima domanda (`primaDiLasciare`, 2026-12-08) riceve la scheda
//     d'arrivo, e un «Annulla» lascia le schede com'erano
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { createPinia, setActivePinia } from 'pinia'
import { TABS } from '../core/constants'
import { INTENZIONE, useTabsStore } from '../stores/tabs'
import { apriSchedaDellaRotta } from './aperturaScheda'
import { SCHEDA_NUOVA } from './navigazioneDrawer'

vi.mock('../core/navigation', () => ({ DOMAIN_MENUS: {}, resolveTabIcon: () => null }))
vi.mock('../core/storage', () => ({
  session: { get: () => null, set: () => {}, remove: () => {} }, STORAGE_KEYS: {},
}))

const PREVENTIVI = '/vendite/preventivi'

function rotta(path, { piuSchede = true, query = {} } = {}) {
  return { path, name: path.slice(1), query, meta: { domain: 'vendite', piuSchede } }
}

describe('apriSchedaDellaRotta', () => {
  let tabs
  beforeEach(() => {
    setActivePinia(createPinia())
    tabs = useTabsStore()
  })

  const apri = (to, intenzione = null) => {
    if (intenzione) tabs.dichiaraIntenzione(to.path, intenzione)
    return apriSchedaDellaRotta(tabs, to, { label: 'x', icon: null })
  }
  const percorsi = () => tabs.tabs.map(t => t.path)

  it('pagina senza flag: dal menu si riattiva la scheda aperta, nessuna dialog', async () => {
    const to = rotta('/vendite/ordini', { piuSchede: false })
    await apri(to)
    await apri(rotta('/vendite/altro'))
    expect(await apri(to, INTENZIONE.MENU)).toBe(true)
    expect(tabs.richiestaScelta).toBeNull()
    expect(percorsi()).toEqual(['/vendite/ordini', '/vendite/altro'])
    expect(tabs.activeTab.path).toBe('/vendite/ordini')
  })

  it('pagina col flag non ancora aperta: si apre, nessuna dialog', async () => {
    expect(await apri(rotta(PREVENTIVI), INTENZIONE.MENU)).toBe(true)
    expect(tabs.richiestaScelta).toBeNull()
    expect(percorsi()).toEqual([PREVENTIVI])
  })

  describe('dal menu con la pagina gia\' aperta: la dialog di scelta', () => {
    beforeEach(async () => {
      await apri(rotta(PREVENTIVI))
      await apri(rotta('/vendite/altro'))
    })

    it('«Apri nuova scheda»: una seconda scheda, «(2)»', async () => {
      const esito = apri(rotta(PREVENTIVI), INTENZIONE.MENU)
      expect(tabs.richiestaScelta.pagina).toBe(PREVENTIVI)
      tabs.richiestaScelta.rispondi({ nuova: true })
      expect(await esito).toBe(true)
      expect(percorsi()).toEqual([PREVENTIVI, '/vendite/altro', PREVENTIVI])
      expect(tabs.activeTab.numero).toBe(2)
    })

    it('una riga: si va su quella scheda', async () => {
      const esito = apri(rotta(PREVENTIVI), INTENZIONE.MENU)
      tabs.richiestaScelta.rispondi({ nuova: true })
      await esito
      const prima = tabs.tabs[0]
      await apri(rotta('/vendite/altro'))
      const secondo = apri(rotta(PREVENTIVI), INTENZIONE.MENU)
      tabs.richiestaScelta.rispondi({ vai: prima.id })
      expect(await secondo).toBe(true)
      expect(tabs.activeTabId).toBe(prima.id)
      expect(tabs.tabs).toHaveLength(3)
    })

    it('«Annulla»: si resta dove si era', async () => {
      const dove = tabs.activeTabId
      const esito = apri(rotta(PREVENTIVI), INTENZIONE.MENU)
      tabs.richiestaScelta.rispondi(null)
      expect(await esito).toBe(false)
      expect(tabs.activeTabId).toBe(dove)
      expect(tabs.tabs).toHaveLength(2)
    })

    it('anche stando gia\' sulla pagina (il caso piu\' comune)', async () => {
      await apri(rotta(PREVENTIVI))
      const esito = apri(rotta(PREVENTIVI), INTENZIONE.MENU)
      expect(tabs.richiestaScelta).not.toBeNull()
      tabs.richiestaScelta.rispondi(null)
      expect(await esito).toBe(false)
    })
  })

  it('Ctrl+clic: una scheda nuova senza dialog, col primo numero libero', async () => {
    await apri(rotta(PREVENTIVI))
    await apri(rotta(PREVENTIVI), INTENZIONE.NUOVA)
    await apri(rotta(PREVENTIVI), INTENZIONE.NUOVA)
    expect(tabs.richiestaScelta).toBeNull()
    expect(tabs.tabs.map(t => t.numero)).toEqual([1, 2, 3])
    // Chiusa la seconda, la terza resta «(3)» e la prossima prende il 2.
    tabs.removeTab(tabs.tabs[1].id)
    await apri(rotta(PREVENTIVI), INTENZIONE.NUOVA)
    expect(tabs.tabs.map(t => t.numero)).toEqual([1, 3, 2])
  })

  describe('link, senza intenzione (D6, D13)', () => {
    beforeEach(async () => {
      await apri(rotta(PREVENTIVI))
      await apri(rotta('/vendite/altro'))
    })

    it('con la query: una scheda nuova, i filtri dell\'altra restano', async () => {
      await apri(rotta(PREVENTIVI, { query: { search: 'rossi' } }))
      expect(percorsi()).toEqual([PREVENTIVI, '/vendite/altro', PREVENTIVI])
      expect(tabs.activeTab).toBe(tabs.tabs[2])
    })

    it('senza query (indietro, un widget): la scheda gia\' aperta', async () => {
      await apri(rotta(PREVENTIVI))
      expect(tabs.tabs).toHaveLength(2)
      expect(tabs.activeTab).toBe(tabs.tabs[0])
    })

    // Giro 5, gruppo 3 (2026-12-08): il badge delle code e il pallino dei
    // presidi portano `?tab=`, che sceglie la scheda interna e non tocca i
    // filtri. Prima aprivano una scheda nuova a ogni clic.
    it('con i soli parametri di presentazione (`?tab=`): la scheda gia\' aperta', async () => {
      await apri(rotta(PREVENTIVI, { query: { tab: 'presidi' } }))
      expect(tabs.tabs).toHaveLength(2)
      expect(tabs.activeTab).toBe(tabs.tabs[0])
    })

    it('`?tab=` insieme a un filtro: e\' un link diretto, scheda nuova', async () => {
      await apri(rotta(PREVENTIVI, { query: { tab: 'accrediti', ddt_id: '4' } }))
      expect(percorsi()).toEqual([PREVENTIVI, '/vendite/altro', PREVENTIVI])
      expect(tabs.activeTab).toBe(tabs.tabs[2])
    })

    it('la scheda attiva che naviga su se stessa con la query resta li\'', async () => {
      await apri(rotta(PREVENTIVI))
      await apri(rotta(PREVENTIVI, { query: { open: '8' } }))
      expect(tabs.tabs).toHaveLength(2)
      expect(tabs.activeTab).toBe(tabs.tabs[0])
    })
  })

  describe('al limite di schede (D10): una dialog sola', () => {
    beforeEach(async () => {
      await apri(rotta(PREVENTIVI))
      for (let i = 2; i <= TABS.MAX_OPEN; i++) await apri(rotta(`/d/p${i}`, { piuSchede: false }))
    })

    it('dal menu: niente dialog di scelta, la chiusura sa della pagina', async () => {
      const esito = apri(rotta(PREVENTIVI), INTENZIONE.MENU)
      await Promise.resolve()
      expect(tabs.richiestaScelta).toBeNull()
      expect(tabs.richiestaChiusura.pagina).toBe(PREVENTIVI)
      const daChiudere = tabs.tabs[1].id
      tabs.richiestaChiusura.rispondi([daChiudere])
      expect(await esito).toBe(true)
      expect(tabs.schedeDelPercorso(PREVENTIVI)).toHaveLength(2)
      expect(tabs.tabs.some(t => t.id === daChiudere)).toBe(false)
    })

    it('«vai a questa scheda»: niente si chiude, si va li\'', async () => {
      const esito = apri(rotta(PREVENTIVI), INTENZIONE.MENU)
      await Promise.resolve()
      tabs.richiestaChiusura.rispondi({ vai: tabs.tabs[0].id })
      expect(await esito).toBe(true)
      expect(tabs.tabs).toHaveLength(TABS.MAX_OPEN)
      expect(tabs.activeTab).toBe(tabs.tabs[0])
    })

    it('il link con la query passa dalla stessa dialog, che sa della pagina', async () => {
      const esito = apri(rotta(PREVENTIVI, { query: { search: 'rossi' } }))
      await Promise.resolve()
      expect(tabs.richiestaChiusura.pagina).toBe(PREVENTIVI)
      tabs.richiestaChiusura.rispondi(null)
      expect(await esito).toBe(false)
    })

    it('una pagina non ancora aperta: la dialog di oggi, senza pagina', async () => {
      const esito = apri(rotta('/vendite/nuova'))
      await Promise.resolve()
      expect(tabs.richiestaChiusura.pagina).toBeNull()
      tabs.richiestaChiusura.rispondi(null)
      expect(await esito).toBe(false)
    })
  })

  it('un\'intenzione dichiarata per un altro percorso non vale, e si consuma', async () => {
    await apri(rotta(PREVENTIVI))
    await apri(rotta('/vendite/altro'))
    tabs.dichiaraIntenzione('/vendite/altro', INTENZIONE.NUOVA)
    await apri(rotta(PREVENTIVI))
    expect(tabs.tabs).toHaveLength(2)
    expect(tabs.prendiIntenzione('/vendite/altro')).toBeNull()
  })

  // ⭐ 2026-12-08 (collaudo del giro 4, Tid): prima di perdere le modifiche
  // si chiede, e le schede si toccano solo dopo l'ultima risposta.
  describe('l\'ultima domanda: la conferma della scheda che si lascia', () => {
    const conDomanda = (to, risposta, intenzione = null) => {
      if (intenzione) tabs.dichiaraIntenzione(to.path, intenzione)
      const primaDiLasciare = vi.fn(async () => risposta)
      return { esito: apriSchedaDellaRotta(tabs, to, { label: 'x', icon: null, primaDiLasciare }), primaDiLasciare }
    }

    it('riceve la scheda d\'arrivo: una gia\' aperta, o una nuova', async () => {
      await apri(rotta('/vendite/ordini', { piuSchede: false }))
      const ordini = tabs.activeTabId
      await apri(rotta('/vendite/altro'))
      const verso = conDomanda(rotta('/vendite/ordini', { piuSchede: false }), true)
      expect(await verso.esito).toBe(true)
      expect(verso.primaDiLasciare).toHaveBeenCalledWith(ordini)
      const nuova = conDomanda(rotta('/vendite/ddt'), true)
      expect(await nuova.esito).toBe(true)
      expect(nuova.primaDiLasciare).toHaveBeenCalledWith(SCHEDA_NUOVA)
    })

    it('«Annulla»: nessuna scheda aperta ne\' attivata', async () => {
      await apri(rotta('/vendite/altro'))
      const prima = tabs.activeTabId
      const { esito } = conDomanda(rotta('/vendite/ddt'), false)
      expect(await esito).toBe(false)
      expect(percorsi()).toEqual(['/vendite/altro'])
      expect(tabs.activeTabId).toBe(prima)
    })

    it('«Annulla» dopo «vai a questa scheda»: la scheda non si attiva', async () => {
      await apri(rotta(PREVENTIVI))
      const preventivi = tabs.activeTabId
      await apri(rotta('/vendite/altro'))
      const altro = tabs.activeTabId
      const { esito, primaDiLasciare } = conDomanda(rotta(PREVENTIVI), false, INTENZIONE.MENU)
      tabs.richiestaScelta.rispondi({ vai: preventivi })
      expect(await esito).toBe(false)
      expect(primaDiLasciare).toHaveBeenCalledWith(preventivi)
      expect(tabs.activeTabId).toBe(altro)
    })
  })
})
