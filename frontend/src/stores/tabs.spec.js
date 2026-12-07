// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: oltre il limite l'operatore sceglie quali schede chiudere (Tid,
//        2026-11-29) — quando serve far posto, che si propone la piu'
//        vecchia, che la richiesta risponda sempre e solo con schede aperte.
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { createPinia, setActivePinia } from 'pinia'
import { TABS } from '../core/constants'
import { cambioScheda, useTabsStore } from './tabs'

// La sessione finta: per i test del ripristino la leggono e la scrivono.
const sessione = vi.hoisted(() => ({ get: () => null, set: () => {}, remove: () => {} }))
vi.mock('../core/navigation', () => ({ DOMAIN_MENUS: {}, resolveTabIcon: () => null }))
vi.mock('../core/storage', () => ({ session: sessione, STORAGE_KEYS: {} }))

function riempi(tabs, n = TABS.MAX_OPEN) {
  for (let i = 1; i <= n; i++) tabs.openTab({ path: `/d/p${i}`, domain: 'd' })
}

describe('tabs: scelta delle schede da chiudere oltre il limite', () => {
  let tabs
  beforeEach(() => {
    setActivePinia(createPinia())
    tabs = useTabsStore()
  })

  it('sotto il limite non serve far posto', () => {
    riempi(tabs, TABS.MAX_OPEN - 1)
    expect(tabs.serveFarePosto('/d/nuova')).toBe(false)
  })

  it('al limite serve far posto', () => {
    riempi(tabs)
    expect(tabs.serveFarePosto('/d/nuova')).toBe(true)
  })

  it('al limite una scheda gia\' aperta si riattiva, non serve far posto', () => {
    riempi(tabs)
    expect(tabs.serveFarePosto('/d/p3')).toBe(false)
  })

  it('openTab oltre il limite non apre: la scelta non si salta', () => {
    riempi(tabs)
    expect(tabs.openTab({ path: '/d/nuova', domain: 'd' })).toBeNull()
    expect(tabs.tabs).toHaveLength(TABS.MAX_OPEN)
  })

  it('propone la piu\' vecchia, non l\'attiva ne\' l\'ultima', () => {
    riempi(tabs)
    tabs.activateTab(tabs.tabs[2].id)
    tabs.chiediSchedeDaChiudere()
    expect(tabs.richiestaChiusura?.proposta).toBe(tabs.tabs[0].id)
  })

  it('risponde con le schede scelte e si svuota', async () => {
    riempi(tabs)
    const scelte = [tabs.tabs[1].id, tabs.tabs[4].id]
    const promessa = tabs.chiediSchedeDaChiudere()
    tabs.richiestaChiusura.rispondi(scelte)
    await expect(promessa).resolves.toEqual(scelte)
    expect(tabs.richiestaChiusura).toBeNull()
  })

  it('«Annulla» o nessuna scelta rispondono null', async () => {
    riempi(tabs)
    const annullata = tabs.chiediSchedeDaChiudere()
    tabs.richiestaChiusura.rispondi(null)
    await expect(annullata).resolves.toBeNull()
    const vuota = tabs.chiediSchedeDaChiudere()
    tabs.richiestaChiusura.rispondi([])
    await expect(vuota).resolves.toBeNull()
  })

  it('un id di una scheda non piu\' aperta non conta: non libera posto', async () => {
    riempi(tabs)
    const promessa = tabs.chiediSchedeDaChiudere()
    tabs.richiestaChiusura.rispondi(['tab-che-non-esiste'])
    await expect(promessa).resolves.toBeNull()
  })

  it('una seconda richiesta chiude la prima con null, o resterebbe appesa', async () => {
    riempi(tabs)
    const prima = tabs.chiediSchedeDaChiudere()
    const seconda = tabs.chiediSchedeDaChiudere()
    await expect(prima).resolves.toBeNull()
    expect(tabs.richiestaChiusura).not.toBeNull()
    tabs.richiestaChiusura.rispondi(null)
    await expect(seconda).resolves.toBeNull()
  })

  it('chiuse le scelte, la nuova si apre in coda ed e\' l\'attiva', () => {
    riempi(tabs)
    const chiuse = [tabs.tabs[0].id, tabs.tabs[1].id]
    for (const id of chiuse) tabs.removeTab(id)
    const nuova = tabs.openTab({ path: '/d/nuova', domain: 'd' })
    expect(tabs.tabs).toHaveLength(TABS.MAX_OPEN - 1)
    expect(tabs.tabs.some(t => chiuse.includes(t.id))).toBe(false)
    expect(tabs.tabs.at(-1).path).toBe('/d/nuova')
    expect(tabs.activeTabId).toBe(nuova.id)
  })
})

