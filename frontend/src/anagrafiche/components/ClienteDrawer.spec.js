// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: La CREAZIONE di un cliente nel `ClienteDrawer`, dopo che il drawer ha
//        preso il BB della nascita (`useNascitaRuolo`, regola del 2, ok Tid
//        2026-11-30): si vede la sola ricerca del soggetto e il drawer si apre
//        dopo la scelta; annullata senza scelta, la creazione si chiude; il
//        payload porta il soggetto e, solo se compilati, contatto e indirizzi;
//        il contatto compilato a meta' ferma il Salva con l'avviso.
// Note: si monta il drawer vero, con la nascita e la scelta del soggetto vere;
//       sono finti solo i contorni — lo store, la sessione, le utility, il
//       guscio `AppDrawer` (rende il corpo e un Salva che emette `save`), il
//       resolver, le select che leggono un catalogo, e i due form inline
//       (contatto e indirizzo: i loro BB hanno i loro spec).
//
// Indice test:
//  1. si vede la sola ricerca; scelto il soggetto il drawer si apre
//  2. ricerca annullata senza scelta: il drawer si chiude
//  3. Salva: soggetto, utility, categoria; contatto e indirizzi solo se compilati
//  4. contatto a meta': nessuna creazione, e l'avviso
//  5. la combo delle utility chiede le sole utility senza PDP (creazione manuale)
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, reactive, ref } from 'vue'
import { flushPromises } from '@vue/test-utils'

const create = vi.fn()
const warn = vi.fn()
const lookupUtility = vi.fn()
vi.mock('../stores/clienti', () => ({
  useClientiStore: () => ({ fetchDetail: vi.fn(), update: vi.fn(), create: (...a) => create(...a) }),
}))
vi.mock('../../stores/auth', () => ({
  useAuthStore: () => ({ emittenteScritturaId: 1, emittenteScritturaNome: 'Azienda Uno' }),
}))
vi.mock('../../core/composables/useNotify', () => ({
  useNotify: () => ({ warn: (...a) => warn(...a), success: vi.fn(), error: vi.fn(), info: vi.fn() }),
}))
vi.mock('../../core/composables/useUtilityDefaultId', () => ({
  useUtilityDefaultId: () => ({ id: ref(9), load: () => Promise.resolve() }),
}))
vi.mock('../../core/apiCore', async (originale) => ({
  ...(await originale()),
  lookupUtilitiesPerEmittente: (...a) => lookupUtility(...a),
}))
// La rotta della pagina (la legge «modifiche non salvate»).
vi.mock('vue-router', () => ({
  useRoute: () => ({ path: '/anagrafiche/clienti', query: {}, fullPath: '/anagrafiche/clienti' }),
}))
vi.mock('../api/anagrafiche', async (originale) => ({
  ...(await originale()),
  listUtilitiesPerBillingAccount: vi.fn(),
}))

// I due form inline finti: il contatto si «compila» scrivendo nel suo form.
const stato = {}
vi.mock('../composables/useContattoForm', () => ({
  useContattoForm: () => {
    stato.contatto = {
      form: reactive({ nominativo: '', email: '' }),
      tipiContatto: [],
      unitaOrganizzative: [],
      isFilled: () => !!(stato.contatto.form.nominativo || stato.contatto.form.email),
      validate: () => (stato.contatto.form.nominativo ? [] : ['nominativo obbligatorio']),
      reset: () => { stato.contatto.form.nominativo = ''; stato.contatto.form.email = '' },
    }
    return stato.contatto
  },
}))
vi.mock('../composables/useIndirizzoSoggettoForm', () => ({
  useIndirizzoSoggettoForm: () => {
    stato.indirizzo = {
      hasIndirizzi: ref(false),
      toPayloadArray: () => [{ tipo: 'SL' }],
      seguiSoggettoDelRuolo: vi.fn(),
      reset: () => { stato.indirizzo.hasIndirizzi.value = false },
    }
    return stato.indirizzo
  },
}))
vi.mock('../composables/collegaIndirizzoSoggettoForm', () => ({ collegaIndirizzoSoggettoForm: () => ({}) }))
vi.mock('../composables/raccogliFormInline', () => ({ raccogliFormInline: () => ({}) }))

const { monta } = await import('../../../test/montaggio')
const { default: ClienteDrawer } = await import('./ClienteDrawer.vue')

