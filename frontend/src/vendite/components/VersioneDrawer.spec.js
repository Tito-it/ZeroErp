// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il cablaggio dei motivi nel drawer delle righe di una versione di
//        listino (registro-residui-aperti, residui di
//        brief-db-stati-documento-dal-vocabolario, 2026-12-13): QUALE riga
//        da' il motivo a QUALE gesto. `useAzioneRiga` ha il suo spec; qui si
//        prova che il drawer gli passi la riga giusta:
//          - della VERSIONE: «Nuovo», la variazione, i prezzi del kit, la
//            periodicita' del kit e l'eliminazione di un kit;
//          - della RIGA di listino: la modifica (clic), la rettifica e
//            l'eliminazione di una riga semplice.
//        E i prezzi del kit fuori dalla bozza: il dialog si apre in SOLA
//        LETTURA col motivo della versione (dal 2026-12-13; prima non si
//        apriva).
//
// ⚠️ Si fingono i CONTORNI: il client HTTP (`../api/listini`), il registro
//    delle azioni (`useAzioneRiga`, qui un registro finto che legge una
//    colonna per azione, come quello vero), le UdM dell'articolo, il guscio
//    della lista (`ListaConfigurabile`, il vero chiede la config del
//    catalogo), il kebab, la barra azioni e i dialog. Il drawer, il suo
//    store, `useFormInline` e `useListaConfigurabilePage` sono quelli veri.
//
// ⭐ Ogni azione ha la SUA colonna nel registro finto, e ogni test mette il
//    motivo su una riga sola: se il drawer passasse la riga sbagliata, il
//    gesto risulterebbe acceso.
//
// Indice test:
//   1) «Nuovo» e la variazione leggono il motivo dalla VERSIONE, non da una riga
//   2) riga semplice: rettifica ed eliminazione leggono il motivo dalla RIGA
//   3) kit: periodicita' ed eliminazione leggono il motivo dalla VERSIONE
//   4) il clic su una riga semplice apre il form solo se la RIGA si modifica
//   5) kit in bozza: il dialog dei prezzi si apre scrivibile
//   6) ⭐ kit fuori bozza: il dialog si apre in sola lettura, col motivo della versione, e non salva
//   7) drawer in sola lettura: il dialog del kit si apre in sola lettura, senza motivo
//   8) ⭐ il salvataggio del kit va per LEGAME: due legami dello stesso componente, due righe
// ------------------------------------------------------------

import { describe, it, expect, vi, beforeEach } from 'vitest'
import { defineComponent, h, ref } from 'vue'
import { flushPromises } from '@vue/test-utils'

vi.mock('vue-router', () => ({
  useRoute: () => ({ query: {} }),
  useRouter: () => ({ push: vi.fn(), replace: vi.fn() }),
}))
vi.mock('../api/listini', () => ({
  listRighe: vi.fn(),
  createRiga: vi.fn(),
  updateRiga: vi.fn(),
  deleteRiga: vi.fn(),
  rettificaRiga: vi.fn(),
  previewBundleComponenti: vi.fn(),
  saveBundleComponenti: vi.fn(),
  deleteBundleComponenti: vi.fn(),
  saveKitPeriodicita: vi.fn(),
}))
// Il registro finto: una colonna del motivo per azione, come
// `config.azioni_riga.colonna_motivo`. Il motivo e' il valore della colonna.
const COLONNA = {
  AGGIUNGI_RIGA_LISTINO: 'aggiungi_blocco',
  VARIA_PREZZI_LISTINO: 'varia_blocco',
  PREZZI_BUNDLE_LISTINO: 'bundle_blocco',
  PERIODICITA_KIT_LISTINO: 'kit_blocco',
  MODIFICA_RIGA_LISTINO: 'modifica_blocco',
  RETTIFICA_RIGA_LISTINO: 'rettifica_blocco',
}
vi.mock('../../core/composables/useAzioneRiga', () => ({
  useAzioneRiga: (codice) => {
    const motivo = (riga) => riga?.[COLONNA[codice]] || undefined
    return { motivo, bloccata: (riga) => Boolean(motivo(riga)) }
  },
}))
vi.mock('../../catalogo/composables/useArticoloUomOptions', () => ({
  useArticoloUomOptions: () => ({
    uomOptions: ref([]),
    uomLoading: ref(false),
    loadUomPerArticolo: vi.fn(async () => []),
    pickBaseUomId: () => null,
    resetUomOptions: vi.fn(),
  }),
}))

