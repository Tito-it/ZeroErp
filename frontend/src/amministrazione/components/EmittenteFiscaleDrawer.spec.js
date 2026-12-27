// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il ritiro dell'azienda nel drawer dell'emittente (giro T12 di
//        brief-db-revisione-anagrafiche, §27.7 (1)): «Ritirato dal»
//        (`obsoleto_dal`) viaggia nella PATCH come 'YYYY-MM-DD', e vuoto
//        viaggia `null`, che TOGLIE il ritiro (la riapertura). Un'azienda non
//        nasce ritirata: in creazione il campo non c'e' e la chiave non parte.
// Note: si monta il drawer vero; sono finti solo i contorni — lo store, il
//       guscio `AppDrawer` (rende il corpo e un Salva che emette `save`) e i
//       componenti figli che parlano col backend per conto loro.
//
// Indice test:
//   1) modifica, data scelta: la PATCH porta 'YYYY-MM-DD'
//   2) modifica, ritirata e data tolta: la PATCH porta `obsoleto_dal: null`
//   3) modifica senza toccarla: la data scritta riparte uguale
//   4) creazione: niente campo, niente chiave
//   5) creazione: si vede la sola ricerca, il drawer si apre dopo la scelta
//   6) creazione: ricerca annullata senza scelta, il drawer si chiude
//      (5-6: D-BE-T13-5, Tid 2026-11-30)
//   7) la scheda di A arriva dopo che si e' aperta B: resta B (gara)
//   8) la scheda di B non si legge: niente dati di A a video
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'

const fetchDetail = vi.fn()
const update = vi.fn()
const create = vi.fn()
vi.mock('../stores/emittentiFiscali', () => ({
  useEmittentiFiscaliStore: () => ({
    fetchDetail: (...a) => fetchDetail(...a),
    update: (...a) => update(...a),
    create: (...a) => create(...a),
  }),
}))
vi.mock('../api/amministrazione', async (originale) => ({
  ...(await originale()),
  getEmittenteFormDefaults: () => Promise.resolve({ data: { data: { defaults: {} } } }),
}))

const { monta } = await import('../../../test/montaggio')
const { default: Drawer } = await import('./EmittenteFiscaleDrawer.vue')
const { default: DatePicker } = await import('primevue/datepicker')
const { default: InputText } = await import('primevue/inputtext')

// Il guscio: il corpo com'e', e un Salva che fa cio' che fa quello vero.
const AppDrawerFinto = defineComponent({
  name: 'AppDrawerFinto',
  props: { visible: { type: Boolean, default: false } },
  emits: ['save'],
  setup(_, { slots, emit }) {
    return () => h('div', [
      slots.default?.(),
      h('button', { class: 'salva-finto', onClick: () => emit('save') }, 'salva'),
    ])
  },
})
const Vuoto = defineComponent({ render: () => null })
// Le select che leggono un catalogo: qui contano solo il valore e il nome.
const LookupSelectFinta = defineComponent({
  name: 'LookupSelectFinta',
  props: { modelValue: { type: null, default: null }, rel: { type: String, default: '' } },
  emits: ['update:modelValue'],
  render: () => null,
})
const ResolverFinto = defineComponent({
  name: 'ResolverFinto',
  props: { visible: { type: Boolean, default: false } },
  emits: ['soggetto-selezionato', 'update:visible', 'annullato'],
  render: () => null,
})

function emittente(sovrascritture = {}) {
  return {
    id: 1, codice: 'AZ1', attivo: true, obsoleto_dal: null, ritirato: false,
    regime_fiscale_rf: 'RF01', regime_fiscale_confermato_il: '2026-01-01',
    bollo_auto: false, bollo_soglia: null, rounding_policy: null, valuta_id: null,
    ragione_sociale_completa: 'Azienda Uno',
    ...sovrascritture,
  }
}

async function apri(props) {
  const w = monta(Drawer, { visible: false, ...props }, {
    global: {
      stubs: {
        AppDrawer: AppDrawerFinto,
        LookupSelect: LookupSelectFinta,
        EmittenteRoundingModeSelect: Vuoto,
        SoggettoMessageBanner: Vuoto,
        SoggettoResolver: ResolverFinto,
      },
    },
  })
  await w.setProps({ visible: true })
  await flushPromises()
  return w
}
async function salva(w) {
  await w.find('.salva-finto').trigger('click')
  await flushPromises()
}
async function scegliData(w, valore) {
  w.findComponent(DatePicker).vm.$emit('update:modelValue', valore)
  await flushPromises()
}

