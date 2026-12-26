// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Il soggetto SENZA natura si completa dalla scheda (D-R-36 di
//        brief-db-reseller §6.6.10): il PATCH porta la natura scelta e toglie
//        il nome dell'altra famiglia. Una ragione sociale rimasta su una
//        persona fisica vincerebbe su cognome e nome, e il form non la mostra.
// Note: si monta il drawer vero; finti le API, lo store e i form figli.
//
// Indice test:
//  1. da nessuna natura a persona fisica: ragione sociale a null
//  2. da nessuna natura a persona giuridica: cognome e nome a null
//  3. fra due nature della stessa famiglia: niente si toglie
//  4. senza scegliere la natura il resto si salva, e i nomi non si tolgono
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

const store = vi.hoisted(() => ({ fetchDetail: vi.fn(), update: vi.fn() }))
vi.mock('../stores/soggetti', () => ({ useSoggettiStore: () => store }))
// Ogni lettura di catalogo: vuota, tranne le nature.
const api = vi.hoisted(() => ({ getMotivi: vi.fn(), tipi: [] }))
const legge = vi.hoisted(() => async (url) => ({
  data: { data: { results: url?.endsWith('/lookup/tipi-soggetto-dettaglio/') ? api.tipi : [] } },
}))
vi.mock('../../core/api', () => ({ default: { get: vi.fn(legge), post: vi.fn(legge) } }))
vi.mock('../api/anagrafiche', async (originale) => ({
  ...(await originale()),
  getMotiviCambioNatura: api.getMotivi,
}))
vi.mock('vue-router', () => ({ useRoute: () => ({ query: {}, fullPath: '/' }), useRouter: () => ({}) }))

const { monta } = await import('../../../test/montaggio')
const { utenteConPermessi } = await import('../../../test/permessi')
const { default: SoggettoDrawer } = await import('./SoggettoDrawer.vue')

const Guscio = defineComponent({
  name: 'AppDrawer', emits: ['save'], setup: (_, { slots }) => () => h('div', slots.default?.()),
})
const Form = defineComponent({ name: 'SoggettoForm', props: ['form'], render: () => null })
const Vuoto = defineComponent({ render: () => null })
const STUB = Object.fromEntries([
  'ContattoForm', 'IndirizzoSoggettoForm', 'DatiSocietariForm', 'IndirizziSoggettoDrawer', 'IndirizziMancantiForm',
  'ContattiSoggettoDrawer', 'ContiBancariDrawer', 'TitoliIvaSoggettoDrawer',
].map(n => [n, Vuoto]))

// Gli id sono del test, non del seed.
const PRIVATO = 1
const DITTA = 2
const ENTE = 3
const TIPI = [
  { id: PRIVATO, natura_soggetto: 'PF' }, { id: DITTA, natura_soggetto: 'PF' }, { id: ENTE, natura_soggetto: 'ENTE' },
]

async function salva(dettaglio, scelte) {
  store.fetchDetail.mockResolvedValue({ id: 'u-1', codice_fiscale: 'X', contatti: [], indirizzi: [], ...dettaglio })
  const w = monta(SoggettoDrawer, { visible: false, mode: 'edit', itemId: 'u-1' }, {
    global: { stubs: { ...STUB, AppDrawer: Guscio, SoggettoForm: Form } },
  })
  await w.setProps({ visible: true })
  await flushPromises()
  Object.assign(w.findComponent(Form).props('form'), scelte)
  await flushPromises()
  w.findComponent(Guscio).vm.$emit('save')
  await flushPromises()
  return store.update.mock.calls[0]?.[1]
}

describe('SoggettoDrawer: il soggetto senza natura si completa', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    utenteConPermessi({ aree: { anagrafiche: 'TUTTO' }, oggetti: {} })
    store.fetchDetail.mockReset()
    store.update.mockReset().mockResolvedValue({ data: { data: { updated: true } } })
    api.tipi = TIPI
    api.getMotivi.mockReset().mockResolvedValue({ data: { data: { motivi: [], indirizzi_mancanti: [] } } })
  })

  it('persona fisica: la ragione sociale di prima si toglie', async () => {
    const corpo = await salva(
      { tipo_soggetto_dettaglio_id: null, ragione_sociale: 'Rossi Ada' },
      { tipo_soggetto_dettaglio_id: PRIVATO, cognome: 'Rossi', nome: 'Ada' },
    )
    expect(corpo).toMatchObject({
      tipo_soggetto_dettaglio_id: PRIVATO, cognome: 'Rossi', nome: 'Ada', ragione_sociale: null,
    })
  })

  it('persona giuridica: cognome e nome di prima si tolgono', async () => {
    const corpo = await salva(
      { tipo_soggetto_dettaglio_id: null, cognome: 'Rossi', nome: 'Ada' },
      { tipo_soggetto_dettaglio_id: ENTE, ragione_sociale: 'Ente Rossi' },
    )
    expect(corpo).toMatchObject({
      tipo_soggetto_dettaglio_id: ENTE, ragione_sociale: 'Ente Rossi', cognome: null, nome: null,
    })
  })

  it('fra due nature della stessa famiglia niente si toglie', async () => {
    const corpo = await salva(
      { tipo_soggetto_dettaglio_id: PRIVATO, cognome: 'Rossi', nome: 'Ada' },
      { tipo_soggetto_dettaglio_id: DITTA },
    )
    expect(corpo.tipo_soggetto_dettaglio_id).toBe(DITTA)
    expect(corpo).not.toHaveProperty('ragione_sociale')
  })

  it('senza scegliere la natura il resto si salva, e i nomi non si tolgono', async () => {
    const corpo = await salva({ tipo_soggetto_dettaglio_id: null, ragione_sociale: 'Rossi' }, {})
    expect(corpo.ragione_sociale).toBe('Rossi')
    expect(corpo).not.toHaveProperty('tipo_soggetto_dettaglio_id')
    expect(corpo).not.toHaveProperty('cognome')
  })
})
