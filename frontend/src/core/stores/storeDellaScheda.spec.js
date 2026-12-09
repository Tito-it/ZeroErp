// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Fissa `storeDellaScheda` (giro 2 di
//        brief-fe-content-tab-piu-schede-stessa-pagina, 2026-12-07): uno
//        store per scheda, che muore con la scheda, e gli ultimi filtri della
//        pagina (D8).
//
// Indice test:
//  1. due schede: due store; stessa scheda: lo stesso, anche a un drawer
//     teleportato e al rimontaggio della vista
//  2. senza scheda: lo store unico; fuori da un setup: errore
//  3. chiusa la scheda, lo store esce da Pinia, dopo lo smontaggio della vista
//  4. chiusa e aperta nello stesso giro (il limite): lo store va via lo stesso
//  5. ultimi filtri: ricordati alla chiusura, ripresi solo se la pagina non e'
//     aperta; solo dallo store di casa; per nome di rotta
//  6. logout: store distrutti e ricordi cancellati
//  7. lo store di casa di una scheda (il riassunto dei filtri, giro 3)
// ------------------------------------------------------------

import { beforeEach, describe, expect, it } from 'vitest'
import { createApp, defineComponent, h, KeepAlive, nextTick, ref, Teleport } from 'vue'
import { flushPromises, mount } from '@vue/test-utils'
import { createPinia, defineStore, setActivePinia } from 'pinia'
import { useTabsStore } from '../../stores/tabs'
import { contenitoreScheda, nomeContenitore, NOME_SENZA_SCHEDA } from '../scheda'
import { autoResetPlugin, resetAllUserScopedStores } from '../pinia-plugins/auto-reset'
import { nellaScheda, storeDellaScheda, storeDiCasa } from './storeDellaScheda'

const filtriIniziali = () => ({ search: '', stato: null, limit: 25, offset: 0 })

const useLista = storeDellaScheda('spec-lista', (id) => defineStore(id, () => {
  const filters = ref(filtriIniziali())
  return { filters }
}, { userScoped: true }))

const useAltra = storeDellaScheda('spec-altra', (id) => defineStore(id, () => {
  const filters = ref(filtriIniziali())
  return { filters }
}))