// ⭐ Giro 1 di brief-fe-content-tab-piu-schede-stessa-pagina (2026-12-07): la
//    scheda si riconosce dall'id. Nessuno apre ancora una seconda scheda della
//    stessa pagina (lo fara' il giro 3): qui si costruisce la fila a mano,
//    come la ripristinerebbe la sessione, e si prova che lo store non le
//    confonde.
describe('tabs: due schede dello stesso percorso', () => {
  let tabs
  function due(path = '/vendite/preventivi') {
    tabs.tabs.push(
      { id: 'a', path, label: 'A', domain: 'vendite', dirty: false },
      { id: 'b', path, label: 'B', domain: 'vendite', dirty: false },
    )
  }
  beforeEach(() => {
    setActivePinia(createPinia())
    tabs = useTabsStore()
  })

  it('le modifiche non salvate sono della scheda, non del percorso', () => {
    due()
    tabs.segnalaModifiche('b', 'form-1', true)
    expect(tabs.tabs.map(t => t.dirty)).toEqual([false, true])
    tabs.segnalaModifiche('b', 'form-1', false)
    expect(tabs.tabs.map(t => t.dirty)).toEqual([false, false])
  })

  it('chiudere una scheda non pulisce le modifiche dell\'altra', () => {
    due()
    tabs.segnalaModifiche('a', 'form-1', true)
    tabs.segnalaModifiche('b', 'form-2', true)
    tabs.removeTab('a')
    expect(tabs.tabs[0].dirty).toBe(true)
  })

  it('la navigazione verso il percorso resta sulla scheda attiva', () => {
    due()
    tabs.activateTab('b')
    expect(tabs.openTab({ path: '/vendite/preventivi', domain: 'vendite' }).id).toBe('b')
    expect(tabs.activeTabId).toBe('b')
    expect(tabs.tabs).toHaveLength(2)
  })

  it('da un\'altra pagina, la navigazione verso il percorso va sulla prima in fila', () => {
    due()
    tabs.openTab({ path: '/vendite/ordini', domain: 'vendite' })
    expect(tabs.openTab({ path: '/vendite/preventivi', domain: 'vendite' }).id).toBe('a')
  })

  it('schedaDellaRotta e schedeDelPercorso', () => {
    due()
    tabs.activateTab('b')
    expect(tabs.schedaDellaRotta('/vendite/preventivi').id).toBe('b')
    expect(tabs.schedeDelPercorso('/vendite/preventivi').map(t => t.id)).toEqual(['a', 'b'])
    expect(tabs.schedaDellaRotta('/altro')).toBeNull()
  })

  it('l\'attiva e\' gia\' altrove e la rotta no: resta la scheda a video, non la prima', () => {
    // Clic su una scheda di un'altra pagina lasciando la SECONDA: l'attiva
    // cambia subito, la rotta arriva dopo. Nel frattempo `AppLayout` deve
    // tenere a video `b`, non attivare `a` per un istante.
    due()
    tabs.tabs.push({ id: 'o', path: '/vendite/ordini', label: 'O', domain: 'vendite', dirty: false })
    tabs.activateTab('o')
    expect(tabs.schedaDellaRotta('/vendite/preventivi', 'b').id).toBe('b')
    expect(tabs.schedaDellaRotta('/vendite/preventivi', 'o').id).toBe('a')
    expect(tabs.schedaDellaRotta('/vendite/preventivi', 'chiusa').id).toBe('a')
    expect(tabs.schedaDellaRotta('/vendite/ordini', 'b').id).toBe('o')
  })

  it('etichetta e contesto si legano all\'id', () => {
    due()
    tabs.updateLabel('b', 'Rossi')
    tabs.setContextAware('b', true)
    expect(tabs.tabs.map(t => t.label)).toEqual(['A', 'Rossi'])
    expect(tabs.tabs.map(t => t.contextAware === true)).toEqual([false, true])
  })

  it('il cambio di scheda si segnala anche fra due schede dello stesso percorso', () => {
    due()
    tabs.activateTab('a')
    const visti = []
    const smetti = cambioScheda.ascolta((nuovo, vecchio) => visti.push([nuovo, vecchio]))
    tabs.activateTab('b')
    tabs.activateTab('b')
    tabs.removeTab('b')
    smetti()
    expect(visti).toEqual([['b', 'a'], ['a', 'b']])
  })
})

