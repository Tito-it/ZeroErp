// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio dei link d'arrivo della dashboard delle pratiche
//        (`?tipo_prestazione_id=`, `?pratica_id=` + `flusso_id`, il solo
//        `?flusso_id=`), passati a `useIngressoDaQuery` al giro 5 di
//        brief-fe-content-tab-piu-schede-stessa-pagina (gruppo 4, D15). Il
//        composable ha il suo spec: qui la regola della vista.
// ------------------------------------------------------------

/*
Indice test eseguiti:
1) ⭐ il tipo del link e' gia' nei filtri quando la lista figlia carica, e il gestore non ricarica
2) `tipo_prestazione_id=0` azzera la lente; un valore illeggibile non tocca niente
3) `pratica_id` + `flusso_id`: la pratica selezionata, nessuna chiamata per il flusso
4) il solo `flusso_id`: la pratica si chiede al backend e si seleziona
5) al rientro senza link il percorso della pratica selezionata si rilegge (D18)
5-bis) al rientro con un link che non apre una pratica (la lente, un flusso non trovato) anche
6) la vista dichiara lo store di casa (`{ diCasa: true }`, D8)
7) un gesto su uno step annuncia che la pratica e' cambiata (l'agenda si rilegge)
8) il clic su una riga legge il percorso una volta sola, anche sulla riga gia' selezionata
9) una risposta in ritardo non mostra un'altra pratica
10) la pratica appena creata diventa quella selezionata
11) con modifiche non salvate, cambiare pratica o chiuderla chiede prima
12) una pratica che non si puo' leggere non lascia un riquadro vuoto
13) la scheda che chiede di rileggere rilegge pratica e percorso
*/

import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest'
import { defineComponent, h, KeepAlive, nextTick, onMounted, reactive, ref } from 'vue'
import { flushPromises, mount } from '@vue/test-utils'

const route = reactive({ name: 'pratiche-gestione', query: {} })
const router = { replace: vi.fn(({ query }) => { route.query = query }) }

vi.mock('vue-router', () => ({
  useRoute: () => route,
  useRouter: () => router,
}))
vi.mock('vue-i18n', async (vero) => ({ ...(await vero()), useI18n: () => ({ t: (k) => k }) }))
vi.mock('../../core/composables/useReadonlyMode', () => ({ useReadonlyMode: vi.fn() }))
vi.mock('../../core/composables/useTechnicalMode', () => ({ provideTechnicalMode: vi.fn() }))
vi.mock('../../core/composables/useNotify', () => ({ useNotify: () => ({ error: vi.fn() }) }))
vi.mock('../../core/composables/useApiHandler', () => ({
  useApiHandler: () => ({ execute: async (fn) => fn() }),
}))
vi.mock('../uiActivityRegistry', () => ({ getUiActivity: () => null }))

const getPraticaDiFlusso = vi.fn()
vi.mock('../api/pratiche-api', () => ({
  getFlusso: vi.fn(),
  getPraticaDiFlusso: (...a) => getPraticaDiFlusso(...a),
  createFlusso: vi.fn(),
  cambiaStatoFlusso: vi.fn(),
}))

// La lista figlia: registra i filtri con cui fa il primo caricamento, come
// `PraticheSearchTable` (`onMounted(() => store.fetchList())`).
const store = reactive({
  filters: {},
  items: [],
  selectedPraticaId: null,
  hasSearched: false,
  fetchList: vi.fn(),
  fetchDetail: vi.fn(async (id) => ({ id, stato_codice_interno: 'APERTA', emittente_fiscale_id: 1 })),
  loadPercorso: vi.fn(async () => []),
})
const usePraticheStore = vi.fn(() => store)
vi.mock('../stores/pratiche', () => ({ usePraticheStore: (...a) => usePraticheStore(...a) }))

vi.mock('../components/PraticheSearchTable.vue', () => ({
  default: defineComponent({
    name: 'PraticheSearchTable',
    setup() {
      onMounted(() => store.fetchList({ ...store.filters }))
      return () => h('div')
    },
  }),
}))
const finto = (name) => ({ default: defineComponent({ name, setup: () => () => h('div') }) })
vi.mock('../components/PraticaPercorso.vue', () => finto('PraticaPercorso'))
// La scheda finta: rende i due slot e dice se ha modifiche non salvate.
const chiedi = vi.fn()
const sporca = ref(false)
vi.mock('../components/PraticaScheda.vue', () => ({
  default: defineComponent({
    name: 'PraticaScheda',
    inheritAttrs: false,
    setup(_, { slots, expose }) {
      expose({ modificato: sporca, chiudiConConferma: (chiudi) => chiedi(chiudi) })
      return () => h('div', [slots.uscita?.(), slots.lavoro?.()])
    },
  }),
}))
vi.mock('../components/PraticaDrawer.vue', () => finto('PraticaDrawer'))
vi.mock('../components/FlussoDrawer.vue', () => finto('FlussoDrawer'))

globalThis.ResizeObserver ??= class { observe() {} disconnect() {} }