describe('EmittenteFiscaleDrawer — «Ritirato dal» (giro T12)', () => {
  beforeEach(() => {
    fetchDetail.mockReset()
    update.mockReset().mockResolvedValue({ id: 1 })
    create.mockReset().mockResolvedValue({ id: 2 })
  })

  it('modifica, data scelta: la PATCH porta \'YYYY-MM-DD\'', async () => {
    fetchDetail.mockResolvedValue(emittente())
    const w = await apri({ mode: 'edit', emittenteId: 1 })
    await scegliData(w, new Date(2026, 11, 31))
    await salva(w)
    expect(update).toHaveBeenCalledTimes(1)
    expect(update.mock.calls[0][1].obsoleto_dal).toBe('2026-12-31')
  })

  it('modifica, ritirata e data tolta: la PATCH porta `obsoleto_dal: null`', async () => {
    fetchDetail.mockResolvedValue(emittente({ obsoleto_dal: '2026-11-01', ritirato: true }))
    const w = await apri({ mode: 'edit', emittenteId: 1 })
    await scegliData(w, null)
    await salva(w)
    expect(update.mock.calls[0][1]).toHaveProperty('obsoleto_dal', null)
  })

  it('modifica senza toccarla: la data scritta riparte uguale', async () => {
    fetchDetail.mockResolvedValue(emittente({ obsoleto_dal: '2027-03-31' }))
    const w = await apri({ mode: 'edit', emittenteId: 1 })
    await salva(w)
    expect(update.mock.calls[0][1].obsoleto_dal).toBe('2027-03-31')
  })

  it('creazione: niente campo, niente chiave', async () => {
    const w = await apri({ mode: 'create' })
    w.findComponent(ResolverFinto).vm.$emit('soggetto-selezionato', { id: 3, partita_iva: '01234567890' })
    await flushPromises()
    expect(w.findComponent(DatePicker).exists()).toBe(false)
    await w.findComponent(InputText).setValue('AZ2')
    const regime = w.findAllComponents(LookupSelectFinta)
      .find((s) => s.props('modelValue') === null && s.props('rel').includes('regimi'))
    regime.vm.$emit('update:modelValue', 'RF01')
    await flushPromises()
    await salva(w)
    expect(create).toHaveBeenCalledTimes(1)
    expect(create.mock.calls[0][0]).not.toHaveProperty('obsoleto_dal')
  })

  it('creazione: si vede la sola ricerca, il drawer si apre dopo la scelta', async () => {
    const w = await apri({ mode: 'create' })
    const guscio = w.findComponent(AppDrawerFinto)
    const ricerca = w.findComponent(ResolverFinto)
    expect(guscio.props('visible')).toBe(false)
    expect(ricerca.props('visible')).toBe(true)
    ricerca.vm.$emit('soggetto-selezionato', { id: 3, partita_iva: '01234567890' })
    await flushPromises()
    expect(guscio.props('visible')).toBe(true)
    expect(ricerca.props('visible')).toBe(false)
    expect(w.emitted('update:visible')).toBeUndefined()
  })

  it('creazione: ricerca annullata senza scelta, il drawer si chiude', async () => {
    const w = await apri({ mode: 'create' })
    const ricerca = w.findComponent(ResolverFinto)
    ricerca.vm.$emit('annullato')
    ricerca.vm.$emit('update:visible', false)
    await flushPromises()
    expect(w.emitted('update:visible')).toEqual([[false]])
  })
})

describe('EmittenteFiscaleDrawer — da una scheda all\'altra', () => {
  // Le graffe: un mock RESTITUITO, Vitest lo chiamerebbe a fine prova.
  beforeEach(() => { fetchDetail.mockReset() })
  const passaAllaDue = async (w) => {
    await w.setProps({ visible: false })
    await w.setProps({ visible: true, emittenteId: 2 })
    await flushPromises()
  }
  const codice = (w) => w.vm.$.setupState.form.codice

  it('la risposta di A in ritardo non copre B', async () => {
    let arrivaA
    fetchDetail.mockImplementation((id) => (id === 1
      ? new Promise((r) => { arrivaA = r }) : Promise.resolve(emittente({ id: 2, codice: 'AZ2' }))))
    const w = await apri({ mode: 'edit', emittenteId: 1 })
    await passaAllaDue(w)
    arrivaA(emittente())
    await flushPromises()
    expect(codice(w)).toBe('AZ2')
  })

  it('B non si legge: niente dati di A', async () => {
    fetchDetail.mockImplementation((id) => (id === 1 ? Promise.resolve(emittente()) : Promise.reject(new Error('no'))))
    const w = await apri({ mode: 'edit', emittenteId: 1 })
    expect(codice(w)).toBe('AZ1')
    await passaAllaDue(w)
    expect(codice(w)).toBe('')
    expect(w.vm.$.setupState.canSave).toBe(false)
  })
})
