// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: La coda delle domande d'iscrizione (R-B6-1 del
//        brief-db-accessi-area-clienti): stato e motivo tradotti dalle chiavi
//        della vista, i gesti spenti col motivo del DB (R-B6-2), «Approva»
//        con l'esito dell'invito, «Rifiuta» col motivo.
// Note: si monta la vista vera; sono finti le API (il registro delle azioni
//       di riga compreso), lo scaffolding della pagina, la conferma (accetta
//       subito) e `ListaConfigurabile`, ridotta alle celle e al kebab delle
//       righe.
//
// Indice test:
//   1) il filtro di partenza e' `RICHIESTA`
//   2) stato e motivo dalle chiavi della vista; una chiave che manca mostra il
//      codice, mai il percorso
//   3) «Approva» e «Rifiuta» spenti col motivo della riga (l'altra azienda, la
//      domanda chiusa), accesi senza; in consultazione non ci sono
//   4) «Approva» con l'invito: la chiamata, l'esito dell'invito (BB
//      `useEsitoInvito`, anche a email non partita), la coda riletta
//   5) «Approva» che chiude rifiutata (veste revocata): un avviso, niente
//      esito d'invito
//   6) «Rifiuta»: il motivo arriva al verbo e il dialog si chiude; un rifiuto
//      del backend lascia il dialog aperto col campo segnato
// ------------------------------------------------------------

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, ref } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

const approvaIscrizione = vi.fn()
const rifiutaIscrizione = vi.fn()
const reload = vi.fn()
const notificaEsitoInvito = vi.fn()
const warn = vi.fn()
const success = vi.fn()
const readonly = ref(false)

vi.mock('../api/anagrafiche', () => ({
  listIscrizioni: vi.fn(),
  getIscrizione: vi.fn().mockResolvedValue({ data: { data: null } }),
  approvaIscrizione: (...a) => approvaIscrizione(...a),
  rifiutaIscrizione: (...a) => rifiutaIscrizione(...a),
}))
// Il registro `config.azioni_riga` con le due righe di R-B6-2 (CSV 13 e 14).
vi.mock('../../core/apiCore', async (originale) => ({
  ...(await originale()),
  lookupAzioniRiga: vi.fn().mockResolvedValue({ data: { data: { results: [
    { codice_interno: 'APPROVA_ISCRIZIONE', colonna_motivo: 'approvazione_blocco_reason',
      colonna_motivo_chiave: 'approvazione_blocco_reason_key' },
    { codice_interno: 'RIFIUTA_ISCRIZIONE', colonna_motivo: 'rifiuto_blocco_reason',
      colonna_motivo_chiave: 'rifiuto_blocco_reason_key' },
  ] } } }),
}))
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
vi.mock('../../core/composables/useReadonlyMode', async (originale) => {
  const { ref: r } = await import('vue')
  return {
    ...(await originale()),
    useReadonlyMode: () => ({ isReadonly: readonly, isBlocked: r(false) }),
  }
})
vi.mock('../../core/composables/useConfirmAction', () => ({
  useConfirmAction: () => ({ confirmAction: ({ onAccept }) => onAccept() }),
}))
vi.mock('../../core/composables/useEsitoInvito', () => ({
  useEsitoInvito: () => ({ notificaEsitoInvito: (...a) => notificaEsitoInvito(...a) }),
}))
vi.mock('../../core/composables/useNotify', () => ({
  useNotify: () => ({ success, warn, error: vi.fn(), info: vi.fn(), systemError: vi.fn() }),
}))

const { monta } = await import('../../../test/montaggio')
const { utenteConPermessi } = await import('../../../test/permessi')
const { nellaScheda } = await import('../../core/stores/storeDellaScheda')
const { useIscrizioniStore } = await import('../stores/iscrizioni')
const { default: IscrizioniView } = await import('./IscrizioniView.vue')

const comeAxios = (data) => ({ data: { data } })

