// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la coda delle richieste di prezzo del negozio, lato operatore: chi vede
//        i gesti, quando sono spenti, e che cosa parte.
// Note: si monta la vista vera col dialog vero; finti le API, lo scaffolding
//       della pagina e la lista, ridotta a stato e kebab.
//
// Indice test:
//   1) parte dalle richieste in attesa
//   2) i gesti spenti col motivo del DB; senza l'azione non ci sono; «fai
//      ripartire» solo sull'avviso fallito
//   3) dare il prezzo: spento finche' manca qualcosa, poi prezzo e giorno
//   4) un rifiuto del backend lascia il dialog aperto col campo segnato
//   5) rifiutare col motivo; far ripartire l'avviso
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'
import DatePicker from 'primevue/datepicker'
import InputNumber from 'primevue/inputnumber'

const api = vi.hoisted(() => ({
  listRichiestePrezzo: vi.fn(), rispondiRichiestaPrezzo: vi.fn(),
  rifiutaRichiestaPrezzo: vi.fn(), ripartiAvvisoPrezzo: vi.fn(),
}))
const reload = vi.fn()
vi.mock('../api/negozio', () => api)
vi.mock('../../core/apiCore', async (originale) => ({
  ...(await originale()),
  lookupAzioniRiga: vi.fn().mockResolvedValue({ data: { data: { results: [
    ['RISPONDI_RICHIESTA_PREZZO', 'risposta'], ['RIFIUTA_RICHIESTA_PREZZO', 'rifiuto'],
    ['RIPARTI_AVVISO_PREZZO', 'avviso_riparti'],
  ].map(([codice_interno, c]) => ({
    codice_interno, colonna_motivo: `${c}_blocco_reason`, colonna_motivo_chiave: `${c}_blocco_reason_key`,
  })) } } }),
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
vi.mock('../../core/composables/useNotify', () => ({
  useNotify: () => ({ success: vi.fn(), error: vi.fn(), warn: vi.fn(), systemError: vi.fn(), errorConAzioni: vi.fn() }),
}))

const { monta } = await import('../../../test/montaggio')
const { utenteConPermessi } = await import('../../../test/permessi')
const { useAuthStore } = await import('../../stores/auth')
const { nellaScheda } = await import('../../core/stores/storeDellaScheda')
const { useNegozioRichiestePrezzoStore } = await import('../stores/negozioRichiestePrezzo')
const { default: Vista } = await import('./NegozioRichiestePrezzoView.vue')

const Lista = defineComponent({
  props: { rows: { type: Array, default: () => [] } },
  setup: (p, { slots }) => () => h('div', p.rows.map((r) => h('div', [slots['cell-stato']?.({ data: r }), slots.actions?.({ data: r })]))),
})
const Kebab = defineComponent({
  name: 'RowActionsMenu',
  props: { row: { type: Object, default: null }, actions: { type: Array, default: () => [] } },
  render: () => null,
})
const riga = (riga_id, extra = {}) => ({
  riga_id, stato: 'IN_ATTESA', cliente_ragione_sociale: 'Rossi Srl', articolo_codice: 'VLV', articolo_descrizione: 'Valvola',
  quantita: '3.000000', uom_codice: 'pz', avviso_stato: null, ...extra,
})
const MOTIVO = 'shop.richieste_prezzo.azione_reason.non_in_attesa'

async function apri({ azione = true } = {}) {
  utenteConPermessi({ aree: { vendite: 'TUTTO' } })
  vi.spyOn(useAuthStore(), 'isActionAllowed').mockReturnValue(azione)
  const w = monta(Vista, {}, {
    messages: { shop: { richieste_prezzo: { azione_reason: { non_in_attesa: 'Non è più in attesa' } } } },
    global: { stubs: { ListaConfigurabile: Lista, RowActionsMenu: Kebab, PageActionsBar: true, teleport: true } },
  })
  const store = nellaScheda(null, () => useNegozioRichiestePrezzoStore())
  store.items = [
    riga(1),
    riga(2, {
      stato: 'RISPOSTA', avviso_stato: 'FALLITA', risposta_blocco_reason: 'X', risposta_blocco_reason_key: MOTIVO,
      rifiuto_blocco_reason: 'X', rifiuto_blocco_reason_key: MOTIVO,
    }),
  ]
  await flushPromises()
  const azioneDi = (id, key) => w.findAllComponents({ name: 'RowActionsMenu' })
    .find((k) => k.props('row').riga_id === id).props('actions').find((a) => a.key === key)
  return { w, store, azioneDi }
}

describe('richieste di prezzo del negozio', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    reload.mockReset()
    Object.values(api).forEach((f) => f.mockReset().mockResolvedValue({ data: { data: { riga_id: 1 } } }))
  })

  it('1) parte dalle richieste in attesa', async () => {
    expect((await apri()).store.filters.stato).toBe('IN_ATTESA')
  })

  it('2) i gesti', async () => {
    const { azioneDi } = await apri()
    expect(azioneDi(1, 'rispondi')).toMatchObject({ visible: true, disabled: false })
    expect(azioneDi(2, 'rispondi')).toMatchObject({ disabled: true, tooltip: 'Non è più in attesa' })
    expect(azioneDi(2, 'rifiuta').disabled).toBe(true)
    expect([azioneDi(1, 'riparti').visible, azioneDi(2, 'riparti').visible]).toEqual([false, true])

    setActivePinia(createPinia())
    const senza = await apri({ azione: false })
    for (const key of ['rispondi', 'rifiuta', 'riparti']) expect(senza.azioneDi(2, key).visible).toBe(false)
  })

  async function compila(w, prezzo, giorno) {
    w.findComponent(InputNumber).vm.$emit('update:modelValue', prezzo)
    w.findComponent(DatePicker).vm.$emit('update:modelValue', giorno)
    await flushPromises()
  }
  const dialogo = (w) => w.findComponent({ name: 'RispondiPrezzoDialog' })
  const appDialog = (w) => dialogo(w).findComponent({ name: 'AppDialog' })

  it('3) dare il prezzo', async () => {
    const { w, azioneDi } = await apri()
    azioneDi(1, 'rispondi').command()
    await flushPromises()
    expect(appDialog(w).props('saveDisabled')).toBe(true)
    await compila(w, 0, new Date(2027, 0, 5))
    expect(appDialog(w).props('saveDisabled')).toBe(true)
    await compila(w, 80.5, new Date(2027, 0, 5))
    expect(appDialog(w).props('saveDisabled')).toBe(false)
    appDialog(w).vm.$emit('save')
    await flushPromises()
    expect(api.rispondiRichiestaPrezzo).toHaveBeenCalledWith(1, { prezzo: 80.5, valido_fino: '2027-01-05' })
    expect(dialogo(w).props('visible')).toBe(false)
    expect(reload).toHaveBeenCalled()
  })

  it('4) il rifiuto del backend', async () => {
    api.rispondiRichiestaPrezzo.mockRejectedValue({ response: { status: 400, data: { error: {
      code: 'E_SHOP_SCADENZA_NON_VALIDA', message: 'x', fields: ['valido_fino'],
    } } } })
    const { w, azioneDi } = await apri()
    azioneDi(1, 'rispondi').command()
    await flushPromises()
    await compila(w, 5, new Date(2027, 0, 5))
    appDialog(w).vm.$emit('save')
    await flushPromises()
    expect(dialogo(w).props('visible')).toBe(true)
    expect(dialogo(w).props('campiErrati')).toEqual(['valido_fino'])
  })

  it('5) rifiutare, e far ripartire l\'avviso', async () => {
    const { w, azioneDi } = await apri()
    azioneDi(1, 'rifiuta').command()
    await flushPromises()
    const motivo = w.findComponent({ name: 'MotivoDialog' })
    expect(motivo.props('visible')).toBe(true)
    motivo.vm.$emit('conferma', 'Fuori produzione')
    await flushPromises()
    expect(api.rifiutaRichiestaPrezzo).toHaveBeenCalledWith(1, 'Fuori produzione')
    expect(motivo.props('visible')).toBe(false)
    azioneDi(2, 'riparti').command()
    await flushPromises()
    expect(api.ripartiAvvisoPrezzo).toHaveBeenCalledWith(2)
  })
})