describe('storeDellaScheda', () => {
  let pinia
  let tabs
  beforeEach(() => {
    sessionStorage.clear()
    pinia = createPinia()
    pinia.use(autoResetPlugin)
    // I plugin di Pinia valgono solo installata in un'app.
    createApp({}).use(pinia)
    setActivePinia(pinia)
    tabs = useTabsStore()
  })

  const apri = (path, rotta) => tabs.openTab({ path, rotta, domain: 'vendite' })
  const listaDi = (scheda, opzioni) => nellaScheda(scheda?.id ?? null, () => useLista(opzioni))

  describe('quale store riceve chi chiama', () => {
    it('due schede della stessa pagina: due store', () => {
      const a = apri('/vendite/preventivi', 'preventivi')
      tabs.activateTab(a.id)
      const b = apri('/vendite/offerte', 'offerte')
      const storeA = listaDi(a)
      const storeB = listaDi(b)
      storeA.filters.stato = 'BOZZA'
      expect(storeB.filters.stato).toBeNull()
      expect(storeA.$id).toBe(`spec-lista@${a.id}`)
    })

    it('la stessa scheda: lo stesso store, anche al drawer teleportato e al rimontaggio', () => {
      const a = apri('/vendite/preventivi', 'preventivi')
      const visti = []
      const Drawer = defineComponent({
        setup() { visti.push(useLista()); return () => null },
      })
      const Vista = defineComponent({
        setup() {
          visti.push(useLista({ diCasa: true }))
          return () => h('div', [h(Teleport, { to: 'body' }, [h(Drawer)])])
        },
      })
      const monta = () => mount(contenitoreScheda(a.id), {
        props: { vista: Vista }, attachTo: document.body,
      })
      monta().unmount()
      monta().unmount()
      expect(visti).toHaveLength(4)
      expect(new Set(visti).size).toBe(1)
    })

    it('senza scheda: lo store unico, come prima della conversione', () => {
      expect(listaDi(null).$id).toBe('spec-lista')
      expect(listaDi(null)).toBe(listaDi(null))
    })

    it('fuori da un setup: errore, non uno store a caso', () => {
      expect(() => useLista()).toThrow(/fuori da un setup/)
    })
  })

  describe('muore con la scheda', () => {
    it('chiusa la scheda, lo store esce da Pinia (registro e stato)', async () => {
      const a = apri('/vendite/preventivi', 'preventivi')
      const id = listaDi(a).$id
      tabs.removeTab(a.id)
      await flushPromises()
      expect(pinia._s.has(id)).toBe(false)
      expect(id in pinia.state.value).toBe(false)
    })

    it('la vista smontata dalla potatura legge ancora il suo store', async () => {
      const a = apri('/vendite/preventivi', 'preventivi')
      const b = apri('/vendite/offerte', 'offerte')
      let vivoAlloSmontaggio = null
      let idA = null
      const Vista = defineComponent({
        setup() {
          const store = useLista({ diCasa: true })
          if (!idA) idA = store.$id
          return () => h('div', store.filters.stato)
        },
        unmounted() {
          if (vivoAlloSmontaggio === null) vivoAlloSmontaggio = pinia._s.has(idA)
        },
      })
      // L'ospite riproduce il KeepAlive di `AppLayout`.
      const Ospite = defineComponent({
        setup() {
          return () => h(KeepAlive,
            { include: [NOME_SENZA_SCHEDA, ...tabs.tabs.map(t => nomeContenitore(t.id))] },
            [tabs.activeTab
              ? h(contenitoreScheda(tabs.activeTab.id), { key: tabs.activeTab.id, vista: Vista })
              : null])
        },
      })
      tabs.activateTab(a.id)
      const wrapper = mount(Ospite)
      tabs.activateTab(b.id)
      await nextTick()
      tabs.removeTab(a.id)
      await flushPromises()
      expect(vivoAlloSmontaggio).toBe(true)
      expect(pinia._s.has(idA)).toBe(false)
      wrapper.unmount()
    })

    it('chiusa e aperta un\'altra nello stesso giro: lo store va via lo stesso', async () => {
      const a = apri('/vendite/preventivi', 'preventivi')
      const id = listaDi(a).$id
      tabs.removeTab(a.id)
      apri('/vendite/offerte', 'offerte')
      await flushPromises()
      expect(pinia._s.has(id)).toBe(false)
    })

    it('una scheda chiusa non tocca gli store delle altre', async () => {
      const a = apri('/vendite/preventivi', 'preventivi')
      const b = apri('/vendite/offerte', 'offerte')
      const storeB = listaDi(b)
      listaDi(a)
      tabs.removeTab(a.id)
      await flushPromises()
      expect(pinia._s.has(storeB.$id)).toBe(true)
    })
  })

  describe('gli ultimi filtri della pagina (D8)', () => {
    it('chiusa la scheda, la pagina riaperta riparte dai suoi filtri, dalla prima pagina', async () => {
      const a = apri('/vendite/preventivi', 'preventivi')
      const store = listaDi(a, { diCasa: true })
      store.filters = { ...store.filters, stato: 'BOZZA', search: 'rossi', offset: 50 }
      tabs.removeTab(a.id)
      await flushPromises()
      const riaperta = listaDi(apri('/vendite/preventivi', 'preventivi'), { diCasa: true })
      expect(riaperta.filters).toEqual({ ...filtriIniziali(), stato: 'BOZZA', search: 'rossi' })
    })

    it('con la pagina gia\' aperta in un\'altra scheda, la nuova parte dai filtri iniziali', async () => {
      const a = apri('/vendite/preventivi', 'preventivi')
      const storeA = listaDi(a, { diCasa: true })
      storeA.filters.stato = 'BOZZA'
      const b = apri('/vendite/altro', 'preventivi')
      listaDi(b, { diCasa: true }).filters.stato = 'EMESSO'
      tabs.removeTab(b.id)
      await flushPromises()
      // Ricordato EMESSO, ma la pagina e' ancora aperta in `a`.
      const c = apri('/vendite/terzo', 'preventivi')
      expect(listaDi(c, { diCasa: true }).filters.stato).toBeNull()
    })

    it('uno store preso in prestito da un drawer non salva e non riprende', async () => {
      const a = apri('/vendite/preventivi', 'preventivi')
      listaDi(a, { diCasa: true }).filters.stato = 'BOZZA'
      nellaScheda(a.id, () => useAltra()).filters.stato = 'PRESTITO'
      tabs.removeTab(a.id)
      await flushPromises()
      const b = apri('/vendite/preventivi', 'preventivi')
      expect(nellaScheda(b.id, () => useAltra({ diCasa: true })).filters.stato).toBeNull()
      expect(listaDi(b, { diCasa: true }).filters.stato).toBe('BOZZA')
    })

    it('i ricordi sono della rotta: un\'altra pagina non li riceve', async () => {
      const a = apri('/vendite/preventivi', 'preventivi')
      listaDi(a, { diCasa: true }).filters.stato = 'BOZZA'
      tabs.removeTab(a.id)
      await flushPromises()
      const b = apri('/vendite/offerte', 'offerte')
      expect(listaDi(b, { diCasa: true }).filters.stato).toBeNull()
    })

    it('uno store diventato di casa dopo la nascita salva alla chiusura', async () => {
      const a = apri('/vendite/preventivi', 'preventivi')
      listaDi(a).filters.stato = 'BOZZA'
      listaDi(a, { diCasa: true })
      tabs.removeTab(a.id)
      await flushPromises()
      const b = apri('/vendite/preventivi', 'preventivi')
      expect(listaDi(b, { diCasa: true }).filters.stato).toBe('BOZZA')
    })
  })

  it('logout: gli store delle schede vanno via e i ricordi si cancellano', async () => {
    const a = apri('/vendite/preventivi', 'preventivi')
    const b = apri('/vendite/offerte', 'offerte')
    const idA = listaDi(a, { diCasa: true }).$id
    listaDi(b, { diCasa: true })
    listaDi(a).filters.stato = 'BOZZA'
    tabs.removeTab(b.id)
    await flushPromises()
    resetAllUserScopedStores()
    await flushPromises()
    expect(pinia._s.has(idA)).toBe(false)
    const riaperta = listaDi(apri('/vendite/preventivi', 'preventivi'), { diCasa: true })
    expect(riaperta.filters.stato).toBeNull()
  })

  it('lo store di casa di una scheda: quello dichiarato dalla vista, non i prestiti', () => {
    const a = apri('/vendite/preventivi', 'preventivi')
    expect(storeDiCasa(a.id)).toBeNull()
    nellaScheda(a.id, () => useAltra())
    expect(storeDiCasa(a.id)).toBeNull()
    const casa = listaDi(a, { diCasa: true })
    expect(storeDiCasa(a.id)).toBe(casa)
  })
})