const ListaFinta = defineComponent({
  name: 'ListaFinta',
  props: { rows: { type: Array, default: () => [] } },
  setup(props, { slots }) {
    return () => h('div', props.rows.map(r => h('div', { class: 'riga', 'data-id': r.id }, [
      h('span', { class: 'cella-stato' }, slots['cell-stato']?.({ data: r })),
      h('span', { class: 'cella-motivo' }, slots['cell-motivo']?.({ data: r })),
      slots.actions?.({ data: r }),
    ])))
  },
})
const Vuoto = defineComponent({ render: () => null })
const KebabFinto = defineComponent({
  name: 'RowActionsMenu',
  props: { row: { type: Object, default: null }, actions: { type: Array, default: () => [] } },
  render: () => null,
})

const MESSAGGI = {
  anagrafiche: { iscrizioni: {
    stato: { richiesta: 'Da decidere', confermata: 'Confermata' },
    motivo: { da_verificare: 'Il soggetto è da verificare' },
    decisione_blocco: {
      altra_azienda: 'La domanda è di un\'altra azienda',
      non_in_richiesta: 'La domanda non aspetta più un operatore',
    },
  } },
}

const BLOCCO = (reason) => {
  const key = reason && `anagrafiche.iscrizioni.decisione_blocco.${reason.toLowerCase()}`
  return {
    approvazione_blocco_reason: reason, approvazione_blocco_reason_key: key,
    rifiuto_blocco_reason: reason, rifiuto_blocco_reason_key: key,
  }
}

const RIGHE = [
  { id: 1, stato: 'RICHIESTA', stato_key: 'anagrafiche.iscrizioni.stato.richiesta',
    motivo: 'DA_VERIFICARE', motivo_key: 'anagrafiche.iscrizioni.motivo.da_verificare',
    ragione_sociale_completa: 'Rossi Mario', ...BLOCCO(null) },
  { id: 2, stato: 'CONFERMATA', stato_key: 'anagrafiche.iscrizioni.stato.confermata',
    motivo: 'NUOVO_CODICE', motivo_key: 'anagrafiche.iscrizioni.motivo.nuovo_codice',
    ragione_sociale_completa: 'Bianchi Anna', ...BLOCCO('NON_IN_RICHIESTA') },
  // In RICHIESTA, ma di un'altra azienda del perimetro: la decide un suo operatore.
  { id: 3, stato: 'RICHIESTA', stato_key: 'anagrafiche.iscrizioni.stato.richiesta',
    motivo: 'DA_VERIFICARE', motivo_key: 'anagrafiche.iscrizioni.motivo.da_verificare',
    ragione_sociale_completa: 'Verdi Luca', ...BLOCCO('ALTRA_AZIENDA') },
]

async function montaCoda() {
  const w = monta(IscrizioniView, {}, {
    messages: MESSAGGI,
    global: {
      stubs: {
        ListaConfigurabile: ListaFinta,
        RowActionsMenu: KebabFinto,
        IscrizioneDrawer: Vuoto,
        PageActionsBar: Vuoto,
      },
    },
  })
  // La vista montata senza scheda usa lo store unico: lo stesso di qui.
  const store = nellaScheda(null, () => useIscrizioniStore())
  store.items = RIGHE.map(r => ({ ...r }))
  await flushPromises()
  return { w, store }
}

function azioni(w, id) {
  return w.findAllComponents({ name: 'RowActionsMenu' })
    .find(c => c.props('row').id === id).props('actions')
}
const azione = (w, id, key) => azioni(w, id).find(a => a.key === key)

