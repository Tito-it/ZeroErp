// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il regime fiscale che il fornitore HA GIA', nella tendina del
//        `FornitoreDrawer` in modifica: la voce viene dal dettaglio col BB
//        `voceDalDettaglio` (forma `VOCE_REGIME_FISCALE`, 2026-12-01), cosi'
//        un regime spento dopo la scelta resta leggibile.
// Note: si monta il drawer vero; sono finti i contorni: lo store, la nascita
//       del ruolo (BB `useNascitaRuolo`, provato nel suo spec; qui serve solo
//       la modifica), il lettore dei codici, il guscio e le tendine.
//
// Indice test:
//  1. il dettaglio col regime: la voce porta codice interno (il valore),
//     codice a video e descrizione, distinti
//  2. fornitore senza regime (un privato): nessuna voce
//  3. creazione senza azienda di lavoro: «Salva» spento anche col soggetto;
//     con l'azienda acceso (il fornitore e' una riga per azienda)
//  4. modifica: l'azienda della riga, dal dettaglio
//  5. creazione: la valuta proposta dal backend, senza sembrare una modifica;
//     non sopra una scelta dell'operatore
//  6. la scheda di A arriva dopo che si e' aperta B: resta B (gara)
//  7. la scheda di B non si legge: niente dati di A a video, «Salva» spento
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, ref } from 'vue'
import { flushPromises } from '@vue/test-utils'

const fetchDetail = vi.fn()
vi.mock('../stores/fornitori', () => ({
  useFornitoriStore: () => ({ fetchDetail: (...a) => fetchDetail(...a), update: vi.fn(), create: vi.fn() }),
}))
const nascitaFinta = {}
vi.mock('../composables/useNascitaRuolo', () => ({
  useNascitaRuolo: (_tipo, { perAzienda = false } = {}) => Object.assign(nascitaFinta, {
    perAzienda, azienda: ref(5), senzaAzienda: ref(false),
    soggetto: ref(null), inAttesa: ref(false),
    fotografia: () => ({}), reset: () => {}, avvia: () => {},
    contattoValido: () => true, payload: () => ({}), motivoPermesso: ref(undefined),
  }),
}))
const getFornitoreFormDefaults = vi.fn(async () => ({ data: { data: { valuta_id: null } } }))
vi.mock('../api/anagrafiche', () => ({
  getFornitoreFormDefaults: (...a) => getFornitoreFormDefaults(...a),
}))
vi.mock('../../core/composables/useCodiceField', () => ({
  useCodiceField: () => ({ loaded: ref(true), load: () => Promise.resolve(), isEditable: ref(false) }),
}))

const { monta } = await import('../../../test/montaggio')
const { default: FornitoreDrawer } = await import('./FornitoreDrawer.vue')

const AppDrawerFinto = defineComponent({
  name: 'AppDrawerFinto',
  props: { saveDisabled: Boolean, modificato: Boolean },
  setup: (_, { slots }) => () => h('div', [slots.default?.()]),
})
const LookupSelectFinta = defineComponent({
  name: 'LookupSelectFinta',
  props: {
    modelValue: { type: null, default: null },
    rel: { type: String, default: '' },
    voceCorrente: { type: Object, default: null },
  },
  render: () => null,
})
const AziendaFinta = defineComponent({
  name: 'AziendaFinta',
  props: { nascita: { type: Object, default: null }, dettaglio: { type: Object, default: null } },
  render: () => null,
})
const Vuoto = defineComponent({ render: () => null })

async function apri(props) {
  const w = monta(FornitoreDrawer, { visible: false, ...props }, {
    global: {
      stubs: {
        AppDrawer: AppDrawerFinto,
        LookupSelect: LookupSelectFinta,
        SoggettoPreviewBadges: Vuoto,
        NascitaSoggettoSezione: Vuoto,
        SceltaSoggettoResolver: Vuoto,
        NascitaRecapitiSezione: Vuoto,
        NascitaAziendaCampo: AziendaFinta,
      },
    },
  })
  await w.setProps({ visible: true })
  await flushPromises()
  return w
}

async function voceRegime(dettaglio) {
  fetchDetail.mockResolvedValue({ id: 5, ...dettaglio })
  const w = await apri({ mode: 'edit', fornitoreId: 5 })
  return w.findAllComponents(LookupSelectFinta)
    .find((s) => s.props('rel') === 'config.regimi_fiscali')
}

describe('FornitoreDrawer — il regime fiscale che il fornitore ha', () => {
  // Le graffe: un mock RESTITUITO, Vitest lo chiamerebbe a fine prova.
  beforeEach(() => { fetchDetail.mockReset() })

  it('1. la voce dal dettaglio: codice interno, codice a video e descrizione distinti', async () => {
    // Costruito apposta con codice e codice interno diversi: nel seed coincidono.
    const tendina = await voceRegime({
      regime_fiscale_rf: 'RF93',
      regime_fiscale_codice: 'E2E-RF93',
      regime_fiscale_descrizione: 'Regime di prova',
    })
    expect(tendina.props('modelValue')).toBe('RF93')
    expect(tendina.props('voceCorrente')).toEqual({
      codice_interno: 'RF93', codice: 'E2E-RF93', descrizione: 'Regime di prova',
    })
  })

  it('2. fornitore senza regime: nessuna voce', async () => {
    const tendina = await voceRegime({ regime_fiscale_rf: null })
    expect(tendina.props('voceCorrente')).toBeNull()
  })
})

