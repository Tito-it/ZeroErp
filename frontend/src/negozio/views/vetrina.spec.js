// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la vetrina del negozio, lato operatore: chi puo' scrivere quale riga,
//        e che cosa parte verso il backend.
// Note: si montano le viste e i drawer veri; finti le API, lo scaffolding
//       della pagina, la lista ridotta al kebab e il chrome del drawer.
//
// Indice test:
//   1) il gesto di riga: togli o rimetti; spento col motivo sulla riga comune
//      per chi non e' amministratore; assente in sola lettura
//   2) togliere dalla vendita riscrive la riga con la SUA azienda
//   3) una riga nuova: il picker chiede gli articoli del documento
//      `ARTICOLO_VENDIBILE`; le categorie dell'azienda su cui si lavora; «comune»
//      le richiede, spegne l'omaggio e toglie le categorie non ammesse
//   4) una riga che c'e' gia': articolo e azienda fermi, e la sua azienda nel corpo;
//      la categoria spenta resta sulla riga; se le categorie non si leggono,
//      il salvataggio non le tocca
//   5) le categorie: il drawer scrive i quattro campi; «Disattiva» li rimanda
//      tutti; la categoria comune e' ferma per chi non e' amministratore
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'
import MultiSelect from 'primevue/multiselect'
import ToggleSwitch from 'primevue/toggleswitch'

const api = vi.hoisted(() => ({
  listVetrina: vi.fn(), scriviVendibile: vi.fn(), listCategorie: vi.fn(), creaCategoria: vi.fn(),
  modificaCategoria: vi.fn(), listCategorieSceglibili: vi.fn(),
}))
const reload = vi.fn()
const conferma = vi.hoisted(() => vi.fn())
vi.mock('../api', () => api)
vi.mock('../../core/composables/useListaConfigurabilePage', async () => {
  const { ref: r } = await import('vue')
  return {
    useListaConfigurabilePage: () => ({
      searchText: r(''), applyFilters: vi.fn(), onPage: vi.fn(), onSort: vi.fn(), reload,
      paginatorProps: {}, tablePage: 1, listaRef: r(null), dirty: r(false),
      onConfigLoaded: vi.fn(), pageActions: [], perimetroBloccato: r(false),
    }),
  }
})
vi.mock('../../core/composables/useConfirmAction', () => ({
  useConfirmAction: () => ({ confirmAction: conferma }),
}))
vi.mock('../../core/composables/useNotify', () => ({
  useNotify: () => ({ success: vi.fn(), error: vi.fn(), warn: vi.fn(), systemError: vi.fn(), errorConAzioni: vi.fn() }),
}))

const { monta } = await import('../../../test/montaggio')
const { utenteConPermessi } = await import('../../../test/permessi')
const { nellaScheda } = await import('../../core/stores/storeDellaScheda')
const { useCategorieNegozioStore, useVetrinaStore } = await import('../stores/vetrina')
const { default: CategoriaDrawer } = await import('../components/CategoriaDrawer.vue')
const { default: VendibileDrawer } = await import('../components/VendibileDrawer.vue')
const { default: CategorieView } = await import('./CategorieView.vue')
const { default: VetrinaView } = await import('./VetrinaView.vue')

