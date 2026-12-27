// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il dettaglio di un errore tecnico mostra SEMPRE i valori della frase,
//        e distingue «non registrati» (null) da «nessuno» (elenco vuoto).
// Note: l'i18n di prova rende la CHIAVE: si asserisce quella.
//
// Indice test:
//   1) coi valori: l'elenco a video, accanto alla frase
//   2) elenco vuoto e null: due diciture diverse
// ------------------------------------------------------------

import { describe, expect, it } from 'vitest'
import { defineComponent, h } from 'vue'
import { monta } from '../../../test/montaggio'
import ErrorLogDettaglioDrawer from './ErrorLogDettaglioDrawer.vue'

const Guscio = defineComponent({
  name: 'GuscioFinto',
  setup(_, { slots }) {
    return () => h('div', slots.default?.())
  },
})

const K = 'amministrazione.error_log.dettaglio_valori'

// Scopo: il testo del drawer aperto su una riga con questi valori.
function testo(valori) {
  const riga = {
    id: 1, occurred_at: '2026-12-27T10:00:00+01:00', area: 'vendite',
    function_name: 'fn_x', codice: 'E_X', classe: 'DATO_ERRATO',
    messaggio: 'la frase', causa: null, soluzione: null, valori,
    tx_id: 'tx', context: {},
  }
  return monta(ErrorLogDettaglioDrawer, { visible: true, riga }, {
    global: { stubs: { AppDrawer: Guscio } },
  }).text()
}

describe('ErrorLogDettaglioDrawer — i valori della frase', () => {
  it('1) coi valori: elenco a video', () => {
    const t = testo(['p_motivo', null])
    expect(t).toContain('la frase')
    expect(t).toContain('"p_motivo"')
    expect(t).toContain('null')
    expect(t).not.toContain(`${K}_`)
  })

  it('2) elenco vuoto e null non si confondono', () => {
    expect(testo([])).toContain(`${K}_nessuno`)
    expect(testo([])).not.toContain(`${K}_non_registrati`)
    expect(testo(null)).toContain(`${K}_non_registrati`)
    expect(testo(null)).not.toContain(`${K}_nessuno`)
  })
})
