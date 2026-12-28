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
//  6. il tipo di garanzia proposto dal backend: la tendina del catalogo lo
//     mostra (valore `codice_interno`, senza i tipi ritirati) e il Salva lo manda
//  7. la lettura del proposto fallisce: il campo resta vuoto, il drawer si apre
//  8. il proposto arriva dopo che il drawer si e' riaperto in modifica: il
//     cliente senza tipo resta senza tipo (gara, /verifica 2026-12-01)
//  9. il DB rifiuta termine o modalita' di pagamento: la tendina si accende
// 10. dopo il Salva il padre riapre in modifica col drawer aperto: il dettaglio
//     si legge e il form lo mostra (prima restava il form della creazione)
// 11. creato su un soggetto da verificare: il drawer propone la verifica (punto
//     7 di brief-db-accessi-area-clienti); su un soggetto verificato no
// 12. reseller (brief-db-reseller §6.5): in modifica la sezione mostra il
//     reseller e il ritiro; «Cambia» apre il dialog; spento col motivo del DB
//     quando il cliente ha documenti; in sola lettura non c'e'
// 13. reseller salvato: si rilegge il dettaglio, il form non si ripopola
// 14. soggetto mai cliente dell'azienda: nessuna domanda sull'indirizzo
// 15. soggetto gia' cliente: l'avviso nomina le forniture; «solo per questa» e'
//     il predefinito e non manda la chiave, «per tutte» la manda su ogni indirizzo
// 16. il Salva aspetta la lettura delle altre forniture; se fallisce lo dice e
//     si riaccende; cambiato soggetto la scelta torna al predefinito
// 17. salvato «per tutte» e riaperto in modifica: il form non risulta
//     modificato, nemmeno se il dettaglio non si legge (/verifica 2026-12-27)
// 18. in modifica il dettaglio non si legge: l'errore si dice, niente Salva
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, reactive, ref } from 'vue'
import { flushPromises } from '@vue/test-utils'

