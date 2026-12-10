// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: le voci «Sposta su» / «Sposta giu'» di `RigheMasterDetailTable`
//        (§7 riga 2 e §14.4 di brief-db-righe-documento-posizione-descrizione-
//        note; D-SP-1 (a), 2026-12-09): la voce manda il VERSO (`SU`/`GIU`) e
//        la vicina la sceglie il DB; le voci ci sono solo a righe modificabili
//        e con `spostaAction`; accese o spente le dice la riga, dalle colonne
//        che il registro delle azioni di riga nomina per il codice
//        (`azioniSposta`), col motivo nel tooltip; dopo lo spostamento la
//        lista si rilegge.
//
// ⚠️ Si fingono i CONTORNI: il guscio `DrawerTabLista` (il vero chiede la
//    config del catalogo) rende la ricerca e lo slot `#actions` per riga, e `RowActionsMenu`
//    rende le voci visibili come pulsanti. Il BB `useAzioneRiga` e' finto
//    col registro del DB per i due codici del preventivo (il BB ha il suo
//    spec): qui si prova che la tabella gli passa i codici giusti e ne usa la
//    risposta. Lo store (`createListaStore`, con le opzioni di
//    `createRigheListaStore`), `useDrawerTabLista` e `useFormInline` sono veri.
//
// Indice test:
//   1) su: direzione SU; giu': GIU; poi rilegge ed emette `changed`
//   2) ⭐ spente dove la riga porta il motivo, col motivo nel tooltip
//   3) ⭐ senza `azioniSposta` le frecce restano spente (fail-closed)
//   4) righe non modificabili, o senza `spostaAction`: le voci non ci sono
//   5) uno spostamento rifiutato rilegge comunque e non emette `changed`
//   6) ⭐ note di riga (§7 riga 3): sopra e sotto la riga, l'icona sulla nota
//      interna; «Note della riga» chiama l'azione con la riga, anche a
//      documento non modificabile
//   7) senza `noteRigaAction`: niente voce e niente note a video
// ------------------------------------------------------------

import { describe, it, expect, vi, beforeEach } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

vi.mock('vue-router', () => ({
  useRoute: () => ({ query: {} }),
  useRouter: () => ({ push: vi.fn(), replace: vi.fn() }),
}))

// Il registro (`config.azioni_riga`, seed 15-16): il codice -> la colonna del
// motivo. Un codice che non c'e' e' un'azione non registrata: spenta.
const REGISTRO = { SALI_RIGA_PREVENTIVO: 'sale_blocco_reason', SCENDI_RIGA_PREVENTIVO: 'scende_blocco_reason' }
vi.mock('../composables/useAzioneRiga', () => ({
  useAzioneRiga: (codice) => {
    const motivo = (riga) => (codice in REGISTRO ? (riga?.[REGISTRO[codice]] || undefined) : 'non registrata')
    return { motivo, bloccata: (riga) => Boolean(motivo(riga)) }
  },
}))
const AZIONI = { su: 'SALI_RIGA_PREVENTIVO', giu: 'SCENDI_RIGA_PREVENTIVO' }

const { monta } = await import('../../../test/montaggio')
const { createListaStore } = await import('../stores/createListaStore')
const { default: RigheMasterDetailTable } = await import('./RigheMasterDetailTable.vue')

const DrawerTabListaFinto = defineComponent({
  name: 'DrawerTabListaFinto',
  props: { rows: { type: Array, default: () => [] } },
  setup(props, { slots }) {
    return () => h('div', [
      slots['filtri-sempre']?.(),
      ...props.rows.map((r) => h('div', { class: `riga riga-${r.id}` }, [
        h('div', { class: 'prima' }, slots['riga-prima']?.({ data: r })),
        slots.actions?.({ data: r }),
        h('div', { class: 'dopo' }, slots['riga-dopo']?.({ data: r })),
      ])),
    ])
  },
})

const RowActionsMenuFinto = defineComponent({
  name: 'RowActionsMenuFinto',
  props: { actions: { type: Array, default: () => [] } },
  setup(props) {
    return () => h('span', props.actions
      .filter((a) => a.visible !== false)
      .map((a) => h('button', {
        class: `voce-${a.key}`, disabled: !!a.disabled, title: a.tooltip || null, onClick: a.command,
      }, a.key)))
  },
})

