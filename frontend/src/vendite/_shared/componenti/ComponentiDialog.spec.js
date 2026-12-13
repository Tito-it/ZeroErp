// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la SOLA LETTURA del dialog dei prezzi dei componenti (2026-12-13):
//        i prezzi si vedono e non si scrivono. Nasce per il listino fuori
//        dalla bozza (`VersioneDrawer`), dove prima il dialog non si apriva.
//
// ⚠️ Si fingono i CONTORNI: l'anteprima (`apiPreview`, una funzione del
//    chiamante), le etichette dell'esposizione in fattura (lookup del DB) e il
//    guscio `AppDialog` (rende lo slot e tiene le sue props, il footer e' suo).
//    Il dialog e la tabella dei componenti sono quelli veri.
//
// Indice test:
//   1) scrivibile (il default): campi accesi, footer con la conferma, il suggerimento d'uso
//   2) sola lettura: campi spenti, footer «Chiudi», il motivo al posto del suggerimento, nessun rosso
//   3) sola lettura senza motivo: la frase generica
//   4) sola lettura: anche un «save» arrivato al dialog non conferma niente
//   5) ⭐ chiave per LEGAME: lo stesso componente su due righe, due prezzi distinti
//   6) senza UdM ne' quantita' (`richiedeUomQuantita=false`) l'anteprima si legge lo stesso
//   7) ⭐ la distinta cambia nel periodo con componenti DIVERSI (A chiude, B comincia): niente totale;
//      se ogni legame copre il periodo, il totale c'e'
// ------------------------------------------------------------

import { describe, it, expect, vi } from 'vitest'
import { defineComponent, h, nextTick } from 'vue'
import { flushPromises } from '@vue/test-utils'

vi.mock('../../../catalogo/composables/useEsposizioniComponente', () => ({
  useEsposizioniComponente: () => ({ etichetta: (c) => c }),
  severitaEsposizione: () => 'secondary',
}))

const { monta } = await import('../../../../test/montaggio')
const { default: ComponentiDialog } = await import('./ComponentiDialog.vue')

const AppDialogFinto = defineComponent({
  name: 'AppDialog',
  props: { closeOnly: { type: Boolean, default: false }, saveDisabled: Boolean },
  emits: ['save', 'cancel', 'update:visible'],
  setup(_p, { slots }) { return () => h('div', { class: 'dialog' }, slots.default?.()) },
})

const COMPONENTI = [
  { componente_id: 'c1', componente_codice: 'C1', componente_descrizione: 'Uno', quantita_componente: 1,
    obbligatorio: true, esposizione_in_fattura: 'NASCOSTO', prezzo_suggerito: '4' },
  // Senza prezzo: in scrittura e' un campo da compilare (rosso), in lettura no.
  { componente_id: 'c2', componente_codice: 'C2', componente_descrizione: 'Due', quantita_componente: 2,
    obbligatorio: true, esposizione_in_fattura: 'NASCOSTO', prezzo_suggerito: null },
]

function apri(props = {}) {
  return monta(ComponentiDialog, {
    visible: true,
    articolo: { id: 'k-1', codice: 'KIT1', descrizione: 'Kit' },
    documentoId: 101,
    uomOperativaId: 1,
    quantita: 1,
    showPrezzoSuggerito: false,
    emitAllPrices: true,
    i18nPrefix: 'vendite.componenti.bundle',
    apiPreview: vi.fn(async () => ({ data: { data: COMPONENTI } })),
    ...props,
  }, { global: { stubs: { AppDialog: AppDialogFinto } } })
}

const inputs = (w) => w.findAll('input')

