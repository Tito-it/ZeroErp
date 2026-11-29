// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: `ContoBancarioForm` — quale input accende un campo errato.
//
// ⚠️ Il client API e' finto (le due lookup): si prova il form, non il backend.
//
// Indice test:
//   1) il rifiuto sul conto (`conto_bancario_id`, il conto ritirato di
//      brief-db-ritiro-conto-bancario) accende l'IBAN, che nel form e' il conto
//   2) il rifiuto sull'IBAN lo accende ancora, e un campo d'altri no
// ------------------------------------------------------------

import { describe, it, expect, vi } from 'vitest'
import AutoComplete from 'primevue/autocomplete'

vi.mock('../api/anagrafiche', () => ({
  lookupContiBancari: vi.fn(), lookupBankBranches: vi.fn(),
}))

import ContoBancarioForm from './ContoBancarioForm.vue'
import { monta } from '../../../test/montaggio'

function form() {
  return {
    iban: '', iban_obj: null, bic_swift: '', bank_branch_id: null, bank_branch_obj: null,
    intestatario_predefinito: '', uso: 'GENERICO', predefinito: false,
    valido_dal: null, valido_al: null, intestazione_dichiarata: '',
    verificato: false, bloccato: false,
  }
}

// L'AutoComplete dell'IBAN: l'unico con `min-length` 4 (la filiale ne ha 2).
function ibanInvalid(errors) {
  const w = monta(ContoBancarioForm, {
    form: form(), usiDisponibili: ['GENERICO'], errors,
  })
  const ac = w.findAllComponents(AutoComplete).find((c) => c.props('minLength') === 4)
  return ac.props('invalid')
}

describe('ContoBancarioForm', () => {
  it('1) il rifiuto sul conto accende l\'IBAN', () => {
    expect(ibanInvalid(['conto_bancario_id'])).toBe(true)
  })

  it('2) l\'IBAN si accende sul suo campo, non su quello d\'altri', () => {
    expect(ibanInvalid(['iban'])).toBe(true)
    expect(ibanInvalid(['uso'])).toBe(false)
  })
})