describe('tabs: salvataggio e ripristino della fila', () => {
  let salvato
  let tabs
  beforeEach(() => {
    salvato = null
    sessione.get = () => salvato
    sessione.set = (_k, v) => { salvato = v }
    setActivePinia(createPinia())
    tabs = useTabsStore()
  })

  // Scopo: un ricaricamento della pagina. Lo store rinasce e si ripristina da
  //        solo; poi il guard apre la scheda della rotta a video (`aperta`;
  //        null: nessuna, la home).
  function ricarica(aperta) {
    setActivePinia(createPinia())
    const dopo = useTabsStore()
    if (aperta) dopo.openTab({ path: aperta, domain: 'd' })
    return dopo
  }

  it('i doppioni restano, nello stesso ordine; attiva e pinnata per posizione', () => {
    tabs.openTab({ path: '/d/x', domain: 'd' })
    tabs.openTab({ path: '/d/y', domain: 'd' })
    tabs.tabs.push({ ...tabs.tabs[0], id: 'doppia' })
    tabs.activateTab('doppia')
    tabs.updateLabel('doppia', 'Rossi')
    tabs.pinTab(tabs.tabs[1].id)
    const dopo = ricarica(null)
    expect(dopo.tabs.map(t => t.path)).toEqual(['/d/x', '/d/y', '/d/x'])
    expect(dopo.activeTab.label).toBe('Rossi')
    expect(dopo.pinnedTab.path).toBe('/d/y')
  })

  // Il nome della rotta dice di quale pagina e' la scheda: i ricordi dei
  // filtri (`storeDellaScheda`) lo leggono anche dopo un ricaricamento.
  it('il nome della rotta si salva e torna; una scheda senza lo riceve dal guard', () => {
    tabs.openTab({ path: '/d/x', rotta: 'x', domain: 'd' })
    tabs.openTab({ path: '/d/y', domain: 'd' })
    const dopo = ricarica(null)
    expect(dopo.tabs.map(t => t.rotta)).toEqual(['x', null])
    dopo.openTab({ path: '/d/y', rotta: 'y', domain: 'd' })
    expect(dopo.tabs.map(t => t.rotta)).toEqual(['x', 'y'])
  })

  it('il numero della scheda nella sua pagina si salva e torna (D5)', () => {
    tabs.openTab({ path: '/d/x', domain: 'd' })
    tabs.openTab({ path: '/d/x', domain: 'd', nuova: true })
    const dopo = ricarica(null)
    expect(dopo.tabs.map(t => t.numero)).toEqual([1, 2])
  })

  it('il guard trova la sua scheda fra le ripristinate: tutte restano', () => {
    tabs.openTab({ path: '/d/x', domain: 'd' })
    tabs.openTab({ path: '/d/y', domain: 'd' })
    tabs.openTab({ path: '/d/z', domain: 'd' })
    const dopo = ricarica('/d/y')
    expect(dopo.tabs.map(t => t.path)).toEqual(['/d/x', '/d/y', '/d/z'])
    expect(dopo.activeTab.path).toBe('/d/y')
  })

  it('con due schede dello stesso percorso il guard resta sulla salvata attiva', () => {
    tabs.openTab({ path: '/d/x', domain: 'd' })
    tabs.tabs.push({ ...tabs.tabs[0], id: 'doppia' })
    tabs.activateTab('doppia')
    tabs.updateLabel('doppia', 'Rossi')
    const dopo = ricarica('/d/x')
    expect(dopo.tabs).toHaveLength(2)
    expect(dopo.activeTab.label).toBe('Rossi')
  })

  it('una pagina che non era salvata si apre in coda', () => {
    tabs.openTab({ path: '/d/x', domain: 'd' })
    const dopo = ricarica('/d/nuova')
    expect(dopo.tabs.map(t => t.path)).toEqual(['/d/x', '/d/nuova'])
    expect(dopo.activeTab.path).toBe('/d/nuova')
  })
})

// Giro 3 di brief-fe-content-tab-piu-schede-stessa-pagina (2026-12-07): le
// domande del guard rispondono solo con schede aperte, e il logout non lascia
// navigazioni appese.
describe('tabs: la scelta fra le schede di una pagina', () => {
  let tabs
  beforeEach(() => {
    setActivePinia(createPinia())
    tabs = useTabsStore()
  })

  it('«vai» verso una scheda chiusa nel frattempo risponde null', async () => {
    const a = tabs.openTab({ path: '/d/x', domain: 'd' })
    const scelta = tabs.chiediSceltaScheda('/d/x')
    tabs.removeTab(a.id)
    tabs.richiestaScelta.rispondi({ vai: a.id })
    expect(await scelta).toBeNull()
    const chiusura = tabs.chiediSchedeDaChiudere({ pagina: '/d/x' })
    tabs.richiestaChiusura.rispondi({ vai: a.id })
    expect(await chiusura).toBeNull()
  })

  it('una seconda domanda risponde «annulla» alla prima', async () => {
    const prima = tabs.chiediSceltaScheda('/d/x')
    tabs.chiediSceltaScheda('/d/x')
    expect(await prima).toBeNull()
  })

  it('il logout risponde «annulla» alle domande in attesa e scorda l\'intenzione', async () => {
    tabs.openTab({ path: '/d/x', domain: 'd' })
    const scelta = tabs.chiediSceltaScheda('/d/x')
    const chiusura = tabs.chiediSchedeDaChiudere()
    tabs.dichiaraIntenzione('/d/x', 'nuova')
    tabs.closeAll()
    expect(await scelta).toBeNull()
    expect(await chiusura).toBeNull()
    expect(tabs.prendiIntenzione('/d/x')).toBeNull()
  })
})
