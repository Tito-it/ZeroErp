// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la TESTATA del preventivo in modifica legge dal DB quali campi sono
//        fermi, e la PATCH non spedisce le colonne che il DB non lascia
//        cambiare. Utility ed emittente si scelgono alla creazione e non si
//        cambiano, nemmeno in bozza (B-4 di Tid): dal 2026-12-06 lo dice il
//        lucchetto di colonna del DB (D-IM-2-bis, brief-db-immutabilita-parla-
//        per-prima §10), e la capability li porta in `non_editable_fields`.
//        Nella PATCH il BE li rifiuta con un 400 sul campo
//        (`rifiuta_colonne_ferme`): un drawer che li spedisse non salverebbe
//        mai.
// Note: si monta il drawer vero; sono finti solo i contorni — lo store (il
//       dettaglio con le sue capability, e l'update da osservare), i lettori
//       dei default che vanno in rete, il guscio `AppDrawer` (rende il corpo,
//       espone il Salva e ripete la catena readonly del vero), il form della
//       testata (una sonda che legge le props) e i figli che parlano col
//       backend (vuoti).
//       ⚠️ Le capability qui sono costruite, non lette dal seed: quella della
//       bozza e' quella che `script.fn_doc_testata_in_stato` restituisce per
//       `vendite.preventivi` in DRAFT (letta il 2026-12-06).
//
// Indice test:
//   1) bozza: il form riceve i campi fermi della capability, il Salva e' acceso
//   2) bozza, Salva: la PATCH porta la sola whitelist, mai utility, emittente,
//      numero
//   3) capability vuota (fail-closed): il form e' chiuso, il Salva spento
//   4) aperto da pratica: ai campi della capability si aggiungono quelli
//      ereditati, senza perdere quelli del DB
//   5) emesso: si chiede della mail sulla stampa nata, e `saved` (che chiude
//      il drawer) esce solo quando la mail e' finita
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { computed, defineComponent, h, inject, provide, ref } from 'vue'
import { flushPromises } from '@vue/test-utils'

const fetchDetail = vi.fn()
const update = vi.fn()
const emetti = vi.fn()

vi.mock('vue-router', () => ({
  useRoute: () => ({ path: '/vendite/preventivi', query: {}, fullPath: '/vendite/preventivi' }),
  useRouter: () => ({ push: vi.fn() }),
}))
vi.mock('../stores/preventivi', () => ({
  usePreventiviStore: () => ({
    fetchDetail: (...a) => fetchDetail(...a),
    update: (...a) => update(...a),
    emetti: (...a) => emetti(...a),
    create: vi.fn(),
    elimina: vi.fn(),
    loadRiepilogoIva: vi.fn().mockResolvedValue(null),
  }),
}))
vi.mock('../stores/preventivoRevisioni', () => ({
  usePreventivoRevisioniStore: () => ({
    reset: vi.fn(), rileggiSeAgganciato: vi.fn(), totalRecords: 0,
  }),
}))
vi.mock('../api/preventiviApi', async (originale) => ({
  ...(await originale()),
  createPreventivo: vi.fn(),
  getContestoPricing: vi.fn().mockResolvedValue({ data: { data: null } }),
}))
vi.mock('../../api/formDefaults', async (originale) => ({
  ...(await originale()),
  getPreventivoFormDefaults: vi.fn().mockResolvedValue({ data: { data: {} } }),
}))
// La rilettura del cliente va in rete, e `loadDetail` la aspetta (caso 5).
vi.mock('../../../core/utils/ripristinaLookup', () => ({
  ripristinaBillingAccount: vi.fn(), ripristinaIstanzaUtility: vi.fn(),
}))
vi.mock('../../../core/composables/useParameterDefaults', () => ({
  useParameterDefaults: () => ({ defaults: ref({}), load: () => Promise.resolve() }),
}))
vi.mock('../../../core/composables/useUtilityDefaultId', () => ({
  useUtilityDefaultId: () => ({ id: ref(null), load: () => Promise.resolve() }),
}))

const { monta } = await import('../../../../test/montaggio')
const { READONLY_KEY } = await import('../../../core/composables/useReadonlyMode')
const { default: PreventiviDrawer } = await import('./PreventiviDrawer.vue')

// Il guscio: la catena readonly del vero `AppDrawer` (OR con il padre), il
// corpo nello slot, e il Salva che il test preme.
const AppDrawerFinto = defineComponent({
  name: 'AppDrawerFinto',
  props: {
    readonly: { type: Boolean, default: false },
    saveDisabled: { type: Boolean, default: false },
  },
  emits: ['save', 'after-show', 'update:visible'],
  setup(props, { slots }) {
    const padre = inject(READONLY_KEY, ref(false))
    provide(READONLY_KEY, computed(() => props.readonly || padre.value))
    return () => h('div', { class: 'drawer-finto' }, slots.default?.())
  },
})
// La sonda della testata: cio' che il form vero legge per spegnere i campi.
const FormSonda = defineComponent({
  name: 'FormSonda',
  props: {
    nonEditableFields: { type: Array, default: () => [] },
    isModificabile: { type: Boolean, default: false },
  },
  render: () => h('div', { class: 'form-sonda' }),
})
const Vuoto = defineComponent({ render: () => null })
// I due pezzi dell'emissione: chi conferma, e chi chiede della mail.
const EmissioneSonda = defineComponent({
  name: 'EmissioneSonda', emits: ['confirm'], render: () => null,
})
const proponi = vi.fn()
const EmailSonda = defineComponent({
  setup(_, { expose }) { expose({ proponi }); return () => null },
})

