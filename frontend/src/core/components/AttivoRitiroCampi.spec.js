// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: i campi «Attivo» e «Ritirato dal» (`AttivoRitiroCampi.vue`).
//
// Indice test:
//  1. i due valori tornano al drawer
//  2. `nonFuturo` ferma il calendario a oggi; senza, nessun limite
//  3. il tag «Ritirato» lo accende `ritirato`, non la data
//  4. `conRitiro: false`: il solo interruttore
//  5. i campi rifiutati si accendono ognuno per se'; `disabled` li spegne tutti e due
// ------------------------------------------------------------
import { describe, expect, it } from 'vitest'
import DatePicker from 'primevue/datepicker'
import Tag from 'primevue/tag'
import ToggleSwitch from 'primevue/toggleswitch'

import { monta } from '../../../test/montaggio'
import { oggiAziendale, toDateString } from '../utils/date'
import AttivoRitiroCampi from './AttivoRitiroCampi.vue'

const montaCampi = (props = {}) => monta(AttivoRitiroCampi, {
  attivo: true, obsoletoDal: null,
  etichettaAttivo: 'Attivo', etichettaRitiro: 'Ritirato dal', etichettaRitirato: 'Ritirato',
  ...props,
})

describe('AttivoRitiroCampi', () => {
  it('1. i due valori tornano al drawer', () => {
    const w = montaCampi()
    const data = new Date(2026, 11, 1)
    w.findComponent(ToggleSwitch).vm.$emit('update:modelValue', false)
    w.findComponent(DatePicker).vm.$emit('update:modelValue', data)
    expect(w.emitted('update:attivo')).toEqual([[false]])
    expect(w.emitted('update:obsoletoDal')).toEqual([[data]])
  })

  it('2. `nonFuturo` ferma il calendario a oggi; senza, nessun limite', () => {
    const massima = (props) => montaCampi(props).findComponent(DatePicker).props('maxDate')
    expect(toDateString(massima({ nonFuturo: true }))).toBe(toDateString(oggiAziendale()))
    expect(massima() ?? null).toBeNull()
  })

  it('3. il tag lo accende `ritirato`, non la data', () => {
    expect(montaCampi({ obsoletoDal: new Date(2026, 11, 1) }).findComponent(Tag).exists()).toBe(false)
    expect(montaCampi({ ritirato: true }).findComponent(Tag).props('value')).toBe('Ritirato')
  })

  it('4. `conRitiro: false`: il solo interruttore', () => {
    const w = montaCampi({ conRitiro: false })
    expect(w.findComponent(ToggleSwitch).exists()).toBe(true)
    expect(w.findComponent(DatePicker).exists()).toBe(false)
  })

  it('5. campi rifiutati ognuno per se\'; `disabled` li spegne tutti e due', () => {
    const w = montaCampi({ campiErrati: ['obsoleto_dal'], disabled: true })
    expect(w.findComponent(DatePicker).props('invalid')).toBe(true)
    expect(w.findComponent(ToggleSwitch).props('invalid')).toBe(false)
    expect(w.findComponent(DatePicker).props('disabled')).toBe(true)
    expect(w.findComponent(ToggleSwitch).props('disabled')).toBe(true)
  })
})