const { default: PraticheDashboard } = await import('./PraticheDashboard.vue')
const { default: PraticheSearchTable } = await import('../components/PraticheSearchTable.vue')
const { default: PraticaScheda } = await import('../components/PraticaScheda.vue')
const { default: PraticaDrawer } = await import('../components/PraticaDrawer.vue')
const { default: FlussoDrawer } = await import('../components/FlussoDrawer.vue')
const { default: PraticaPercorso } = await import('../components/PraticaPercorso.vue')
const { createFlusso, getFlusso } = await import('../api/pratiche-api')
const { useTabEvents } = await import('../../core/composables/useTabEvents')
const { TAB_ENTITIES } = await import('../../core/constants')

const montati = []
async function monta() {
  const visibile = ref(true)
  montati.push(mount(defineComponent({
    setup: () => () => h(KeepAlive, null, [visibile.value ? h(PraticheDashboard) : h('span')]),
  }), { global: { stubs: { Button: true }, directives: { tooltip: {} } } }))
  await flushPromises()
  return {
    async esci() { visibile.value = false; await nextTick() },
    async entra() { visibile.value = true; await flushPromises() },
  }
}

describe('PraticheDashboard — i link d\'arrivo', () => {
  beforeEach(() => {
    route.name = 'pratiche-gestione'
    route.query = {}
    router.replace.mockClear()
    usePraticheStore.mockClear()
    getPraticaDiFlusso.mockReset()
    store.filters = { tipo_prestazione_id: 4, offset: 20 }
    store.selectedPraticaId = null
    store.fetchList.mockClear()
    store.loadPercorso.mockClear()
    store.fetchDetail.mockClear()
    sporca.value = false
    chiedi.mockReset()
  })

  afterEach(() => {
    montati.splice(0).forEach((w) => w.unmount())
  })

  // ⚠️ I gestori girano dopo il montaggio, la lista carica nel suo
  //    `onMounted`: senza `arrivatiAlMontaggio` caricava prima senza il tipo,
  //    e il gestore ricaricava.
  it('1) ⭐ il tipo del link e\' gia\' nei filtri al primo caricamento, una richiesta sola', async () => {
    route.query = { tipo_prestazione_id: '7' }
    await monta()
    expect(store.fetchList).toHaveBeenCalledTimes(1)
    expect(store.fetchList).toHaveBeenCalledWith({ tipo_prestazione_id: 7, offset: 0 })
    expect(route.query).toEqual({})
  })

  it('2) `0` azzera la lente; un valore illeggibile non tocca niente', async () => {
    route.query = { tipo_prestazione_id: '0' }
    await monta()
    expect(store.filters.tipo_prestazione_id).toBeNull()
    montati.splice(0).forEach((w) => w.unmount())
    store.filters = { tipo_prestazione_id: 4, offset: 20 }
    route.query = { tipo_prestazione_id: 'abc' }
    await monta()
    expect(store.filters).toEqual({ tipo_prestazione_id: 4, offset: 20 })
  })

  it('3) `pratica_id` + `flusso_id`: la pratica selezionata, nessuna chiamata per il flusso', async () => {
    route.query = { pratica_id: '12', flusso_id: '30' }
    await monta()
    expect(store.selectedPraticaId).toBe(12)
    expect(getPraticaDiFlusso).not.toHaveBeenCalled()
    expect(route.query).toEqual({})
  })

  it('4) il solo `flusso_id`: la pratica si chiede al backend e si seleziona', async () => {
    getPraticaDiFlusso.mockResolvedValue({ pratica_id: 9 })
    route.query = { flusso_id: '30' }
    await monta()
    expect(getPraticaDiFlusso).toHaveBeenCalledWith(30)
    expect(store.selectedPraticaId).toBe(9)
  })

  it('5) al rientro senza link il percorso della pratica selezionata si rilegge (D18)', async () => {
    const vista = await monta()
    store.selectedPraticaId = 5
    await flushPromises()
    store.loadPercorso.mockClear()
    await vista.esci()
    await vista.entra()
    expect(store.loadPercorso).toHaveBeenCalledTimes(1)
    expect(store.loadPercorso).toHaveBeenCalledWith(5)
  })

  // ⚠️ Un link che arriva salta `alRientro` (vale come rinfresco): se non apre
  //    una pratica, il percorso a video lo rilegge il gestore. Il caso: la
  //    lente della home (`?tipo_prestazione_id=`), e un flusso del bersaglio
  //    che il backend non trova.
  it('5-bis) un rientro col link che non apre una pratica rilegge lo stesso il percorso (D18)', async () => {
    const vista = await monta()
    store.selectedPraticaId = 5
    await flushPromises()
    store.loadPercorso.mockClear()
    await vista.esci()
    route.query = { tipo_prestazione_id: '7' }
    await vista.entra()
    expect(store.loadPercorso).toHaveBeenCalledTimes(1)
    expect(store.loadPercorso).toHaveBeenCalledWith(5)

    store.loadPercorso.mockClear()
    getPraticaDiFlusso.mockResolvedValue(null)
    await vista.esci()
    route.query = { flusso_id: '30' }
    await vista.entra()
    expect(store.loadPercorso).toHaveBeenCalledTimes(1)
    expect(store.loadPercorso).toHaveBeenCalledWith(5)
  })

  it('6) la vista dichiara lo store di casa', async () => {
    await monta()
    expect(usePraticheStore).toHaveBeenCalledWith({ diCasa: true })
  })

  it('7) un gesto su uno step annuncia che la pratica e\' cambiata', async () => {
    const annunci = vi.fn()
    const smetti = useTabEvents().onDataChanged((e) => annunci(e.entityType, e.entityId))
    await monta()
    store.selectedPraticaId = 12
    await flushPromises()
    const vista = montati.at(-1)
    vista.findComponent(FlussoDrawer).vm.$emit('saved')
    await flushPromises()
    expect(annunci.mock.calls).toEqual([[TAB_ENTITIES.PRATICA, 12]])
    createFlusso.mockResolvedValue({ flusso_id: 30 })
    getFlusso.mockResolvedValue({ id: 30 })
    vista.findComponent(PraticaPercorso).vm.$emit('create-flusso', 4)
    await flushPromises()
    expect(annunci).toHaveBeenCalledTimes(2)
    smetti()
  })

  it('8) il clic su una riga legge il percorso una volta sola', async () => {
    await monta()
    const lista = montati.at(-1).findComponent(PraticheSearchTable)
    lista.vm.$emit('row-click', { id: 5 })
    await flushPromises()
    expect(store.loadPercorso.mock.calls).toEqual([[5]])
    lista.vm.$emit('row-click', { id: 5 })
    await flushPromises()
    expect(store.loadPercorso.mock.calls).toEqual([[5], [5]])
  })

  it('9) una risposta in ritardo non mostra un\'altra pratica', async () => {
    await monta()
    const vista = montati.at(-1)
    const risposte = {}
    store.loadPercorso.mockImplementation((id) => new Promise((ok) => { risposte[id] = ok }))
    try {
      const lista = vista.findComponent(PraticheSearchTable)
      lista.vm.$emit('row-click', { id: 5 })
      await nextTick()
      lista.vm.$emit('row-click', { id: 6 })
      await nextTick()
      risposte[5]([{ template_flusso_id: 50 }])
      await flushPromises()
      expect(vista.findComponent(PraticaScheda).exists()).toBe(false)
      risposte[6]([{ template_flusso_id: 60 }])
      await flushPromises()
      expect(vista.findComponent(PraticaScheda).vm.$attrs.pratica.id).toBe(6)
      expect(vista.findComponent(PraticaPercorso).vm.$attrs.percorso).toEqual([{ template_flusso_id: 60 }])
    } finally {
      store.loadPercorso.mockImplementation(async () => [])
    }
  })

  it('10) la pratica appena creata diventa quella selezionata', async () => {
    await monta()
    store.selectedPraticaId = 5
    await flushPromises()
    store.loadPercorso.mockClear()
    const vista = montati.at(-1)
    vista.findComponent(PraticheSearchTable).vm.$emit('new')
    await nextTick()
    vista.findComponent(PraticaDrawer).vm.$emit('saved', { id: 8 })
    await flushPromises()
    expect(store.selectedPraticaId).toBe(8)
    expect(store.loadPercorso.mock.calls).toEqual([[8]])
    expect(vista.findComponent(PraticaDrawer).vm.$attrs.visible).toBe(false)
  })

  it('11) con modifiche non salvate, cambiare pratica o chiuderla chiede prima', async () => {
    await monta()
    store.selectedPraticaId = 5
    await flushPromises()
    sporca.value = true
    const vista = montati.at(-1)
    vista.findComponent(PraticheSearchTable).vm.$emit('row-click', { id: 6 })
    expect(store.selectedPraticaId).toBe(5)
    chiedi.mock.calls[0][0]()
    await flushPromises()
    expect(store.selectedPraticaId).toBe(6)
    vista.find('[data-test="chiudi-pratica"]').trigger('click')
    await flushPromises()
    expect(store.selectedPraticaId).toBe(6)
    chiedi.mock.calls[1][0]()
    await flushPromises()
    expect(store.selectedPraticaId).toBeNull()
    expect(vista.findComponent(PraticaScheda).exists()).toBe(false)
  })

  it('12) una pratica che non si puo\' leggere non lascia un riquadro vuoto', async () => {
    await monta()
    store.fetchDetail.mockResolvedValueOnce(null)
    store.selectedPraticaId = 5
    await flushPromises()
    expect(store.selectedPraticaId).toBeNull()
  })

  it('13) la scheda che chiede di rileggere rilegge pratica e percorso', async () => {
    await monta()
    store.selectedPraticaId = 5
    await flushPromises()
    montati.at(-1).findComponent(PraticaScheda).vm.$attrs.onRicarica()
    await flushPromises()
    expect(store.fetchDetail.mock.calls).toEqual([[5], [5]])
    expect(store.loadPercorso.mock.calls).toEqual([[5], [5]])
  })
})