// Come le scrive la vista: la prima non sale, l'ultima non scende.
const RIGHE = [
  { id: 11, riga_nr: 1, sale_blocco_reason: 'GIA_IN_CIMA', scende_blocco_reason: null },
  { id: 12, riga_nr: 2, sale_blocco_reason: null, scende_blocco_reason: null },
  { id: 13, riga_nr: 3, sale_blocco_reason: null, scende_blocco_reason: 'GIA_IN_FONDO' },
]

let n = 0
function creaStore(righe = RIGHE) {
  const fetchPage = vi.fn(async () => ({ data: { data: { results: righe, count: righe.length } } }))
  const store = createListaStore(`righe-master-detail-spec-${++n}`, {
    fetchPage,
    parentField: 'documentoId',
    emittenteParam: 'emittente_fiscale_id',
    startsEmpty: false,
    orderBy: null,
    orderDir: null,
  })()
  return { store, fetchPage }
}

function apri(store, props = {}) {
  return monta(RigheMasterDetailTable, {
    codice: 'vendite.preventivo_righe',
    store,
    parentId: 7,
    emittenteFiscaleId: 3,
    exportFn: vi.fn(),
    deleteAction: vi.fn(),
    titleKey: 'k.titolo',
    newTooltipKey: 'k.nuovo',
    confirmDeleteKey: 'k.conferma',
    deletedMessageKey: 'k.eliminata',
    newLabelKey: 'k.nuova',
    editLabelKey: 'k.modifica',
    ...props,
  }, {
    global: { stubs: { DrawerTabLista: DrawerTabListaFinto, RowActionsMenu: RowActionsMenuFinto } },
  })
}

function voce(w, rigaId, key) {
  return w.find(`.riga-${rigaId} .voce-${key}`)
}

describe('RigheMasterDetailTable — spostare una riga', () => {
  beforeEach(() => { setActivePinia(createPinia()) })

  it('1) su: direzione SU; giu\': GIU; poi rilegge ed emette `changed`', async () => {
    const { store, fetchPage } = creaStore()
    const sposta = vi.fn(async () => ({ data: { data: { riga_id: 12, posizione: 1 } } }))
    const w = apri(store, { spostaAction: sposta, azioniSposta: AZIONI })
    await flushPromises()
    const letture = fetchPage.mock.calls.length

    await voce(w, 12, 'sposta_su').trigger('click')
    await flushPromises()
    expect(sposta).toHaveBeenLastCalledWith(7, 12, 'SU')
    expect(fetchPage.mock.calls.length).toBe(letture + 1)
    expect(w.emitted('changed')).toHaveLength(1)

    await voce(w, 12, 'sposta_giu').trigger('click')
    await flushPromises()
    expect(sposta).toHaveBeenLastCalledWith(7, 12, 'GIU')
  })

  it('2) spente dove la riga porta il motivo, col motivo nel tooltip', async () => {
    const { store } = creaStore()
    const w = apri(store, { spostaAction: vi.fn(), azioniSposta: AZIONI })
    await flushPromises()
    expect(voce(w, 11, 'sposta_su').attributes('disabled')).toBeDefined()
    expect(voce(w, 11, 'sposta_su').attributes('title')).toBe('GIA_IN_CIMA')
    expect(voce(w, 11, 'sposta_giu').attributes('disabled')).toBeUndefined()
    expect(voce(w, 12, 'sposta_su').attributes('disabled')).toBeUndefined()
    expect(voce(w, 12, 'sposta_giu').attributes('disabled')).toBeUndefined()
    expect(voce(w, 13, 'sposta_su').attributes('disabled')).toBeUndefined()
    expect(voce(w, 13, 'sposta_giu').attributes('disabled')).toBeDefined()
    expect(voce(w, 13, 'sposta_giu').attributes('title')).toBe('GIA_IN_FONDO')
  })

  it('3) senza `azioniSposta` le frecce restano spente (fail-closed)', async () => {
    const { store } = creaStore()
    const w = apri(store, { spostaAction: vi.fn() })
    await flushPromises()
    for (const id of [11, 12, 13]) {
      expect(voce(w, id, 'sposta_su').attributes('disabled')).toBeDefined()
      expect(voce(w, id, 'sposta_giu').attributes('disabled')).toBeDefined()
    }
  })

  it('4) righe non modificabili, o senza `spostaAction`: le voci non ci sono', async () => {
    const { store } = creaStore()
    const ferma = apri(store, { spostaAction: vi.fn(), azioniSposta: AZIONI, isModificabile: false })
    await flushPromises()
    expect(ferma.find('.voce-sposta_su').exists()).toBe(false)
    expect(ferma.find('.voce-sposta_giu').exists()).toBe(false)

    const altro = creaStore()
    const senza = apri(altro.store)
    await flushPromises()
    expect(senza.find('.voce-sposta_su').exists()).toBe(false)
    expect(senza.find('.voce-elimina').exists()).toBe(true)
  })

  it('5) uno spostamento rifiutato rilegge comunque e non emette `changed`', async () => {
    const { store, fetchPage } = creaStore()
    const errore = Object.assign(new Error('al bordo'), {
      response: { status: 409, data: { code: 'E_RIGA_SPOSTAMENTO_AL_BORDO', message: 'al bordo' } },
    })
    const sposta = vi.fn(async () => { throw errore })
    const w = apri(store, { spostaAction: sposta, azioniSposta: AZIONI })
    await flushPromises()
    const letture = fetchPage.mock.calls.length

    await voce(w, 12, 'sposta_giu').trigger('click')
    await flushPromises()
    expect(sposta).toHaveBeenCalledTimes(1)
    expect(fetchPage.mock.calls.length).toBe(letture + 1)
    expect(w.emitted('changed')).toBeUndefined()
    // La voce torna accesa: il gesto e' finito.
    expect(voce(w, 12, 'sposta_giu').attributes('disabled')).toBeUndefined()
  })
})

