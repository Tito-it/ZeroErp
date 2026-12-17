// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il campo «Prezzi bloccati» della testata di contratto e offerta.
//
// Indice test:
//   1) si sceglie solo con un listino, e mai a campo bloccato
//   2) tolto il listino la scelta si spegne; cambiato, resta
//   3) l'errore del backend sul campo lo segna
// ------------------------------------------------------------
import { describe, it, expect } from 'vitest'
import { monta } from '../../../../test/montaggio'
import PrezziBloccatiCampo from './PrezziBloccatiCampo.vue'

const interruttore = (w) => w.findComponent({ name: 'ToggleSwitch' })

describe('PrezziBloccatiCampo', () => {
  it('1) solo con un listino, e mai a campo bloccato', async () => {
    const w = monta(PrezziBloccatiCampo, { modelValue: false, listinoId: null })
    expect(interruttore(w).props('disabled')).toBe(true)
    await w.setProps({ listinoId: 5 })
    expect(interruttore(w).props('disabled')).toBe(false)
    await w.setProps({ bloccato: true })
    expect(interruttore(w).props('disabled')).toBe(true)
  })

  it('2) tolto il listino si spegne, cambiato resta', async () => {
    const w = monta(PrezziBloccatiCampo, { modelValue: true, listinoId: 5 })
    await w.setProps({ listinoId: 6 })
    expect(w.emitted('update:modelValue')).toBeUndefined()
    await w.setProps({ listinoId: null })
    expect(w.emitted('update:modelValue')).toEqual([[false]])
  })

  it('3) l\'errore sul campo lo segna', () => {
    const w = monta(PrezziBloccatiCampo, {
      modelValue: true, listinoId: 5, campiErrati: ['listino_versione_bloccata'],
    })
    expect(interruttore(w).props('invalid')).toBe(true)
  })
})
