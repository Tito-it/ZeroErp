// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: I dati fiscali del soggetto nella scheda: i flag (Cliente PA, split
//        payment) e i titoli IVA, quando la natura non li ammette.
// Note: si monta il drawer vero; finti le API, lo store e i form figli.
//
// Indice test:
//  1. un flag a «Si'» si mostra anche se la natura non lo ammette, e resta a
//     video mentre lo si porta a No; a «No» su quella natura non si mostra
//  2. i titoli IVA: nascosti se la natura non ne ammette, a video se il
//     soggetto ne ha gia' uno
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'
import Select from 'primevue/select'

const fetchDetail = vi.hoisted(() => vi.fn())
vi.mock('../stores/soggetti', () => ({ useSoggettiStore: () => ({ fetchDetail }) }))
// Ogni lettura di catalogo: vuota.
const vuota = vi.hoisted(() => async () => ({ data: { data: { results: [] } } }))
const getMotivi = vi.hoisted(() => vi.fn())
vi.mock('../../core/api', () => ({ default: { get: vi.fn(vuota), post: vi.fn(vuota) } }))
vi.mock('../api/anagrafiche', async (originale) => ({
  ...(await originale()),
  getMotiviCambioNatura: getMotivi,
}))
vi.mock('vue-router', () => ({ useRoute: () => ({ query: {}, fullPath: '/' }), useRouter: () => ({}) }))

const { monta } = await import('../../../test/montaggio')
const { utenteConPermessi } = await import('../../../test/permessi')
const { default: SoggettoDrawer } = await import('./SoggettoDrawer.vue')

const Guscio = defineComponent({
  name: 'AppDrawer', props: ['saveDisabled'], setup: (_, { slots }) => () => h('div', slots.default?.()),
})
const Form = defineComponent({ name: 'SoggettoForm', props: ['form'], render: () => null })
const Vuoto = defineComponent({ render: () => null })
const STUB = Object.fromEntries([
  'ContattoForm', 'IndirizzoSoggettoForm', 'DatiSocietariForm', 'IndirizziSoggettoDrawer', 'IndirizziMancantiForm',
  'ContattiSoggettoDrawer', 'ContiBancariDrawer', 'TitoliIvaSoggettoDrawer',
].map(n => [n, Vuoto]))

const DETTAGLIO = { id: 'u-1', tipo_soggetto_dettaglio_id: 1, cognome: 'Rossi', nome: 'Ada', contatti: [], indirizzi: [] }
const PA = 'anagrafiche.soggetti.field_cliente_pa'
const SPLIT = 'anagrafiche.soggetti.field_split_payment'

async function apri(flag) {
  fetchDetail.mockResolvedValue({ ...DETTAGLIO, ...flag })
  utenteConPermessi({ aree: { anagrafiche: 'TUTTO' }, oggetti: {} })
  const w = monta(SoggettoDrawer, { visible: false, mode: 'edit', itemId: 'u-1' }, {
    global: { stubs: { ...STUB, AppDrawer: Guscio, SoggettoForm: Form } },
  })
  await w.setProps({ visible: true })
  await flushPromises()
  return w
}

// Nessuna natura in catalogo (le letture sono vuote): nessun flag e' ammesso.
describe('SoggettoDrawer: i flag fiscali che la natura non ammette', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    getMotivi.mockReset().mockResolvedValue({ data: { data: { motivi: [], indirizzi_mancanti: [] } } })
  })

  it('a No non si mostrano', async () => {
    const w = await apri({ cliente_pa: 'N', split_payment: 'N' })
    expect(w.text()).not.toContain(PA)
    expect(w.text()).not.toContain(SPLIT)
  })

  it.each([
    ['cliente_pa', PA, SPLIT],
    ['split_payment', SPLIT, PA],
  ])('%s a Si\' si mostra, e resta a video portandolo a No', async (campo, suo, altro) => {
    const w = await apri({ cliente_pa: 'N', split_payment: 'N', [campo]: 'S' })
    expect(w.text()).toContain(suo)
    expect(w.text()).not.toContain(altro)
    const scelta = w.findAllComponents(Select).find(s => s.props('modelValue') === 'S')
    scelta.vm.$emit('update:modelValue', 'N')
    await flushPromises()
    expect(w.findComponent(Form).props('form')[campo]).toBe('N')
    expect(w.text()).toContain(suo)
  })
})

describe('SoggettoDrawer: i titoli IVA che la natura non ammette', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    getMotivi.mockReset().mockResolvedValue({ data: { data: { motivi: [], indirizzi_mancanti: [] } } })
  })

  it.each([
    ['senza titoli: la sezione non c\'e\'', [], false],
    ['con un titolo gia\' registrato: resta a video', [{ id: 7, tipo_descrizione: 'Agevolazione', attivo: false }], true],
  ])('%s', async (_, titoli, atteso) => {
    const w = await apri({ titoli_iva: titoli })
    expect(w.text().includes('anagrafiche.titoli_iva.titolo_lista')).toBe(atteso)
  })
})