// Le colonne che il DB tiene ferme sul preventivo in DRAFT: il lucchetto di
// colonna, in ogni stato (`fn_doc_testata_in_stato`, 2026-12-06).
const FERME_IN_BOZZA = ['emittente_fiscale_id', 'numero', 'utility_id']

function preventivo(capabilities) {
  return {
    id: 9, numero: 'PRV-9', rev: 1, data: '2026-12-01',
    stato_codice_interno: 'DRAFT', stato_descrizione: 'Bozza',
    utility_id: 2, emittente_fiscale_id: 1, billing_account_id: 3, istanza_utility_id: 4,
    valuta_id: 1, termine_pagamento_id: 5,
    validita_dal: '2026-12-01', validita_al: '2026-12-31', competenza_mese: null,
    fatturazione_immediata: false,
    capabilities,
  }
}

async function apri(capabilities, { praticaContext = null } = {}) {
  fetchDetail.mockResolvedValue(preventivo(capabilities))
  const w = monta(PreventiviDrawer, {
    visible: false, mode: 'edit', preventivoId: 9, praticaContext,
  }, {
    global: {
      stubs: {
        AppDrawer: AppDrawerFinto, PreventiviForm: FormSonda,
        DrawerActionsBar: Vuoto, DrawerEntityHeader: Vuoto, DocumentoCollegamentiBar: Vuoto,
        DocumentoIndirizziSection: Vuoto, PreventiviRigheTable: Vuoto, RiepilogoIvaTable: Vuoto,
        RevisioniTab: Vuoto, VenditeNoteDrawer: Vuoto, EntityPdfButton: Vuoto,
        PreventiviSmistamentoDialog: Vuoto, PreventivoEmissioneDialog: EmissioneSonda, EmailDopoEmissione: EmailSonda,
        PreventivoAccettazioneDialog: Vuoto, DocumentoAnnulloLegamiDialog: Vuoto,
        DateConsegnaRigheDialog: Vuoto,
      },
    },
  })
  await w.setProps({ visible: true })
  await flushPromises()
  w.findComponent(AppDrawerFinto).vm.$emit('after-show')
  await flushPromises()
  return w
}

const guscio = (w) => w.findComponent(AppDrawerFinto)
const sonda = (w) => w.findComponent(FormSonda)

const BOZZA = {
  can_edit_testata: true, can_edit_righe: true,
  non_editable_fields: FERME_IN_BOZZA, available_actions: [],
}

describe('PreventiviDrawer — la testata in modifica', () => {
  beforeEach(() => {
    fetchDetail.mockReset()
    update.mockReset().mockResolvedValue({ status: 'ok', preventivo_id: 9 })
  })

  it('1) bozza: il form riceve i campi fermi della capability, il Salva e\' acceso', async () => {
    const w = await apri(BOZZA)
    expect(fetchDetail).toHaveBeenCalledWith(9)
    expect(sonda(w).props('nonEditableFields')).toEqual(FERME_IN_BOZZA)
    expect(sonda(w).props('isModificabile')).toBe(true)
    expect(guscio(w).props('saveDisabled')).toBe(false)
  })

  it('2) bozza, Salva: la PATCH porta la sola whitelist, mai utility, emittente, numero', async () => {
    const w = await apri(BOZZA)
    guscio(w).vm.$emit('save')
    await flushPromises()
    expect(update).toHaveBeenCalledTimes(1)
    const [id, payload] = update.mock.calls[0]
    expect(id).toBe(9)
    // La whitelist della PATCH del BE (`UPDATE_KEYS_PREVENTIVO`, meno `meta`,
    // che il drawer non porta): una chiave in piu' e' un 400.
    expect(Object.keys(payload).sort()).toEqual([
      'billing_account_id', 'competenza_mese', 'fatturazione_immediata',
      'istanza_utility_id', 'termine_pagamento_id', 'validita_al',
      'validita_dal', 'valuta_id',
    ])
    for (const ferma of FERME_IN_BOZZA) expect(payload).not.toHaveProperty(ferma)
    expect(payload).toMatchObject({ billing_account_id: 3, istanza_utility_id: 4 })
  })

  it('3) capability vuota: form chiuso, Salva spento (fail-closed)', async () => {
    const w = await apri({})
    expect(sonda(w).props('isModificabile')).toBe(false)
    expect(guscio(w).props('saveDisabled')).toBe(true)
  })

  it('4) aperto da pratica: ai campi del DB si aggiungono quelli ereditati', async () => {
    const w = await apri(BOZZA, { praticaContext: { billingAccountId: 3, istanzaUtilityId: 4 } })
    expect([...sonda(w).props('nonEditableFields')].sort()).toEqual(
      [...FERME_IN_BOZZA, 'billing_account_id', 'istanza_utility_id'].sort(),
    )
  })

  it('5) emesso: prima la mail, poi `saved`', async () => {
    let mailFinita
    proponi.mockReturnValue(new Promise((r) => { mailFinita = r }))
    emetti.mockResolvedValue({ preventivo: { id: 9 }, documento: { id: 99 } })
    const w = await apri(BOZZA)
    w.findComponent(EmissioneSonda).vm.$emit('confirm', { files: [] })
    await flushPromises()

    expect(proponi).toHaveBeenCalledWith({ id: 99 })
    expect(w.emitted('saved')).toBeUndefined()
    mailFinita()
    await flushPromises()
    expect(w.emitted('saved')).toHaveLength(1)
  })
})