// Il guscio: il corpo com'e', e un Salva che fa cio' che fa quello vero.
const AppDrawerFinto = defineComponent({
  name: 'AppDrawerFinto',
  props: { visible: { type: Boolean, default: false } },
  emits: ['save', 'update:visible'],
  setup(_, { slots, emit }) {
    return () => h('div', [
      slots.default?.(),
      h('button', { class: 'salva-finto', onClick: () => emit('save') }, 'salva'),
    ])
  },
})
const ResolverFinto = defineComponent({
  name: 'ResolverFinto',
  props: { visible: { type: Boolean, default: false } },
  emits: ['soggetto-selezionato', 'soggetto-creato', 'update:visible', 'annullato'],
  render: () => null,
})
const LookupSelectFinta = defineComponent({
  name: 'LookupSelectFinta',
  props: { modelValue: { type: null, default: null }, rel: { type: String, default: '' } },
  emits: ['update:modelValue'],
  render: () => null,
})
const Vuoto = defineComponent({ render: () => null })

async function apriInCreazione() {
  const w = monta(ClienteDrawer, { visible: false, mode: 'create' }, {
    global: {
      stubs: {
        AppDrawer: AppDrawerFinto,
        SoggettoResolver: ResolverFinto,
        LookupSelect: LookupSelectFinta,
        SoggettoMessageBanner: Vuoto,
        SoggettoPreviewBadges: Vuoto,
        ContattoForm: Vuoto,
        IndirizzoSoggettoForm: Vuoto,
      },
    },
  })
  await w.setProps({ visible: true })
  await flushPromises()
  return w
}

async function scegliSoggettoECategoria(w) {
  w.findComponent(ResolverFinto).vm.$emit('soggetto-selezionato', { id: 'u-1', ragione_sociale: 'Rossi srl' })
  await flushPromises()
  w.findAllComponents(LookupSelectFinta)
    .find((s) => s.props('rel') === 'anagrafiche.categorie_clienti')
    .vm.$emit('update:modelValue', 4)
  await flushPromises()
}

async function salva(w) {
  await w.find('.salva-finto').trigger('click')
  await flushPromises()
}

describe('ClienteDrawer — creazione dal soggetto (D-BE-T13-5)', () => {
  beforeEach(() => {
    create.mockReset().mockResolvedValue({ id: 50 })
    warn.mockReset()
    lookupUtility.mockReset().mockResolvedValue({ data: { data: [{ id: 9, descrizione: 'Gas' }] } })
  })

  it('si vede la sola ricerca; scelto il soggetto il drawer si apre', async () => {
    const w = await apriInCreazione()
    const guscio = w.findComponent(AppDrawerFinto)
    const ricerca = w.findComponent(ResolverFinto)
    expect(guscio.props('visible')).toBe(false)
    expect(ricerca.props('visible')).toBe(true)
    ricerca.vm.$emit('soggetto-selezionato', { id: 'u-1', ragione_sociale: 'Rossi srl' })
    await flushPromises()
    expect(guscio.props('visible')).toBe(true)
    expect(ricerca.props('visible')).toBe(false)
    expect(w.emitted('update:visible')).toBeUndefined()
  })

  it('ricerca annullata senza scelta: il drawer si chiude', async () => {
    const w = await apriInCreazione()
    const ricerca = w.findComponent(ResolverFinto)
    ricerca.vm.$emit('annullato')
    ricerca.vm.$emit('update:visible', false)
    await flushPromises()
    expect(w.emitted('update:visible')).toEqual([[false]])
  })

  it('Salva: soggetto, utility, categoria; contatto e indirizzi solo se compilati', async () => {
    const w = await apriInCreazione()
    await scegliSoggettoECategoria(w)
    await salva(w)
    expect(create).toHaveBeenCalledTimes(1)
    const senza = create.mock.calls[0][0]
    expect(senza).toMatchObject({ soggetto_id: 'u-1', utility_id: 9, ba_categoria_cliente_id: 4 })
    expect(senza).not.toHaveProperty('contatto')
    expect(senza).not.toHaveProperty('indirizzi')

    stato.contatto.form.nominativo = 'Ufficio'
    stato.indirizzo.hasIndirizzi.value = true
    await salva(w)
    const con = create.mock.calls[1][0]
    expect(con.contatto).toEqual({ nominativo: 'Ufficio', email: '' })
    expect(con.indirizzi).toEqual([{ tipo: 'SL' }])
  })

  it('contatto a meta\': nessuna creazione, e l\'avviso', async () => {
    const w = await apriInCreazione()
    await scegliSoggettoECategoria(w)
    stato.contatto.form.email = 'a@b.it'
    await salva(w)
    expect(create).not.toHaveBeenCalled()
    expect(warn).toHaveBeenCalledWith('anagrafiche.clienti.contatto_campi_obbligatori')
  })

  // Il cliente creato qui nasce su un'istanza fittizia: su un'utility col PDP il
  // salvataggio lo rifiuta, e la combo non la deve proporre.
  it('la combo delle utility chiede le sole utility senza PDP', async () => {
    await apriInCreazione()
    expect(lookupUtility).toHaveBeenCalledWith('CL', 1, { creazioneManuale: true })
  })
})