const risposta = (data) => ({ data: { data } })
const Lista = defineComponent({
  props: { rows: { type: Array, default: () => [] } },
  setup: (p, { slots }) => () => h('div', p.rows.map((r) => h('div', [slots.actions?.({ data: r })]))),
})
const Kebab = defineComponent({
  name: 'RowActionsMenu',
  props: { row: { type: Object, default: null }, actions: { type: Array, default: () => [] } },
  render: () => null,
})
const Lookup = defineComponent({
  name: 'ArticoloLookup',
  props: {
    modelValue: { type: Object, default: null },
    documento: { type: String, default: null }, documentoId: { type: Number, default: null },
  },
  emits: ['update:modelValue'],
  render: () => null,
})
// Il drawer senza il chrome: il corpo sempre a video, e le prop che il test guarda.
const Drawer = defineComponent({
  name: 'AppDrawer',
  props: { modificato: Boolean, saveDisabled: Boolean, action: { type: String, default: '' } },
  emits: ['save', 'update:visible'],
  setup: (_p, { slots }) => () => h('div', slots.default?.()),
})
const stubs = {
  ListaConfigurabile: Lista, RowActionsMenu: Kebab, PageActionsBar: true, ArticoloLookup: Lookup, AppDrawer: Drawer,
}
const vendibile = (id, extra = {}) => ({
  id, articolo_vendibile_id: id, articolo_id: `art-${id}`, articolo_codice: `A${id}`, articolo_descrizione: 'Valvola',
  emittente_soggetto_ruolo_id: 40, emittente_ragione_sociale: 'Acme Srl', generale: false, vendibile: true,
  omaggio: false, categoria_ids: [], ...extra,
})
const categoria = (id, extra = {}) => ({
  id, categoria_id: id, codice: `C${id}`, descrizione: `Categoria ${id}`, ordine: id, attivo: true,
  emittente_soggetto_ruolo_id: 40, emittente_ragione_sociale: 'Acme Srl', generale: false, ...extra,
})
const COMUNE = { emittente_soggetto_ruolo_id: null, emittente_ragione_sociale: null, generale: true }

const kebab = (w, id) => w.findAllComponents({ name: 'RowActionsMenu' }).find((k) => k.props('row').id === id)
const salva = (w) => w.findComponent({ name: 'AppDrawer' }).vm.$emit('save')

function apriVetrina({ superAdmin = false, livello = 'TUTTO' } = {}) {
  utenteConPermessi({ aree: { shop: livello }, superAdmin })
  const w = monta(VetrinaView, {}, { global: { stubs } })
  nellaScheda(null, () => useVetrinaStore()).items = [
    vendibile(1), vendibile(2, { vendibile: false, omaggio: true }), vendibile(3, COMUNE),
  ]
  return w
}

