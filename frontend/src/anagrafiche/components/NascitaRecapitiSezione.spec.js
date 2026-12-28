// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: le prop che `NascitaRecapitiSezione` passa al form degli indirizzi:
//        quelle del collegamento (`collegaIndirizzoSoggettoForm`), che nella
//        nascita (`useNascitaRuolo`) e' un `computed`.
// ⛔ Fino al 2026-12-01 il template faceva `v-bind="props.nascita.legameIndirizzo"`:
//    un ref dentro un oggetto passato come prop non si spacchetta, e il form
//    riceveva le chiavi del ref (`value`, `dep`…) invece delle sue. Senza
//    `tipiStato` la sezione indirizzi spariva, e il Salva di cliente, fornitore
//    e specializzazione tornava `E_INDIRIZZO_OBBLIGATORIO_MANCANTE` su un
//    indirizzo che l'operatore non poteva scrivere. Gli spec dei drawer
//    fingevano il collegamento o la sezione, e non lo vedevano.
// Note: si monta la sezione vera; finti i due form figli, di cui si leggono
//       le prop.
//
// Indice test:
//  1. il form degli indirizzi riceve i tipi e il form del collegamento
//  2. il collegamento cambia (la matrice arriva dopo): il form lo segue
//  3. il ruolo c'e' gia' (un'altra azienda): il motivo al posto del form degli
//     indirizzi, il contatto resta
//  4. lo slot `prima-indirizzo` sta sopra il form degli indirizzi, che resta
// ------------------------------------------------------------

import { describe, expect, it } from 'vitest'
import { computed, defineComponent, nextTick, reactive, ref } from 'vue'

const { monta } = await import('../../../test/montaggio')
const { default: NascitaRecapitiSezione } = await import('./NascitaRecapitiSezione.vue')

const IndirizzoFinto = defineComponent({
  name: 'IndirizzoFinto',
  props: {
    form: { type: Object, default: null },
    tipiStato: { type: Array, default: () => [] },
    isLibera: { type: Boolean, default: false },
  },
  render: () => null,
})
const ContattoFinto = defineComponent({ name: 'ContattoFinto', props: ['form', 'tipiContatto', 'errors'], render: () => null })

function nascitaCon(tipi) {
  const form = reactive({ via: '' })
  return {
    tipi,
    form,
    nascita: {
      contatto: { form: {}, tipiContatto: {}, unitaOrganizzative: null },
      contattoErrors: ref([]),
      ruoloGiaPresente: ref(false),
      legameIndirizzo: computed(() => ({ form, isLibera: false, tipiStato: tipi.value })),
    },
  }
}

function monte(nascita) {
  return monta(NascitaRecapitiSezione, { nascita }, {
    global: { stubs: { IndirizzoSoggettoForm: IndirizzoFinto, ContattoForm: ContattoFinto } },
  })
}

describe('NascitaRecapitiSezione — il form degli indirizzi', () => {
  it('1. riceve i tipi e il form del collegamento', () => {
    const n = nascitaCon(ref([{ codice_interno: 'FATT', obbligatorio: true }]))
    const form = monte(n.nascita).findComponent(IndirizzoFinto)
    expect(form.props('tipiStato')).toEqual([{ codice_interno: 'FATT', obbligatorio: true }])
    expect(form.props('form')).toBe(n.form)
  })

  it('2. la matrice arriva dopo: il form la segue', async () => {
    const n = nascitaCon(ref([]))
    const w = monte(n.nascita)
    n.tipi.value = [{ codice_interno: 'FATT', obbligatorio: true }]
    await nextTick()
    expect(w.findComponent(IndirizzoFinto).props('tipiStato')).toHaveLength(1)
  })

  it('4. lo slot prima dell\'indirizzo', () => {
    const n = nascitaCon(ref([{ codice_interno: 'FATT', obbligatorio: true }]))
    const w = monta(NascitaRecapitiSezione, { nascita: n.nascita }, {
      slots: { 'prima-indirizzo': '<p>domanda</p>' },
      global: { stubs: { IndirizzoSoggettoForm: IndirizzoFinto, ContattoForm: ContattoFinto } },
    })
    expect(w.text()).toContain('domanda')
    expect(w.findComponent(IndirizzoFinto).exists()).toBe(true)
  })

  it('3. il ruolo c\'e\' gia\': il motivo al posto degli indirizzi, il contatto resta', async () => {
    const n = nascitaCon(ref([{ codice_interno: 'FATT', obbligatorio: true }]))
    const w = monte(n.nascita)
    expect(w.text()).not.toContain('anagrafiche.nascita.recapiti_comuni')
    n.nascita.ruoloGiaPresente.value = true
    await nextTick()
    expect(w.findComponent(IndirizzoFinto).exists()).toBe(false)
    expect(w.text()).toContain('anagrafiche.nascita.recapiti_comuni')
    expect(w.findComponent(ContattoFinto).exists()).toBe(true)
  })
})
