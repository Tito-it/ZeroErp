// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il BB della voce che il record ha gia' (`voceDalDettaglio`).
//
// Indice test:
//   1. il valore sotto `valueField`, gli altri campi dalle chiavi indicate;
//      il codice a video e il codice interno restano distinti (la forma del
//      regime fiscale, `VOCE_REGIME_FISCALE`, ex BB `voceRegimeFiscale`)
//   2. `valueField` assente: la voce usa `id`
//   3. senza valore (null, undefined, '') o dettaglio assente: null
//   4. un valore 0 o false e' un valore, non un'assenza
// ------------------------------------------------------------

import { describe, it, expect } from 'vitest'
import { voceDalDettaglio, VOCE_REGIME_FISCALE as REGIME } from './voceDalDettaglio'

describe('voceDalDettaglio', () => {
  it('1. il valore sotto valueField e i campi dalle chiavi indicate', () => {
    // Costruito apposta con codice e codice interno diversi: nel seed coincidono.
    expect(voceDalDettaglio({
      regime_fiscale_rf: 'RF93',
      regime_fiscale_codice: 'E2E-RF93',
      regime_fiscale_descrizione: 'Regime di prova',
      altro: 'non entra',
    }, REGIME)).toEqual({
      codice_interno: 'RF93',
      codice: 'E2E-RF93',
      descrizione: 'Regime di prova',
    })
  })

  it('2. senza valueField la voce usa id', () => {
    expect(voceDalDettaglio(
      { causale_onere_id: 6, causale_onere_descrizione: 'Trasporto' },
      { valore: 'causale_onere_id', campi: { descrizione: 'causale_onere_descrizione' } },
    )).toEqual({ id: 6, descrizione: 'Trasporto' })
  })

  it('3. senza valore o senza dettaglio: null', () => {
    expect(voceDalDettaglio({ regime_fiscale_rf: null }, REGIME)).toBeNull()
    expect(voceDalDettaglio({ regime_fiscale_rf: '' }, REGIME)).toBeNull()
    expect(voceDalDettaglio({}, REGIME)).toBeNull()
    expect(voceDalDettaglio(null, REGIME)).toBeNull()
    expect(voceDalDettaglio(undefined, REGIME)).toBeNull()
  })

  it('4. 0 e false sono valori, non assenze', () => {
    expect(voceDalDettaglio({ x: 0 }, { valore: 'x' })).toEqual({ id: 0 })
    expect(voceDalDettaglio({ x: false }, { valore: 'x' })).toEqual({ id: false })
  })
})
