// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il contratto di `VenditeNoteDrawer` da quando si monta DIRETTAMENTE
//        dai documenti (2026-10-31, regola del 2: ritirati i sei wrapper di
//        dominio). Quello che i wrapper dicevano ora sta qui: titolo, campi
//        della label riga, emittente, e il totale di `saved` per i badge.
//
// ⚠️ Si finge il solo `NoteDrawer` (il vero chiede la lista al catalogo):
//    qui si guarda cosa gli arriva.
//
// Indice test:
//   1) ⭐ ogni dominio ha il suo titolo, nelle DUE lingue
//   2) il basePath, l'emittente e il titolo arrivano al BB
//   3) le opzioni RIGA coi campi del dominio; le righe senza id restano fuori
//   4) `saved` riporta il totale (badge del padre)
//   5) senza id il drawer non si monta
//   6) ⭐ aperto senza emittente: in DEV lo dice in console; con l'emittente no
//   7) «Note della riga» (§7 riga 3): la riga arriva al BB, il titolo la
//      nomina; la posizione si sceglie sempre; il reso ha il suo percorso
//   8) la fattura non offre la riga (D-RD-19), ma ne tiene l'etichetta
//   9) sulla fattura le note di riga e di kit si leggono soltanto, col motivo
// ------------------------------------------------------------

import { describe, it, expect, vi, afterEach } from 'vitest'
import { defineComponent, h } from 'vue'
import { monta } from '../../../../test/montaggio'
import it_ from '../../../locales/it.json'
import en from '../../../locales/en.json'
import { DOMINI_NOTE_VENDITE } from './dominiNote'
import VenditeNoteDrawer from './VenditeNoteDrawer.vue'

const NoteDrawerFinto = defineComponent({
  name: 'NoteDrawer',
  props: {
    visible: Boolean, apiClient: Object, codice: String, emittenteFiscaleId: Number, title: String,
    supportsRiga: Boolean, righeOptions: Array, scegliePosizione: Boolean, rigaId: Number,
    motivoSolaLettura: Function,
  },
  emits: ['update:visible', 'saved'],
  setup: () => () => h('div', { class: 'note-drawer-finto' }),
})

const MESSAGGI = {
  vendite: { offerte: { note_titolo: 'Note offerta' }, resi: { note_titolo: 'Note reso' } },
  note: { della_riga_titolo: '{titolo} — riga {riga}', sola_lettura_generazione: 'La scrive la generazione' },
}

function montaDrawer(props) {
  return monta(VenditeNoteDrawer, props, {
    messages: MESSAGGI,
    global: { stubs: { NoteDrawer: NoteDrawerFinto } },
  })
}

const leggi = (json, chiave) => chiave.split('.').reduce((o, k) => o?.[k], json)

describe('VenditeNoteDrawer', () => {
  afterEach(() => { vi.restoreAllMocks() })

  it('1) ogni dominio ha il suo titolo, nelle DUE lingue', () => {
    for (const [dominio, { titolo }] of Object.entries(DOMINI_NOTE_VENDITE)) {
      expect(typeof leggi(it_, titolo), `${dominio} it`).toBe('string')
      expect(typeof leggi(en, titolo), `${dominio} en`).toBe('string')
    }
  })

  it('2) il basePath, l\'emittente e il titolo arrivano al BB', () => {
    const w = montaDrawer({ dominio: 'offerte', id: 12, emittenteFiscaleId: 3, visible: true })
    const nd = w.findComponent(NoteDrawerFinto)
    expect(nd.props('apiClient').basePath).toBe('/vendite/offerte/12')
    expect(nd.props('codice')).toBe('vendite.note')
    expect(nd.props('emittenteFiscaleId')).toBe(3)
    expect(nd.props('title')).toBe('Note offerta')
  })

  it('3) le opzioni RIGA coi campi del dominio; le righe senza id restano fuori', () => {
    const w = montaDrawer({
      dominio: 'offerte',
      id: 12,
      emittenteFiscaleId: 3,
      righe: [
        { id: 1, articolo_codice: 'A1', articolo_descrizione: 'Primo' },
        { id: null, articolo_codice: 'KIT' },
        { id: 2 },
      ],
    })
    expect(w.findComponent(NoteDrawerFinto).props('righeOptions')).toEqual([
      { value: 1, label: 'A1 — Primo' },
      { value: 2, label: '#2' },
    ])
  })

  it('4) `saved` riporta il totale (badge del padre)', async () => {
    const w = montaDrawer({ dominio: 'ddt', id: 5, emittenteFiscaleId: 3 })
    await w.findComponent(NoteDrawerFinto).vm.$emit('saved', 7)
    expect(w.emitted('saved')).toEqual([[7]])
  })

  it('5) senza id il drawer non si monta', () => {
    const w = montaDrawer({ dominio: 'ddt', id: null, emittenteFiscaleId: 3 })
    expect(w.findComponent(NoteDrawerFinto).exists()).toBe(false)
  })

  it('6) aperto senza emittente: in DEV lo dice in console; con l\'emittente no', async () => {
    const warn = vi.spyOn(console, 'warn').mockImplementation(() => {})
    const w = montaDrawer({ dominio: 'fatture', id: 9, emittenteFiscaleId: 4, visible: true })
    expect(warn).not.toHaveBeenCalled()
    await w.setProps({ emittenteFiscaleId: null })
    expect(warn).toHaveBeenCalledTimes(1)
    expect(warn.mock.calls[0][0]).toContain('emittenteFiscaleId')
  })

  it('7) «Note della riga»: riga al BB, titolo che la nomina; il reso ha il suo percorso', async () => {
    const w = montaDrawer({
      dominio: 'resi', id: 4, emittenteFiscaleId: 3,
      riga: { id: 21, articolo_codice: 'A1', descrizione: 'Primo' },
    })
    const nd = w.findComponent(NoteDrawerFinto)
    expect(nd.props('apiClient').basePath).toBe('/vendite/resi/4')
    expect(nd.props('rigaId')).toBe(21)
    expect(nd.props('title')).toBe('Note reso — riga A1 — Primo')
    expect(nd.props('scegliePosizione')).toBe(true)
    await w.setProps({ riga: null })
    expect(nd.props('rigaId')).toBe(null)
    expect(nd.props('title')).toBe('Note reso')
  })

  it('8) la fattura non offre la riga (D-RD-19), ma ne tiene l\'etichetta', () => {
    const righe = [{ id: 1, articolo_codice: 'A1', descrizione: 'Primo' }]
    const bb = (dominio) => montaDrawer({ dominio, id: 5, emittenteFiscaleId: 3, righe }).findComponent(NoteDrawerFinto)
    expect(bb('ordini').props('supportsRiga')).toBe(true)
    expect(bb('fatture').props('supportsRiga')).toBe(false)
    expect(bb('fatture').props('righeOptions')).toEqual([{ value: 1, label: 'A1 — Primo' }])
  })

  it('9) sulla fattura le note di riga e di kit si leggono soltanto, col motivo', () => {
    const motivi = (dominio) => {
      const motivo = montaDrawer({ dominio, id: 5, emittenteFiscaleId: 3 })
        .findComponent(NoteDrawerFinto).props('motivoSolaLettura')
      return ['DOCUMENTO', 'RIGA', 'KIT'].map((anchor_tipo) => motivo({ anchor_tipo }))
    }
    expect(motivi('fatture')).toEqual([null, 'La scrive la generazione', 'La scrive la generazione'])
    expect(motivi('ordini')).toEqual([null, null, null])
  })
})