// Come le porta la pagina `righe/lista/` (BB BE `NoteDiRigaPaginaMixin`).
const RIGHE_CON_NOTE = [
  {
    id: 21,
    riga_nr: 1,
    note_prima: [{ id: 1, testo: 'SOPRA', testo_md: 'SOPRA', in_stampa: true }],
    note_dopo: [
      { id: 2, testo: 'SOTTO', testo_md: 'SOTTO', in_stampa: true },
      { id: 3, testo: 'INTERNA', testo_md: 'INTERNA', in_stampa: false },
    ],
  },
  { id: 22, riga_nr: 2, note_prima: [], note_dopo: [] },
]

describe('RigheMasterDetailTable — note di riga', () => {
  beforeEach(() => { setActivePinia(createPinia()) })

  it('6) sopra e sotto la riga; «Note della riga» anche a documento fermo', async () => {
    const { store } = creaStore(RIGHE_CON_NOTE)
    const noteRiga = vi.fn()
    const w = apri(store, { noteRigaAction: noteRiga, isModificabile: false })
    await flushPromises()

    expect(w.find('.riga-21 .prima').text()).toBe('SOPRA')
    expect(w.find('.riga-21 .dopo').text()).toContain('SOTTO')
    expect(w.find('.riga-21 .dopo').text()).toContain('INTERNA')
    // L'icona «non si stampa» solo sulla nota interna.
    expect(w.findAll('.riga-21 .dopo .app-note-di-riga__icona')).toHaveLength(1)
    // Una riga senza note non rende niente.
    expect(w.find('.riga-22 .prima').text()).toBe('')
    expect(w.find('.riga-22 .app-note-di-riga').exists()).toBe(false)

    await voce(w, 21, 'note_riga').trigger('click')
    expect(noteRiga).toHaveBeenCalledWith(RIGHE_CON_NOTE[0])
    // A documento fermo «elimina» non c'e', la voce delle note si'.
    expect(voce(w, 21, 'elimina').exists()).toBe(false)
  })

  it('7) senza `noteRigaAction`: niente voce e niente note a video', async () => {
    const { store } = creaStore(RIGHE_CON_NOTE)
    const w = apri(store)
    await flushPromises()
    expect(voce(w, 21, 'note_riga').exists()).toBe(false)
    expect(w.find('.app-note-di-riga').exists()).toBe(false)
  })
})
