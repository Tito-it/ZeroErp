// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la voce che il documento HA GIA' nella tendina del magazzino
//        (`MagazzinoDocumentoSelect`): composta dal dettaglio col prefisso del
//        campo, col BB `voceDalDettaglio` (2026-12-01).
// Note: si monta il componente vero; `LookupSelect` e' il contorno, finto, e
//       il test legge le prop che riceve.
//
// Indice test:
//  1. partenza (`magazzino`): id, codice e descrizione dal dettaglio
//  2. arrivo (`magazzino_arrivo`): le chiavi col suo prefisso, non quelle della partenza
//  3. documento senza magazzino o senza dettaglio (creazione): nessuna voce
//  4. i magazzini ritirati non si propongono (`includiObsoleti` falso)
// ------------------------------------------------------------

import { describe, expect, it } from 'vitest'
import { defineComponent } from 'vue'

const { monta } = await import('../../../test/montaggio')
const { default: MagazzinoDocumentoSelect } = await import('./MagazzinoDocumentoSelect.vue')

const LookupSelectFinta = defineComponent({
  name: 'LookupSelectFinta',
  props: {
    modelValue: { type: null, default: null },
    voceCorrente: { type: Object, default: null },
    includiObsoleti: { type: Boolean, default: true },
  },
  render: () => null,
})

function tendina(props) {
  const w = monta(MagazzinoDocumentoSelect, props, {
    global: { stubs: { LookupSelect: LookupSelectFinta } },
  })
  return w.findComponent(LookupSelectFinta)
}
const voce = (props) => tendina(props).props('voceCorrente')

const BOLLA = {
  magazzino_id: 3, magazzino_codice: 'MAG-P', magazzino_descrizione: 'Partenza',
  magazzino_arrivo_id: 8, magazzino_arrivo_codice: 'MAG-A', magazzino_arrivo_descrizione: 'Arrivo',
}

describe('MagazzinoDocumentoSelect — la voce del documento', () => {
  it('1. partenza: id, codice e descrizione dal dettaglio', () => {
    expect(voce({ modelValue: 3, record: BOLLA }))
      .toEqual({ id: 3, codice: 'MAG-P', descrizione: 'Partenza' })
  })

  it('2. arrivo: le chiavi col suo prefisso', () => {
    expect(voce({ modelValue: 8, record: BOLLA, campo: 'magazzino_arrivo' }))
      .toEqual({ id: 8, codice: 'MAG-A', descrizione: 'Arrivo' })
  })

  it('3. senza magazzino o senza dettaglio: nessuna voce', () => {
    expect(voce({ record: { ...BOLLA, magazzino_id: null } })).toBeNull()
    expect(voce({ record: null })).toBeNull()
  })

  it('4. i ritirati non si propongono', () => {
    expect(tendina({ record: BOLLA }).props('includiObsoleti')).toBe(false)
  })
})