describe('ComponentiDialog — sola lettura', () => {
  it('1) scrivibile (il default): campi accesi, footer con la conferma, il suggerimento d\'uso', async () => {
    const w = apri()
    await flushPromises()
    expect(w.findComponent({ name: 'AppDialog' }).props('closeOnly')).toBe(false)
    expect(inputs(w).length).toBe(2)
    // Il componente senza prezzo si scrive sempre; quello col suggerito chiede
    // il permesso di override (`PRICING_ACTIONS.OVERRIDE`), che qui non c'e'.
    expect(inputs(w)[1].attributes('disabled')).toBeUndefined()
    expect(w.find('[data-test="sola-lettura"]').exists()).toBe(false)
    expect(w.text()).toContain('dialog_hint')
    expect(w.findAll('.p-invalid').length).toBeGreaterThan(0)
  })

  it('2) sola lettura: campi spenti, footer «Chiudi», il motivo al posto del suggerimento, nessun rosso', async () => {
    const w = apri({ readonly: true, motivoSolaLettura: 'versione attiva' })
    await flushPromises()
    expect(w.findComponent({ name: 'AppDialog' }).props('closeOnly')).toBe(true)
    expect(inputs(w).length).toBe(2)
    expect(inputs(w).every((i) => i.attributes('disabled') !== undefined)).toBe(true)
    expect(w.find('[data-test="sola-lettura"]').text()).toBe('versione attiva')
    expect(w.text()).not.toContain('dialog_hint')
    expect(w.findAll('.p-invalid').length).toBe(0)
    expect(w.text()).not.toContain('obbligatorio_mancante')
  })

  it('3) sola lettura senza motivo: la frase generica', async () => {
    const w = apri({ readonly: true })
    await flushPromises()
    expect(w.find('[data-test="sola-lettura"]').text()).toBe('vendite.componenti.sola_lettura')
  })

  it('4) sola lettura: anche un «save» arrivato al dialog non conferma niente', async () => {
    const w = apri({ readonly: true })
    await flushPromises()
    w.findComponent({ name: 'AppDialog' }).vm.$emit('save')
    await flushPromises()
    expect(w.emitted('confirm')).toBeUndefined()
  })

  it('5) ⭐ chiave per LEGAME: lo stesso componente su due righe, due prezzi distinti', async () => {
    const legami = [
      { ...COMPONENTI[0], articolo_componente_id: 'L-a', legame_valido_dal: '2026-01-01', legame_valido_al: '2026-06-30', legame_copre_periodo: false, prezzo_suggerito: '4' },
      { ...COMPONENTI[0], articolo_componente_id: 'L-b', legame_valido_dal: '2026-07-01', legame_valido_al: null, legame_copre_periodo: false, prezzo_suggerito: '6' },
    ]
    const w = apri({
      chiaveRiga: 'articolo_componente_id',
      mostraPeriodo: true,
      apiPreview: vi.fn(async () => ({ data: { data: legami } })),
    })
    await flushPromises()
    expect(inputs(w).length).toBe(2)
    // Il periodo di ogni legame, e la fine aperta detta a parole.
    expect(w.text()).toContain('vendite.componenti.periodo_senza_fine')
    // Il totale sommerebbe due periodi: il riepilogo lo dice e non lo da'.
    expect(w.text()).toContain('vendite.componenti.summary_piu_periodi')
    w.findComponent({ name: 'AppDialog' }).vm.$emit('save')
    await nextTick()
    expect(w.emitted('confirm')[0][0].overrides).toEqual({ 'L-a': '4', 'L-b': '6' })
  })

  it('6) senza UdM ne\' quantita\' (`richiedeUomQuantita=false`) l\'anteprima si legge lo stesso', async () => {
    const apiPreview = vi.fn(async () => ({ data: { data: COMPONENTI } }))
    const w = apri({ uomOperativaId: null, quantita: null, richiedeUomQuantita: false, apiPreview })
    await flushPromises()
    expect(apiPreview).toHaveBeenCalledTimes(1)
    expect(inputs(w).length).toBe(2)
    // Il default resta quello dei documenti: senza UdM non si legge niente.
    const doc = vi.fn(async () => ({ data: { data: COMPONENTI } }))
    apri({ uomOperativaId: null, apiPreview: doc })
    await flushPromises()
    expect(doc).not.toHaveBeenCalled()
  })

  it('7) ⭐ la distinta cambia nel periodo con componenti DIVERSI: niente totale; se tutti coprono, il totale c\'e\'', async () => {
    // A chiude a giugno, B comincia a luglio: nessun componente ripetuto, ma
    // A + B non e' il prezzo del kit in nessun giorno.
    const cambio = [
      { ...COMPONENTI[0], articolo_componente_id: 'L-a', componente_id: 'cA', legame_copre_periodo: false, prezzo_suggerito: '4' },
      { ...COMPONENTI[1], articolo_componente_id: 'L-b', componente_id: 'cB', legame_copre_periodo: false, prezzo_suggerito: '6' },
    ]
    let w = apri({ chiaveRiga: 'articolo_componente_id', apiPreview: vi.fn(async () => ({ data: { data: cambio } })) })
    await flushPromises()
    expect(w.text()).toContain('vendite.componenti.summary_piu_periodi')
    w.unmount()
    const stabile = cambio.map((c) => ({ ...c, legame_copre_periodo: true }))
    w = apri({ chiaveRiga: 'articolo_componente_id', apiPreview: vi.fn(async () => ({ data: { data: stabile } })) })
    await flushPromises()
    expect(w.text()).not.toContain('summary_piu_periodi')
    expect(w.text()).toContain('vendite.componenti.summary')
  })
})