describe('FornitoreDrawer — una riga per azienda', () => {
  it('3. creazione senza azienda di lavoro: «Salva» spento anche col soggetto', async () => {
    const w = await apri({ mode: 'create', fornitoreId: null })
    nascitaFinta.soggetto.value = { id: 'u-1' }
    nascitaFinta.senzaAzienda.value = true
    await flushPromises()
    const drawer = w.findComponent(AppDrawerFinto)
    expect(drawer.props('saveDisabled')).toBe(true)
    nascitaFinta.senzaAzienda.value = false
    await flushPromises()
    expect(drawer.props('saveDisabled')).toBe(false)
    expect(w.findComponent(AziendaFinta).props('nascita').perAzienda).toBe(true)
    expect(w.findComponent(AziendaFinta).props('dettaglio')).toBeNull()
  })

  it('4. modifica: l\'azienda della riga, dal dettaglio', async () => {
    fetchDetail.mockResolvedValue({ id: 5, emittente_ragione_sociale: 'Azienda A' })
    const w = await apri({ mode: 'edit', fornitoreId: 5 })
    expect(w.findComponent(AziendaFinta).props('dettaglio').emittente_ragione_sociale).toBe('Azienda A')
  })

  const valuta = (w) => w.findAllComponents(LookupSelectFinta).find((c) => c.props('rel') === 'config.valute')

  it('5. creazione: la valuta proposta, non una modifica; mai sopra una scelta', async () => {
    getFornitoreFormDefaults.mockResolvedValueOnce({ data: { data: { valuta_id: 7 } } })
    let w = await apri({ mode: 'create', fornitoreId: null })
    nascitaFinta.soggetto.value = { id: 'u-1' }
    await flushPromises()
    expect(valuta(w).props('modelValue')).toBe(7)
    expect(w.findComponent(AppDrawerFinto).props('modificato')).toBe(false)

    let rispondi
    getFornitoreFormDefaults.mockImplementationOnce(() => new Promise((r) => { rispondi = r }))
    w = await apri({ mode: 'create', fornitoreId: null })
    nascitaFinta.soggetto.value = { id: 'u-1' }
    await flushPromises()
    valuta(w).vm.$emit('update:modelValue', 9)
    rispondi({ data: { data: { valuta_id: 7 } } })
    await flushPromises()
    expect(valuta(w).props('modelValue')).toBe(9)
  })
})

describe('FornitoreDrawer — da una scheda all\'altra', () => {
  // Le graffe: un mock RESTITUITO, Vitest lo chiamerebbe a fine prova.
  beforeEach(() => { fetchDetail.mockReset() })
  const regime = (w) => w.findAllComponents(LookupSelectFinta)
    .find((c) => c.props('rel') === 'config.regimi_fiscali').props('modelValue')
  const passaAllaSei = async (w) => {
    await w.setProps({ visible: false })
    await w.setProps({ visible: true, fornitoreId: 6 })
    await flushPromises()
  }

  it('6. la risposta di A in ritardo non copre B', async () => {
    let arrivaA
    fetchDetail.mockImplementation((id) => (id === 5
      ? new Promise((r) => { arrivaA = r })
      : Promise.resolve({ id: 6, regime_fiscale_rf: 'RF06' })))
    const w = await apri({ mode: 'edit', fornitoreId: 5 })
    expect(w.findComponent(AppDrawerFinto).props('saveDisabled')).toBe(true)
    await passaAllaSei(w)
    arrivaA({ id: 5, regime_fiscale_rf: 'RF05' })
    await flushPromises()
    expect(regime(w)).toBe('RF06')
    expect(w.findComponent(AppDrawerFinto).props('saveDisabled')).toBe(false)
  })

  it('7. B non si legge: niente dati di A, «Salva» spento', async () => {
    fetchDetail.mockImplementation((id) => (id === 5
      ? Promise.resolve({ id: 5, regime_fiscale_rf: 'RF05' })
      : Promise.reject({ response: { status: 500, data: { error: { code: 'E_X', message: 'no' } } } })))
    const w = await apri({ mode: 'edit', fornitoreId: 5 })
    expect(regime(w)).toBe('RF05')
    await passaAllaSei(w)
    expect(regime(w)).toBeNull()
    expect(w.findComponent(AppDrawerFinto).props('saveDisabled')).toBe(true)
    expect(w.findComponent(AppDrawerFinto).props('modificato')).toBe(false)
  })
})