const { listRighe, saveBundleComponenti, previewBundleComponenti } = await import('../api/listini')
const { monta } = await import('../../../test/montaggio')
const { READONLY_KEY } = await import('../../core/composables/useReadonlyMode')
const { default: VersioneDrawer } = await import('./VersioneDrawer.vue')

const AppDrawerFinto = defineComponent({
  name: 'AppDrawerFinto',
  setup(_p, { slots }) { return () => h('div', slots.default?.()) },
})
// Il guscio della lista: una riga per elemento, cliccabile, col suo kebab.
const ListaConfigurabileFinta = defineComponent({
  name: 'ListaConfigurabileFinta',
  props: { rows: { type: Array, default: () => [] } },
  emits: ['row-click'],
  setup(props, { slots, emit }) {
    return () => h('div', props.rows.map((r) =>
      h('div', { class: 'riga', 'data-key': r.row_key }, [
        h('span', { class: 'apri', onClick: () => emit('row-click', r) }, r.articolo_codice),
        slots.actions?.({ data: r }),
      ])))
  },
})
// Kebab e barra: un pulsante per azione visibile, spento col suo motivo nel `title`.
const pulsanti = (actions) => actions.filter((a) => a.visible !== false).map((a) =>
  h('button', {
    class: `azione-${a.key}`,
    disabled: Boolean(a.disabled),
    title: a.tooltip ?? '',
    onClick: a.command,
  }, a.key))
const RowActionsMenuFinto = defineComponent({
  name: 'RowActionsMenuFinto',
  props: { actions: { type: Array, default: () => [] } },
  setup(props) { return () => h('span', pulsanti(props.actions)) },
})
const PageActionsBarFinta = defineComponent({
  name: 'PageActionsBarFinta',
  props: { actions: { type: Array, default: () => [] } },
  setup(props) { return () => h('div', { class: 'barra' }, pulsanti(props.actions)) },
})
const ComponentiDialogFinto = defineComponent({
  name: 'ComponentiDialog',
  props: {
    readonly: { type: Boolean, default: false },
    motivoSolaLettura: { type: String, default: null },
    articolo: { type: Object, default: null },
    apiPreview: { type: Function, default: null },
    chiaveRiga: { type: String, default: 'componente_id' },
    richiedeUomQuantita: { type: Boolean, default: true },
    mostraPeriodo: { type: Boolean, default: false },
  },
  emits: ['confirm'],
  setup() { return () => h('div', { class: 'dialog-kit' }) },
})

const SEMPLICE = {
  id: 1, row_key: '1', is_composito: false, articolo_id: 'a-1', articolo_codice: 'ART1',
  articolo_descrizione: 'Articolo', uom_id: 3, prezzo: '10', periodicita: null,
}
const KIT = {
  row_key: 'composito:k-1', is_composito: true, articolo_id: 'k-1', articolo_codice: 'KIT1',
  articolo_descrizione: 'Kit', n_componenti_bundle: 2,
}
const BOZZA = { id: 101, codice_versione: 'V1', stato: 'BOZZA' }

function apri(versione = BOZZA, righe = [SEMPLICE, KIT], { readonly = false } = {}) {
  listRighe.mockResolvedValue({ data: { data: { results: righe, count: righe.length } } })
  return monta(VersioneDrawer, { visible: true, listinoId: 10, versione }, {
    provide: { [READONLY_KEY]: ref(readonly) },
    global: {
      stubs: {
        AppDrawer: AppDrawerFinto,
        ListaConfigurabile: ListaConfigurabileFinta,
        RowActionsMenu: RowActionsMenuFinto,
        PageActionsBar: PageActionsBarFinta,
        ComponentiDialog: ComponentiDialogFinto,
        FiltriLista: true,
        ListaConfigStatusTag: true,
        ApplicaVariazioneDialog: true,
        MotivoDialog: true,
        AppDialog: true,
        ArticoloLookup: true,
        PeriodicitaSelect: true,
      },
    },
  })
}