describe('IscrizioniView — la coda delle domande', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    utenteConPermessi({ aree: { anagrafiche: 'TUTTO' } })
    readonly.value = false
    for (const f of [approvaIscrizione, rifiutaIscrizione, reload, notificaEsitoInvito, warn, success]) f.mockReset()
  })
  afterEach(() => vi.clearAllTimers())

  it('1) il filtro di partenza e\' RICHIESTA', async () => {
    const { store } = await montaCoda()
    expect(store.filters.stato).toBe('RICHIESTA')
  })

  it('2) stato e motivo dalle chiavi; la chiave che manca mostra il codice', async () => {
    const { w } = await montaCoda()
    const righe = w.findAll('.riga')
    expect(righe[0].find('.cella-stato').text()).toBe('Da decidere')
    expect(righe[0].find('.cella-motivo').text()).toBe('Il soggetto è da verificare')
    expect(righe[1].find('.cella-motivo').text()).toBe('NUOVO_CODICE')
  })

  it('3) i gesti spenti col motivo del DB, e mai in consultazione', async () => {
    const { w } = await montaCoda()
    expect(azione(w, 1, 'approva').disabled).toBe(false)
    expect(azione(w, 1, 'rifiuta').disabled).toBe(false)
    expect(azione(w, 1, 'approva').tooltip).toBeUndefined()
    expect(azione(w, 2, 'approva')).toMatchObject({
      disabled: true, tooltip: 'La domanda non aspetta più un operatore' })
    expect(azione(w, 2, 'apri').disabled).toBeFalsy()
    // La stessa RICHIESTA, di un'altra azienda: lo stato non basta, decide il DB.
    expect(azione(w, 3, 'approva')).toMatchObject({
      disabled: true, tooltip: 'La domanda è di un\'altra azienda' })
    expect(azione(w, 3, 'rifiuta').disabled).toBe(true)

    // Approvare scrive anche i recapiti: senza quel permesso e' spenta, e
    // rifiutare no.
    utenteConPermessi({ aree: { anagrafiche: 'TUTTO' }, oggetti: { 'anagrafiche.contatto': 'LETTURA' } })
    await flushPromises()
    expect(azione(w, 1, 'approva')).toMatchObject({
      disabled: true, tooltip: 'anagrafiche.permessi_figli.scrittura_mancante' })
    expect(azione(w, 1, 'rifiuta').disabled).toBe(false)

    readonly.value = true
    await flushPromises()
    expect(azione(w, 1, 'approva').visible).toBe(false)
    expect(azione(w, 1, 'rifiuta').visible).toBe(false)
  })

  it('4) «Approva» con l\'invito: esito dell\'invito e coda riletta', async () => {
    const invito = { inviato: false, email: 'm***@x.it', is_cross: false }
    approvaIscrizione.mockResolvedValue(comeAxios({ esito: 'CONFERMATA', invito }))
    const { w } = await montaCoda()
    azione(w, 1, 'approva').command()
    await flushPromises()
    expect(approvaIscrizione).toHaveBeenCalledWith(1)
    // L'invito non partito lo dice il BB (avviso), non un «approvata» muto.
    expect(notificaEsitoInvito).toHaveBeenCalledWith(invito, 'anagrafiche.iscrizioni.approvata_invito')
    expect(success).not.toHaveBeenCalled()
    expect(reload).toHaveBeenCalled()
  })

  it('5) «Approva» che chiude rifiutata: un avviso, nessun esito d\'invito', async () => {
    approvaIscrizione.mockResolvedValue(comeAxios({ esito: 'RIFIUTATA', invito: null }))
    const { w } = await montaCoda()
    azione(w, 1, 'approva').command()
    await flushPromises()
    expect(warn).toHaveBeenCalledWith('anagrafiche.iscrizioni.approvata_veste_revocata')
    expect(notificaEsitoInvito).not.toHaveBeenCalled()
  })

  it('6) «Rifiuta»: il motivo al verbo; un rifiuto del backend lascia il dialog aperto', async () => {
    const { w } = await montaCoda()
    azione(w, 1, 'rifiuta').command()
    await flushPromises()
    const dialog = () => w.findComponent({ name: 'MotivoDialog' })
    expect(dialog().props('visible')).toBe(true)

    rifiutaIscrizione.mockRejectedValueOnce({
      response: { status: 400, data: { error: {
        code: 'E_ISCRIZIONE_MOTIVO_OBBLIGATORIO', message: 'Il motivo serve', fields: ['motivo'],
      } } },
    })
    dialog().vm.$emit('conferma', null)
    await flushPromises()
    expect(dialog().props('visible')).toBe(true)
    expect(dialog().props('invalid')).toBe(true)

    rifiutaIscrizione.mockResolvedValueOnce(comeAxios({ esito: 'RIFIUTATA' }))
    dialog().vm.$emit('conferma', 'Non è il titolare')
    await flushPromises()
    expect(rifiutaIscrizione).toHaveBeenLastCalledWith(1, 'Non è il titolare')
    expect(dialog().props('visible')).toBe(false)
    expect(reload).toHaveBeenCalled()
  })
})