const create = vi.fn()
const warn = vi.fn()
const lookupUtility = vi.fn()
const formDefaults = vi.fn()
const systemError = vi.fn()
const altreForniture = vi.fn()
const fetchDetail = vi.fn()
const chiediVerifica = vi.fn()
// Il gesto della verifica ha il suo spec (`useVerificaSoggetto.spec`): qui si
// prova solo che il drawer lo proponga.
vi.mock('../composables/useVerificaSoggetto', async () => {
  const { ref: r } = await import('vue')
  return {
    useVerificaSoggetto: () => ({
      puoVerificare: r(true), loading: r(false), chiediVerifica: (...a) => chiediVerifica(...a),
    }),
  }
})
vi.mock('../stores/clienti', () => ({
  useClientiStore: () => ({
    fetchDetail: (...a) => fetchDetail(...a), update: vi.fn(), create: (...a) => create(...a),
  }),
}))
// Il livello sui figli che la nascita scrive (contatto, indirizzo).
const livello = vi.hoisted(() => ({ value: 'TUTTO' }))
vi.mock('../../stores/auth', () => ({
  useAuthStore: () => ({
    emittenteScritturaId: 1, emittenteScritturaNome: 'Azienda Uno',
    isObjectBlocked: () => false, getLivelloOggetto: () => livello.value,
    aggiornaPermessi: () => Promise.resolve(),
  }),
}))
vi.mock('../../core/composables/useNotify', () => ({
  useNotify: () => ({
    warn: (...a) => warn(...a), success: vi.fn(), error: vi.fn(), info: vi.fn(),
    systemError: (...a) => systemError(...a), errorConAzioni: vi.fn(),
  }),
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
  getClienteFormDefaults: (...a) => formDefaults(...a),
  listAltreFornitureCliente: (...a) => altreForniture(...a),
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
const { READONLY_KEY } = await import('../../core/composables/useReadonlyMode')
const { default: ClienteDrawer } = await import('./ClienteDrawer.vue')

// Il guscio: il corpo com'e', e un Salva che fa cio' che fa quello vero.
const AppDrawerFinto = defineComponent({
  name: 'AppDrawerFinto',
  props: {
    visible: { type: Boolean, default: false },
    saveDisabled: { type: Boolean, default: false },
    modificato: { type: Boolean, default: false },
  },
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
  props: {
    modelValue: { type: null, default: null },
    rel: { type: String, default: '' },
    valueField: { type: String, default: 'id' },
    includiObsoleti: { type: Boolean, default: true },
    invalid: { type: Boolean, default: false },
    voceCorrente: { type: Object, default: null },
  },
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

async function scegliSoggettoECategoria(w, soggetto = { id: 'u-1', ragione_sociale: 'Rossi srl' }) {
  w.findComponent(ResolverFinto).vm.$emit('soggetto-selezionato', soggetto)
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
    livello.value = 'TUTTO'
    create.mockReset().mockResolvedValue({ id: 50 })
    warn.mockReset()
    lookupUtility.mockReset().mockResolvedValue({ data: { data: [{ id: 9, descrizione: 'Gas' }] } })
    formDefaults.mockReset().mockResolvedValue({ data: { data: { garanzia_tipo: 'F' } } })
    systemError.mockReset()
    altreForniture.mockReset().mockResolvedValue({ data: { data: { count: 0, results: [] } } })
    fetchDetail.mockReset()
    chiediVerifica.mockReset()
  })

  it('11. creato su un soggetto da verificare: propone la verifica', async () => {
    const w = await apriInCreazione()
    await scegliSoggettoECategoria(w, { id: 'u-2', ragione_sociale: 'Bianchi', da_verificare: true })
    await salva(w)
    expect(chiediVerifica).toHaveBeenCalledTimes(1)
    const [soggettoId, { messaggio }] = chiediVerifica.mock.calls[0]
    expect(soggettoId).toBe('u-2')
    expect(messaggio).toBeTruthy()

    const w2 = await apriInCreazione()
    chiediVerifica.mockReset()
    await scegliSoggettoECategoria(w2)
    await salva(w2)
    expect(chiediVerifica).not.toHaveBeenCalled()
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

  it('senza la scrittura sui recapiti il Salva e\' spento', async () => {
    const w = await apriInCreazione()
    await scegliSoggettoECategoria(w)
    expect(w.findComponent(AppDrawerFinto).props('saveDisabled')).toBe(false)
    livello.value = 'LETTURA'
    const senza = await apriInCreazione()
    await scegliSoggettoECategoria(senza)
    expect(senza.findComponent(AppDrawerFinto).props('saveDisabled')).toBe(true)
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

  // ⛔ Fino al 2026-12-01 il form nasceva con 'D' scritto qui, e le opzioni
  //    erano due voci a mano: il tipo proposto e' il parametro
  //    GARANZIA_TIPO_PROPOSTO, letto dal backend come lo legge il DB.
  it('il tipo di garanzia proposto: la tendina del catalogo lo mostra e il Salva lo manda', async () => {
    const w = await apriInCreazione()
    await scegliSoggettoECategoria(w)
    expect(formDefaults).toHaveBeenCalledTimes(1)
    const tendina = w.findAllComponents(LookupSelectFinta)
      .find((s) => s.props('rel') === 'config.tipi_garanzia')
    expect(tendina.props('valueField')).toBe('codice_interno')
    expect(tendina.props('includiObsoleti')).toBe(false)
    expect(tendina.props('modelValue')).toBe('F')
    await salva(w)
    expect(create.mock.calls[0][0].garanzia_tipo).toBe('F')
  })

  it('la lettura del proposto fallisce: il campo resta vuoto, il drawer si apre', async () => {
    formDefaults.mockReset().mockRejectedValue({
      response: { status: 500, data: { error: { code: 'E_CONFIG_MANCANTE', message: 'Configurazione mancante' } } },
    })
    const w = await apriInCreazione()
    await scegliSoggettoECategoria(w)
    expect(w.findComponent(AppDrawerFinto).props('visible')).toBe(true)
    const tendina = w.findAllComponents(LookupSelectFinta)
      .find((s) => s.props('rel') === 'config.tipi_garanzia')
    expect(tendina.props('modelValue')).toBeNull()
    expect(systemError).toHaveBeenCalled()
  })

  // ⛔ Fino al 2026-12-01 la risposta scriveva nel form senza guardare la
  //    versione d'apertura: chiuso e riaperto in modifica prima che arrivasse,
  //    il cliente senza tipo (colonna nullable) si ritrovava il proposto, e il
  //    Salva lo mandava.
  it('il proposto arriva dopo la riapertura in modifica: il cliente senza tipo resta senza tipo', async () => {
    let rispondi
    formDefaults.mockReset().mockReturnValue(new Promise((r) => { rispondi = r }))
    fetchDetail.mockResolvedValue({ id: 7, garanzia_tipo: null, garanzia_importo: 0 })
    const w = await apriInCreazione()
    await w.setProps({ visible: false })
    await w.setProps({ mode: 'edit', clienteId: 7 })
    await w.setProps({ visible: true })
    await flushPromises()
    rispondi({ data: { data: { garanzia_tipo: 'F' } } })
    await flushPromises()
    const tendina = w.findAllComponents(LookupSelectFinta)
      .find((s) => s.props('rel') === 'config.tipi_garanzia')
    expect(tendina.props('modelValue')).toBeNull()
  })

  it('il DB rifiuta termine o modalita\' di pagamento: la tendina si accende', async () => {
    for (const campo of ['termine_pagamento_id', 'modalita_pagamento_id']) {
      create.mockReset().mockRejectedValue({
        response: { status: 400, data: { error: { code: 'E_PADRE_INESISTENTE', message: 'no', fields: [campo] } } },
      })
      const w = await apriInCreazione()
      await scegliSoggettoECategoria(w)
      await salva(w)
      const rel = campo === 'termine_pagamento_id' ? 'config.termini_pagamento' : 'config.modalita_pagamento'
      const accese = w.findAllComponents(LookupSelectFinta).filter((s) => s.props('invalid'))
      expect(accese.map((s) => s.props('rel'))).toEqual([rel])
    }
  })

  // ⛔ Fino al 2026-12-01 il drawer guardava il solo `visible`: la riapertura
  //    in modifica di `useDrawerSavedListRefresh` (stesso drawer, gia' aperto)
  //    non leggeva il dettaglio, e restava il form della creazione.
  it('dopo il Salva il padre riapre in modifica: il dettaglio si legge e il form lo mostra', async () => {
    fetchDetail.mockResolvedValue({
      id: 50, garanzia_tipo: 'D', garanzia_tipo_codice: 'D',
      garanzia_tipo_descrizione: 'Deposito', garanzia_importo: 120,
    })
    const w = await apriInCreazione()
    await scegliSoggettoECategoria(w)
    await salva(w)
    expect(w.emitted('saved')).toBeTruthy()
    await w.setProps({ mode: 'edit', clienteId: 50 })
    await flushPromises()
    expect(fetchDetail).toHaveBeenCalledWith(50)
    const tendina = w.findAllComponents(LookupSelectFinta)
      .find((s) => s.props('rel') === 'config.tipi_garanzia')
    expect(tendina.props('modelValue')).toBe('D')
    expect(tendina.props('voceCorrente')).toEqual({ codice_interno: 'D', codice: 'D', descrizione: 'Deposito' })
  })
})

// === Le altre forniture (D-F-7 di brief-db-fornitore-per-azienda) ===
const GAS = { cliente_id: 7, ba_codice: 'BAC/7', utility_descrizione: 'Gas' }
const conForniture = (...results) => ({ data: { data: { count: results.length, results } } })

describe('ClienteDrawer — l\'indirizzo di chi e\' gia\' cliente', () => {
  beforeEach(() => {
    livello.value = 'TUTTO'
    create.mockReset().mockResolvedValue({ id: 50 })
    lookupUtility.mockReset().mockResolvedValue({ data: { data: [{ id: 9, descrizione: 'Gas' }] } })
    formDefaults.mockReset().mockResolvedValue({ data: { data: {} } })
    altreForniture.mockReset()
    systemError.mockReset()
  })
  const tutte = (w) => w.find('#indirizzo-tutte')

  it('14. mai cliente dell\'azienda: nessuna domanda', async () => {
    altreForniture.mockResolvedValue(conForniture())
    const w = await apriInCreazione()
    await scegliSoggettoECategoria(w)
    expect(altreForniture).toHaveBeenCalledWith('u-1')
    expect(tutte(w).exists()).toBe(false)
  })

  it('15. gia\' cliente: solo per questa di partenza; per tutte su ogni indirizzo', async () => {
    altreForniture.mockResolvedValue(conForniture(GAS))
    const w = await apriInCreazione()
    await scegliSoggettoECategoria(w)
    expect(w.find('#indirizzo-solo-questa').element.checked).toBe(true)
    stato.indirizzo.hasIndirizzi.value = true
    await salva(w)
    expect(create.mock.calls[0][0].indirizzi).toEqual([{ tipo: 'SL' }])
    await tutte(w).setValue(true)
    await salva(w)
    expect(create.mock.calls[1][0].indirizzi).toEqual([{ tipo: 'SL', tutte_le_forniture: true }])
  })

  it('16. il Salva aspetta la lettura, e la scelta non passa a un altro soggetto', async () => {
    let rispondi
    altreForniture.mockReturnValueOnce(new Promise((r) => { rispondi = r }))
    const w = await apriInCreazione()
    await scegliSoggettoECategoria(w)
    const spento = () => w.findComponent(AppDrawerFinto).props('saveDisabled')
    expect(spento()).toBe(true)
    rispondi(conForniture(GAS))
    await flushPromises()
    expect(spento()).toBe(false)
    await tutte(w).setValue(true)

    altreForniture.mockResolvedValueOnce(conForniture(GAS))
    w.findComponent(ResolverFinto).vm.$emit('soggetto-selezionato', { id: 'u-9', ragione_sociale: 'Verdi' })
    await flushPromises()
    expect(w.find('#indirizzo-solo-questa').element.checked).toBe(true)

    altreForniture.mockRejectedValueOnce({
      response: { status: 500, data: { error: { code: 'E_X', message: 'no' } } },
    })
    w.findComponent(ResolverFinto).vm.$emit('soggetto-selezionato', { id: 'u-10', ragione_sociale: 'Neri' })
    await flushPromises()
    expect(systemError).toHaveBeenCalled()
    expect(tutte(w).exists()).toBe(false)
    expect(spento()).toBe(false)
  })

  it('17. salvato «per tutte», in modifica il form non risulta modificato', async () => {
    altreForniture.mockResolvedValue(conForniture(GAS))
    // Il dettaglio non arriva: la fotografia resta quella del Salva.
    fetchDetail.mockReset().mockReturnValue(new Promise(() => {}))
    const w = await apriInCreazione()
    await scegliSoggettoECategoria(w)
    await tutte(w).setValue(true)
    const modificato = () => w.findComponent(AppDrawerFinto).props('modificato')
    expect(modificato()).toBe(true)
    await salva(w)
    expect(modificato()).toBe(false)
    await w.setProps({ mode: 'edit', clienteId: 50 })
    await flushPromises()
    expect(modificato()).toBe(false)
  })
})

describe('ClienteDrawer — il dettaglio che non si legge', () => {
  it('18. l\'errore si dice, e non si salva', async () => {
    systemError.mockReset()
    fetchDetail.mockReset().mockRejectedValueOnce({
      response: { status: 500, data: { error: { code: 'E_X', message: 'no' } } },
    })
    const w = await apriInCreazione()
    await w.setProps({ mode: 'edit', clienteId: 50 })
    await flushPromises()
    expect(systemError).toHaveBeenCalled()
    expect(w.findComponent(AppDrawerFinto).props('saveDisabled')).toBe(true)
  })
})

// === Reseller (brief-db-reseller §6.5) ===
// Il dialog ha il suo spec: qui un finto che dice con che cosa e' aperto.
const ResellerDialogFinto = defineComponent({
  name: 'ResellerDialogFinto',
  props: {
    visible: { type: Boolean, default: false },
    clienteId: { type: Number, default: null },
    resellerAttualeId: { type: Number, default: null },
  },
  emits: ['update:visible', 'saved'],
  render: () => null,
})

const DETTAGLIO = {
  id: 7, garanzia_tipo: 'D', garanzia_importo: 0,
  ba_reseller_id: 3, ba_reseller_codice: 'RES-000003', ba_reseller_descrizione: 'Alfa',
  ba_reseller_obsoleto_dal: null,
  can_cambia_reseller: true, can_cambia_reseller_reason: null,
  can_cambia_reseller_reason_key: null, can_cambia_reseller_dettaglio: null,
}

async function apriInModifica(dettaglio, { readonly = false } = {}) {
  fetchDetail.mockResolvedValue(dettaglio)
  const w = monta(ClienteDrawer, { visible: false, mode: 'edit', clienteId: 7 }, {
    messages: { anagrafiche: { clienti: {
      reseller_cambia: 'Cambia reseller', reseller_nessuno: 'Nessun reseller',
      reseller_ritirato_dal: 'Ritirato dal {data}',
    } } },
    global: {
      provide: { [READONLY_KEY]: ref(readonly) },
      stubs: {
        AppDrawer: AppDrawerFinto,
        SoggettoResolver: ResolverFinto,
        LookupSelect: LookupSelectFinta,
        SoggettoMessageBanner: Vuoto,
        SoggettoPreviewBadges: Vuoto,
        ContattoForm: Vuoto,
        IndirizzoSoggettoForm: Vuoto,
        ResellerClienteDialog: ResellerDialogFinto,
      },
    },
  })
  await w.setProps({ visible: true })
  await flushPromises()
  return w
}

const cambia = (w) => w.findAll('button').find((b) => b.text() === 'Cambia reseller')

describe('ClienteDrawer — reseller del cliente', () => {
  beforeEach(() => {
    fetchDetail.mockReset()
    lookupUtility.mockReset().mockResolvedValue({ data: { data: [] } })
    formDefaults.mockReset().mockResolvedValue({ data: { data: {} } })
  })

  it('12. la sezione mostra il reseller; Cambia apre il dialog; spento col motivo; in lettura non c\'e\'', async () => {
    const w = await apriInModifica({ ...DETTAGLIO, ba_reseller_obsoleto_dal: '2026-12-01' })
    expect(w.find('#cliente-reseller').element.value).toBe('RES-000003 — Alfa')
    expect(w.text()).toContain('Ritirato dal')
    const dialog = w.findComponent(ResellerDialogFinto)
    expect(dialog.props('resellerAttualeId')).toBe(3)
    expect(dialog.props('visible')).toBe(false)
    await cambia(w).trigger('click')
    expect(dialog.props('visible')).toBe(true)

    const spento = await apriInModifica({
      ...DETTAGLIO, ba_reseller_id: null,
      can_cambia_reseller: false, can_cambia_reseller_reason: 'BA_CON_STORIA',
    })
    expect(spento.find('#cliente-reseller').element.value).toBe('Nessun reseller')
    expect(cambia(spento).attributes('disabled')).toBeDefined()

    const lettura = await apriInModifica(DETTAGLIO, { readonly: true })
    expect(cambia(lettura)).toBeUndefined()
  })

  it('13. reseller salvato: si rilegge il dettaglio, il form non si ripopola', async () => {
    const w = await apriInModifica(DETTAGLIO)
    const tipo = () => w.findAllComponents(LookupSelectFinta)
      .find((s) => s.props('rel') === 'config.tipi_garanzia')
    tipo().vm.$emit('update:modelValue', 'F')
    await flushPromises()
    fetchDetail.mockResolvedValue({ ...DETTAGLIO, ba_reseller_id: 4, ba_reseller_codice: 'RES-000004', ba_reseller_descrizione: 'Beta' })
    w.findComponent(ResellerDialogFinto).vm.$emit('saved', { billing_account_aggiornati: 1 })
    await flushPromises()
    expect(fetchDetail).toHaveBeenCalledTimes(2)
    expect(w.find('#cliente-reseller').element.value).toBe('RES-000004 — Beta')
    expect(tipo().props('modelValue')).toBe('F')
  })
})