const riga = (w, r) => w.find(`.riga[data-key="${r.row_key}"]`)

describe('VersioneDrawer — quale riga da\' il motivo a quale gesto', () => {
  beforeEach(() => {
    listRighe.mockReset()
    saveBundleComponenti.mockReset()
  })

  it('1) «Nuovo» e la variazione leggono il motivo dalla VERSIONE, non da una riga', async () => {
    // Il motivo sulla riga non deve spegnere la barra...
    let w = apri(BOZZA, [{ ...SEMPLICE, aggiungi_blocco: 'X', varia_blocco: 'X' }])
    await flushPromises()
    expect(w.find('.barra .azione-new').attributes('disabled')).toBeUndefined()
    expect(w.find('.barra .azione-variazione').attributes('disabled')).toBeUndefined()
    w.unmount()
    // ...quello sulla versione si'.
    w = apri({ ...BOZZA, aggiungi_blocco: 'versione attiva', varia_blocco: 'versione chiusa' })
    await flushPromises()
    expect(w.find('.barra .azione-new').attributes('disabled')).toBeDefined()
    expect(w.find('.barra .azione-new').attributes('title')).toBe('versione attiva')
    expect(w.find('.barra .azione-variazione').attributes('title')).toBe('versione chiusa')
  })

  it('2) riga semplice: rettifica ed eliminazione leggono il motivo dalla RIGA', async () => {
    const versione = { ...BOZZA, rettifica_blocco: 'X', modifica_blocco: 'X' }
    const w = apri(versione, [SEMPLICE, { ...SEMPLICE, id: 2, row_key: '2', rettifica_blocco: 'non in vigore', modifica_blocco: 'riga ferma' }])
    await flushPromises()
    expect(riga(w, SEMPLICE).find('.azione-rettifica-riga').attributes('disabled')).toBeUndefined()
    expect(riga(w, SEMPLICE).find('.azione-elimina-riga').attributes('disabled')).toBeUndefined()
    const ferma = w.find('.riga[data-key="2"]')
    expect(ferma.find('.azione-rettifica-riga').attributes('title')).toBe('non in vigore')
    expect(ferma.find('.azione-elimina-riga').attributes('title')).toBe('riga ferma')
  })

  it('3) kit: periodicita\' ed eliminazione leggono il motivo dalla VERSIONE', async () => {
    let w = apri(BOZZA, [{ ...KIT, kit_blocco: 'X', bundle_blocco: 'X' }])
    await flushPromises()
    expect(riga(w, KIT).find('.azione-periodicita-kit').attributes('disabled')).toBeUndefined()
    expect(riga(w, KIT).find('.azione-elimina-riga').attributes('disabled')).toBeUndefined()
    // Il kit non ha la rettifica: e' una voce delle righe semplici.
    expect(riga(w, KIT).find('.azione-rettifica-riga').exists()).toBe(false)
    w.unmount()
    w = apri({ ...BOZZA, kit_blocco: 'ritmo fermo', bundle_blocco: 'prezzi fermi' }, [KIT])
    await flushPromises()
    expect(riga(w, KIT).find('.azione-periodicita-kit').attributes('title')).toBe('ritmo fermo')
    expect(riga(w, KIT).find('.azione-elimina-riga').attributes('title')).toBe('prezzi fermi')
  })

  it('4) il clic su una riga semplice apre il form solo se la RIGA si modifica', async () => {
    let w = apri({ ...BOZZA, modifica_blocco: 'X' }, [SEMPLICE])
    await flushPromises()
    await riga(w, SEMPLICE).find('.apri').trigger('click')
    expect(w.find('h4').exists()).toBe(true)
    expect(w.find('h4').text()).toBe('vendite.listini.modifica_riga')
    w.unmount()
    w = apri(BOZZA, [{ ...SEMPLICE, modifica_blocco: 'riga ferma' }])
    await flushPromises()
    await w.find('.riga .apri').trigger('click')
    expect(w.find('h4').exists()).toBe(false)
  })

  it('5) kit in bozza: il dialog dei prezzi si apre scrivibile', async () => {
    const w = apri(BOZZA, [KIT])
    await flushPromises()
    await riga(w, KIT).find('.apri').trigger('click')
    const dialog = w.findComponent({ name: 'ComponentiDialog' })
    expect(dialog.exists()).toBe(true)
    expect(dialog.props('readonly')).toBe(false)
    expect(dialog.props('articolo').id).toBe('k-1')
  })

  it('6) ⭐ kit fuori bozza: il dialog si apre in sola lettura, col motivo della versione, e non salva', async () => {
    // Il motivo sta sulla VERSIONE; sulla riga del kit no.
    const w = apri({ ...BOZZA, stato: 'ATTIVA', bundle_blocco: 'versione attiva' }, [KIT])
    await flushPromises()
    await riga(w, KIT).find('.apri').trigger('click')
    const dialog = w.findComponent({ name: 'ComponentiDialog' })
    expect(dialog.exists()).toBe(true)
    expect(dialog.props('readonly')).toBe(true)
    expect(dialog.props('motivoSolaLettura')).toBe('versione attiva')
    // Anche se il dialog emettesse una conferma, il drawer non scrive.
    dialog.vm.$emit('confirm', { overrides: { c1: '5' } })
    await flushPromises()
    expect(saveBundleComponenti).not.toHaveBeenCalled()
  })

  it('7) drawer in sola lettura: il dialog del kit si apre in sola lettura, senza motivo', async () => {
    const w = apri(BOZZA, [KIT], { readonly: true })
    await flushPromises()
    await riga(w, KIT).find('.apri').trigger('click')
    const dialog = w.findComponent({ name: 'ComponentiDialog' })
    expect(dialog.props('readonly')).toBe(true)
    expect(dialog.props('motivoSolaLettura')).toBeNull()
  })

  it('8) ⭐ il salvataggio del kit va per LEGAME: due legami dello stesso componente, due righe', async () => {
    previewBundleComponenti.mockResolvedValue({ data: { data: [
      { articolo_componente_id: 'L-a', componente_id: 'F1', iva_id: 4 },
      { articolo_componente_id: 'L-b', componente_id: 'F1', iva_id: 4 },
    ] } })
    saveBundleComponenti.mockResolvedValue({ data: { data: {} } })
    const w = apri(BOZZA, [KIT])
    await flushPromises()
    await riga(w, KIT).find('.apri').trigger('click')
    const dialog = w.findComponent({ name: 'ComponentiDialog' })
    // Niente UdM scritta a mano: il listino dichiara che non gli serve.
    expect(dialog.props('richiedeUomQuantita')).toBe(false)
    expect(dialog.props('chiaveRiga')).toBe('articolo_componente_id')
    expect(dialog.props('mostraPeriodo')).toBe(true)
    // Il dialog legge l'anteprima (qui la si chiama come farebbe lui), poi conferma.
    await dialog.props('apiPreview')(101, { articolo_id: 'k-1' })
    dialog.vm.$emit('confirm', { overrides: { 'L-a': '4', 'L-b': '6' } })
    await flushPromises()
    expect(saveBundleComponenti).toHaveBeenCalledTimes(1)
    expect(saveBundleComponenti.mock.calls[0][3]).toEqual([
      { articolo_componente_id: 'L-a', articolo_figlio_id: 'F1', prezzo: '4', iva_id: 4 },
      { articolo_componente_id: 'L-b', articolo_figlio_id: 'F1', prezzo: '6', iva_id: 4 },
    ])
  })
})
