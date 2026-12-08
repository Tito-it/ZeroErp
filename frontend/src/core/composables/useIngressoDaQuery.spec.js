// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio di `useIngressoDaQuery`: i parametri d'ingresso di una vista
//        sotto KeepAlive, applicati una volta e tolti dalla query.
// ------------------------------------------------------------

/*
Indice test eseguiti:
1) al primo ingresso il gestore riceve il valore UNA volta, e la query si pulisce
2) restando sulla pagina, una query nuova si applica (era il buco dei lotti)
3) una vista in cache NON reagisce alla query di un'altra rotta (il buco dei contratti)
4) rientrando da un'altra rotta col parametro, si applica (onActivated)
5) piu' parametri: una sola `replace`, gestori nell'ordine dichiarato
6) lo stesso deep-link, ripetuto dopo la pulizia, si applica di nuovo
7) ⭐ due schede della stessa pagina: il link lo consuma solo la scheda attiva (D15)
8) ogni gestore riceve anche gli altri parametri arrivati, solo i presenti
9) `alRientro` a ogni attivazione, tranne quando arriva un link (il link vale come rinfresco)
10) `arrivatiAlMontaggio`: il link del primo ingresso, gia' nel setup; `{}` senza link o se non e' della scheda
*/

import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest'
import { defineComponent, h, KeepAlive, nextTick, reactive, ref } from 'vue'
import { flushPromises, mount } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'
import { contenitoreScheda, useSchedaId } from '../scheda'
import { useTabsStore } from '../../stores/tabs'

const route = reactive({ name: 'vista', query: {} })
const router = { replace: vi.fn(({ query }) => { route.query = query }) }

vi.mock('vue-router', () => ({
  useRoute: () => route,
  useRouter: () => router,
}))

const { useIngressoDaQuery } = await import('./useIngressoDaQuery')

const montati = []

function montaInCache(gestori, opzioni = {}, alSetup = null) {
  const Vista = defineComponent({
    name: 'VistaIngresso',
    setup() {
      const ingresso = useIngressoDaQuery({ nomeRotta: 'vista', gestori, ...opzioni })
      alSetup?.(ingresso)
      return () => h('div')
    },
  })
  const visibile = ref(true)
  montati.push(mount(defineComponent({
    setup: () => () => h(KeepAlive, null, [visibile.value ? h(Vista) : h('span')]),
  })))
  return {
    async esci() { visibile.value = false; await nextTick() },
    async entra() { visibile.value = true; await flushPromises() },
  }
}