describe('negozio: la vetrina dell\'operatore', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    reload.mockReset()
    conferma.mockReset()
    Object.values(api).forEach((f) => f.mockReset().mockResolvedValue(risposta({ results: [] })))
  })

  it('1) il gesto di riga', async () => {
    const w = apriVetrina()
    await flushPromises()
    const gesto = (id) => kebab(w, id).props('actions').find((a) => a.key === 'vendita')
    expect(gesto(1)).toMatchObject({ label: 'shop.vetrina.togli', visible: true, disabled: false })
    expect(gesto(2).label).toBe('shop.vetrina.metti')
    expect(gesto(3)).toMatchObject({ disabled: true, tooltip: 'shop.vetrina.comune_solo_amministratore' })

    setActivePinia(createPinia())
    const amministratore = apriVetrina({ superAdmin: true })
    await flushPromises()
    expect(kebab(amministratore, 3).props('actions')[0].disabled).toBe(false)

    setActivePinia(createPinia())
    const lettore = apriVetrina({ livello: 'LETTURA' })
    await flushPromises()
    expect(kebab(lettore, 1).props('actions')[0].visible).toBe(false)
  })

  it('2) togliere dalla vendita riscrive la riga con la sua azienda', async () => {
    const w = apriVetrina()
    await flushPromises()
    reload.mockClear()
    await kebab(w, 2).props('actions')[0].command()
    expect(api.scriviVendibile).toHaveBeenCalledWith({
      articolo_id: 'art-2', generale: false, emittente_soggetto_ruolo_id: 40, vendibile: true, omaggio: true,
    })
    expect(reload).toHaveBeenCalledTimes(1)
  })

  it('3) una riga nuova', async () => {
    utenteConPermessi({ aree: { shop: 'TUTTO' }, superAdmin: true })
    api.listCategorieSceglibili.mockImplementation(async (params) => risposta({
      results: params.generale
        ? [{ categoria_id: 9, descrizione: 'Comune' }]
        : [{ categoria_id: 5, descrizione: 'Tubi' }, { categoria_id: 9, descrizione: 'Comune' }],
    }))
    const w = monta(VendibileDrawer, { visible: false, riga: null }, { global: { stubs } })
    await w.setProps({ visible: true })
    await flushPromises()
    expect(api.listCategorieSceglibili).toHaveBeenLastCalledWith({})
    expect(w.findComponent({ name: 'AppDrawer' }).props('saveDisabled')).toBe(true)
    // Gli articoli li giudica il DB, con la regola del salvataggio: il
    // documento della vetrina, senza una testata.
    expect(w.findComponent(Lookup).props()).toMatchObject({ documento: 'ARTICOLO_VENDIBILE', documentoId: null })

    w.findComponent(Lookup).vm.$emit('update:modelValue', { id: 'art-7' })
    w.findComponent(MultiSelect).vm.$emit('update:modelValue', [5, 9])
    const [generale, , omaggio] = w.findAllComponents(ToggleSwitch)
    omaggio.vm.$emit('update:modelValue', true)
    await flushPromises()
    salva(w)
    await flushPromises()
    expect(api.scriviVendibile).toHaveBeenLastCalledWith({
      articolo_id: 'art-7', generale: false, vendibile: true, omaggio: true, categoria_ids: [5, 9],
    })

    // «Comune a tutte»: le sole categorie comuni, e niente omaggio.
    await w.setProps({ visible: false })
    await w.setProps({ visible: true })
    await flushPromises()
    w.findComponent(Lookup).vm.$emit('update:modelValue', { id: 'art-7' })
    w.findComponent(MultiSelect).vm.$emit('update:modelValue', [5, 9])
    w.findAllComponents(ToggleSwitch)[2].vm.$emit('update:modelValue', true)
    generale.vm.$emit('update:modelValue', true)
    generale.vm.$emit('change')
    await flushPromises()
    expect(api.listCategorieSceglibili).toHaveBeenLastCalledWith({ generale: true })
    salva(w)
    await flushPromises()
    expect(api.scriviVendibile).toHaveBeenLastCalledWith({
      articolo_id: 'art-7', generale: true, vendibile: true, omaggio: false, categoria_ids: [9],
    })
  })

  it('4) una riga che c\'e\' gia\'', async () => {
    utenteConPermessi({ aree: { shop: 'TUTTO' } })
    api.listCategorieSceglibili.mockResolvedValue(risposta({ results: [{ categoria_id: 5, descrizione: 'Tubi' }] }))
    // La 6 e' stata spenta: non si sceglie piu', ma resta sulla riga, e il
    // drawer lo dice. Riaccesa, ritrova l'articolo.
    const riga = vendibile(1, { categoria_ids: [5, 6] })
    const w = monta(VendibileDrawer, { visible: false, riga }, { global: { stubs } })
    await w.setProps({ visible: true })
    await flushPromises()
    expect(api.listCategorieSceglibili).toHaveBeenLastCalledWith({ emittente_soggetto_ruolo_id: 40 })
    expect(w.findComponent(Lookup).exists()).toBe(false)
    expect(w.text()).toContain('Acme Srl')
    // Nessuna modifica di chi guarda: uscire non chiede conferma.
    expect(w.findComponent({ name: 'AppDrawer' }).props('modificato')).toBe(false)
    w.findAllComponents(ToggleSwitch)[0].vm.$emit('update:modelValue', false)
    await flushPromises()
    salva(w)
    await flushPromises()
    expect(api.scriviVendibile).toHaveBeenLastCalledWith({
      articolo_id: 'art-1', generale: false, emittente_soggetto_ruolo_id: 40, vendibile: false, omaggio: false,
      categoria_ids: [5, 6],
    })
    expect(w.findComponent(MultiSelect).props('modelValue')).toEqual([5])
    expect(w.text()).toContain('shop.vetrina.hint_categorie_spente')

    // La lettura delle categorie fallisce: la scelta e' ferma, e il corpo
    // parte senza `categoria_ids`, cosi' il backend le lascia come sono.
    api.listCategorieSceglibili.mockRejectedValue({ response: { status: 500, data: {} } })
    const cieca = monta(VendibileDrawer, { visible: false, riga }, { global: { stubs } })
    await cieca.setProps({ visible: true })
    await flushPromises()
    expect(cieca.findComponent(MultiSelect).props('disabled')).toBe(true)
    cieca.findAllComponents(ToggleSwitch)[0].vm.$emit('update:modelValue', false)
    await flushPromises()
    salva(cieca)
    await flushPromises()
    expect(api.scriviVendibile).toHaveBeenLastCalledWith({
      articolo_id: 'art-1', generale: false, emittente_soggetto_ruolo_id: 40, vendibile: false, omaggio: false,
    })
    api.listCategorieSceglibili.mockResolvedValue(risposta({ results: [] }))

    const ferma = monta(VendibileDrawer, {
      visible: false, riga: vendibile(3, COMUNE), motivoFermo: 'La cambia un amministratore',
    }, { global: { stubs } })
    await ferma.setProps({ visible: true })
    await flushPromises()
    expect(ferma.findComponent({ name: 'AppDrawer' }).props('saveDisabled')).toBe(true)
    expect(ferma.text()).toContain('La cambia un amministratore')
    expect(ferma.text()).toContain('shop.vetrina.tutte_le_aziende')
  })

  it('5) le categorie', async () => {
    utenteConPermessi({ aree: { shop: 'TUTTO' } })
    api.creaCategoria.mockResolvedValue(risposta({ categoria_id: 8 }))
    api.modificaCategoria.mockResolvedValue(risposta({ categoria_id: 1 }))
    const nuova = monta(CategoriaDrawer, { visible: false, categoria: null }, { global: { stubs } })
    await nuova.setProps({ visible: true })
    const [codice, nome] = nuova.findAll('input[type="text"]')
    await codice.setValue(' tubi ')
    expect(nuova.findComponent({ name: 'AppDrawer' }).props('saveDisabled')).toBe(true)
    await nome.setValue('Tubi e raccordi')
    salva(nuova)
    await flushPromises()
    expect(api.creaCategoria).toHaveBeenCalledWith({
      codice: 'tubi', descrizione: 'Tubi e raccordi', ordine: 0, attivo: true, generale: false,
    })

    const esistente = monta(CategoriaDrawer, { visible: false, categoria: categoria(1) }, { global: { stubs } })
    await esistente.setProps({ visible: true })
    await esistente.findAll('input[type="text"]')[1].setValue('Nome nuovo')
    salva(esistente)
    await flushPromises()
    expect(api.modificaCategoria).toHaveBeenLastCalledWith(1, { codice: 'C1', descrizione: 'Nome nuovo', ordine: 1, attivo: true })

    // «Disattiva» dalla lista: il verbo vuole i quattro campi, gli altri sono quelli della riga.
    const w = monta(CategorieView, {}, { global: { stubs } })
    nellaScheda(null, () => useCategorieNegozioStore()).items = [categoria(1), categoria(2, COMUNE)]
    await flushPromises()
    const [disattiva] = kebab(w, 1).props('actions').filter((a) => a.visible !== false)
    disattiva.command()
    await conferma.mock.calls[0][0].onAccept()
    expect(api.modificaCategoria).toHaveBeenLastCalledWith(1, { codice: 'C1', descrizione: 'Categoria 1', ordine: 1, attivo: false })
    expect(reload).toHaveBeenCalled()
    for (const azione of kebab(w, 2).props('actions')) {
      expect(azione).toMatchObject({ disabled: true, tooltip: 'shop.categorie.comune_solo_amministratore' })
    }
  })
})
