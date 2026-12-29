// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la tendina del tipo di listino coi tipi ammessi configurabili dalle
//        Matrici: la frase quando non ce n'e', la voce che il listino ha gia',
//        la rilettura quando la matrice cambia.
// Indice test:
//   1) nessun tipo ammesso → la frase; con un errore di lettura no
//   2) il tipo spento che il listino ha gia' resta, marcato; ammesso, senza doppioni
//   3) la matrice cambia in un'altra scheda → rilegge
//   4) cambio utility: la risposta vecchia, arrivata dopo, si scarta
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'

const chiamate = []
vi.mock('../api/listini', () => ({
  listTipologiePerUtility: (utilityId) => new Promise((rispondi, rifiuta) => {
    chiamate.push({ utilityId, rispondi, rifiuta })
  }),
}))

import TipologiaListinoSelect from './TipologiaListinoSelect.vue'
import { monta } from '../../../test/montaggio'
import { useTabEvents } from '../../core/composables/useTabEvents'
import { TAB_ENTITIES } from '../../core/constants'

const risposta = (...tipi) => ({ data: { data: { results: tipi } } })
const PRODOTTI = { id: 5, codice: 'PRODOTTI', descrizione: 'Prodotti' }
const SERVIZI = { id: 6, codice: 'SERVIZI', descrizione: 'Servizi' }
const opzioni = (w) => w.findComponent({ name: 'Select' }).props('options')
const FRASE = 'vendite.listini.tipologia_nessuna_ammessa'

describe('TipologiaListinoSelect', () => {
  beforeEach(() => { chiamate.length = 0 })

  it('dice perche\' e\' vuota, ma non su un errore di lettura', async () => {
    const w = monta(TipologiaListinoSelect, { utilityId: 9 })
    expect(w.text()).not.toContain(FRASE)
    chiamate[0].rispondi(risposta())
    await flushPromises()
    expect(w.text()).toContain(FRASE)

    await w.setProps({ utilityId: 10 })
    chiamate[1].rifiuta(new Error('rete'))
    await flushPromises()
    expect(w.text()).not.toContain(FRASE)
  })

  it('tiene il tipo spento che il listino ha gia\', senza doppioni se e\' ammesso', async () => {
    const w = monta(TipologiaListinoSelect, { utilityId: 5, modelValue: 6, voceCorrente: SERVIZI })
    chiamate[0].rispondi(risposta(PRODOTTI))
    await flushPromises()
    expect(opzioni(w).map((o) => o.descrizione)).toEqual([
      'Prodotti', 'Servizi — common.lookup_voce_non_attiva',
    ])
    await w.setProps({ voceCorrente: PRODOTTI })
    expect(opzioni(w)).toEqual([PRODOTTI])
  })

  it('rilegge quando la matrice cambia altrove', async () => {
    const w = monta(TipologiaListinoSelect, { utilityId: 5 })
    chiamate[0].rispondi(risposta())
    await flushPromises()
    useTabEvents().emitDataChanged(TAB_ENTITIES.UTILITIES_TIPI_LISTINO, 1)
    chiamate[1].rispondi(risposta(PRODOTTI))
    await flushPromises()
    expect(opzioni(w)).toEqual([PRODOTTI])
  })

  it('scarta la risposta di un\'utility che non e\' piu\' quella scelta', async () => {
    const w = monta(TipologiaListinoSelect, { utilityId: 1 })
    await w.setProps({ utilityId: 5 })
    chiamate[1].rispondi(risposta(PRODOTTI))
    await flushPromises()
    chiamate[0].rispondi(risposta(SERVIZI))
    await flushPromises()
    expect(opzioni(w)).toEqual([PRODOTTI])
  })
})