describe('useIngressoDaQuery', () => {
  beforeEach(() => {
    route.name = 'vista'
    route.query = {}
    router.replace.mockClear()
  })

  afterEach(() => {
    montati.splice(0).forEach((w) => w.unmount())
  })

  it('1) al primo ingresso il gestore riceve il valore UNA volta, e la query si pulisce', async () => {
    route.query = { open: '7', altro: 'x' }
    const open = vi.fn()
    montaInCache({ open })
    await flushPromises()
    expect(open).toHaveBeenCalledTimes(1)
    expect(open).toHaveBeenCalledWith('7', { open: '7' })
    expect(route.query).toEqual({ altro: 'x' })
  })

  it('2) restando sulla pagina, una query nuova si applica', async () => {
    const open = vi.fn()
    montaInCache({ open })
    await flushPromises()
    route.query = { open: '8' }
    await flushPromises()
    expect(open).toHaveBeenCalledWith('8', { open: '8' })
  })

  it('3) una vista in cache NON reagisce alla query di un\'altra rotta', async () => {
    const open = vi.fn()
    const vista = montaInCache({ open })
    await flushPromises()
    await vista.esci()
    route.name = 'altra'
    route.query = { open: '9' }
    await flushPromises()
    expect(open).not.toHaveBeenCalled()
    expect(route.query).toEqual({ open: '9' })
  })

  it('4) rientrando da un\'altra rotta col parametro, si applica', async () => {
    const open = vi.fn()
    const vista = montaInCache({ open })
    await flushPromises()
    await vista.esci()
    route.name = 'altra'
    route.query = { open: '10' }
    await flushPromises()
    route.name = 'vista'
    await vista.entra()
    expect(open).toHaveBeenCalledTimes(1)
    expect(open).toHaveBeenCalledWith('10', { open: '10' })
  })

  it('5) piu\' parametri: una sola `replace`, gestori nell\'ordine dichiarato', async () => {
    route.query = { open: '3', competenza: '2026-10-01' }
    const ordine = []
    montaInCache({
      competenza: (v) => ordine.push(['competenza', v]),
      open: (v) => ordine.push(['open', v]),
    })
    await flushPromises()
    expect(router.replace).toHaveBeenCalledTimes(1)
    expect(route.query).toEqual({})
    expect(ordine).toEqual([['competenza', '2026-10-01'], ['open', '3']])
  })

  it('6) lo stesso deep-link, ripetuto dopo la pulizia, si applica di nuovo', async () => {
    route.query = { open: '5' }
    const open = vi.fn()
    montaInCache({ open })
    await flushPromises()
    route.query = { open: '5' }
    await flushPromises()
    expect(open).toHaveBeenCalledTimes(2)
  })

  // Giro 3 di brief-fe-content-tab-piu-schede-stessa-pagina (2026-12-07): le
  // due viste hanno la stessa rotta, il guard sul nome risponde si' per tutte
  // e due. Il link e' della scheda in cui il guard ha fatto atterrare.
  it('7) ⭐ due schede della stessa pagina: il link lo consuma solo la scheda attiva', async () => {
    setActivePinia(createPinia())
    const tabs = useTabsStore()
    const a = tabs.openTab({ path: '/vista', domain: 'd' })
    const b = tabs.openTab({ path: '/vista', domain: 'd', nuova: true })
    const ricevuti = []
    const Vista = defineComponent({
      setup() {
        const mia = useSchedaId()
        useIngressoDaQuery({ nomeRotta: 'vista', gestori: { open: (v) => ricevuti.push([mia, v]) } })
        return () => h('div')
      },
    })
    for (const scheda of [a, b]) {
      montati.push(mount(contenitoreScheda(scheda.id), { props: { vista: Vista } }))
    }
    expect(tabs.activeTabId).toBe(b.id)
    route.query = { open: '9' }
    await flushPromises()
    // ⚠️ Senza la protezione lo riceverebbe comunque UNA vista: la prima che
    //    reagisce, che ripulisce la query prima dell'altra. Cioe' `a`, la
    //    prima montata, che non e' a video.
    expect(ricevuti).toEqual([[b.id, '9']])
    tabs.activateTab(a.id)
    route.query = { open: '4' }
    await flushPromises()
    expect(ricevuti).toEqual([[b.id, '9'], [a.id, '4']])
  })

  // Giro 5 (2026-12-08): un parametro che dipende da un altro (il conto con la
  // sua etichetta, il soggetto che vince sul conto: Fatture) li legge dal
  // secondo argomento. Ci sono solo i presenti: «c'e'?» si chiede con `in`.
  it('8) ogni gestore riceve anche gli altri parametri arrivati, solo i presenti', async () => {
    route.query = { ba: '12', eti: 'Rossi', id_fiscale: '', altro: 'x' }
    const ricevuti = []
    montaInCache({
      id_fiscale: (v, arrivati) => ricevuti.push(['id_fiscale', v, arrivati]),
      ba: (v, arrivati) => ricevuti.push(['ba', v, arrivati]),
      eti: () => {},
    })
    await flushPromises()
    const arrivati = { ba: '12', eti: 'Rossi' }
    expect(ricevuti).toEqual([['ba', '12', arrivati]])
    expect(route.query).toEqual({ id_fiscale: '', altro: 'x' })
  })

  // Giro 5, gruppo 3 (2026-12-08): giornale ed errori tecnici rileggono la
  // lista a ogni rientro, e il link `?tx_id=` ricarica col filo. Senza il
  // segno «in arrivo», al primo arrivo col link partivano due richieste, la
  // prima senza il filo.
  it('9) `alRientro` a ogni attivazione, tranne quando arriva un link', async () => {
    route.query = { tx_id: 'abc' }
    const eventi = []
    const vista = montaInCache(
      { tx_id: (v) => eventi.push(['link', v]) },
      { alRientro: () => eventi.push(['rientro']) },
    )
    await flushPromises()
    // Il primo montaggio col link: solo il gestore.
    expect(eventi).toEqual([['link', 'abc']])
    await vista.esci()
    await vista.entra()
    // Il rientro senza link: solo il rinfresco.
    expect(eventi).toEqual([['link', 'abc'], ['rientro']])
    await vista.esci()
    route.name = 'altra'
    route.query = { tx_id: 'def' }
    await flushPromises()
    route.name = 'vista'
    await vista.entra()
    // Il rientro da un'altra rotta col link: di nuovo solo il gestore.
    expect(eventi).toEqual([['link', 'abc'], ['rientro'], ['link', 'def']])
  })

  it('9-bis) `alRientro` al primo montaggio senza link', async () => {
    const alRientro = vi.fn()
    montaInCache({ tx_id: vi.fn() }, { alRientro })
    await flushPromises()
    expect(alRientro).toHaveBeenCalledTimes(1)
  })

  // Giro 5, gruppo 4 (2026-12-08): la lista figlia carica nel suo `onMounted`,
  // prima dei gestori. Pratiche ci applica il tipo, Fatture ci salta il primo
  // caricamento: senza, la lista caricava prima senza il filtro del link.
  it('10) `arrivatiAlMontaggio`: il link del primo ingresso, gia\' nel setup', async () => {
    route.query = { tipo: '3', altro: 'x' }
    const letti = []
    const gestore = vi.fn()
    const vista = montaInCache({ tipo: gestore, eti: () => {} }, {}, (ingresso) => {
      // Nel setup, prima di qualunque gestore.
      letti.push([{ ...ingresso.arrivatiAlMontaggio }, gestore.mock.calls.length])
    })
    await flushPromises()
    expect(letti).toEqual([[{ tipo: '3' }, 0]])
    expect(gestore).toHaveBeenCalledTimes(1)
    // Un link arrivato dopo non lo cambia: vale per il montaggio.
    await vista.esci()
    route.name = 'altra'
    route.query = { tipo: '5' }
    await flushPromises()
    route.name = 'vista'
    await vista.entra()
    expect(letti).toHaveLength(1)
  })

  it('10-bis) `arrivatiAlMontaggio` e\' `{}` senza link, e per un link di un\'altra rotta', async () => {
    const letti = []
    montaInCache({ tipo: vi.fn() }, {}, (i) => letti.push(i.arrivatiAlMontaggio))
    route.name = 'altra'
    route.query = { tipo: '7' }
    montaInCache({ tipo: vi.fn() }, {}, (i) => letti.push(i.arrivatiAlMontaggio))
    await flushPromises()
    expect(letti).toEqual([{}, {}])
  })
})
