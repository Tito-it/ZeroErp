// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la DESCRIZIONE della riga di DDT in modifica (§7 riga 4 di brief-db-
//        righe-documento-posizione-descrizione-note): si cambia, viaggia nel
//        payload, e vuota spegne Salva. Vale anche sulla riga EVASA, dove
//        articolo, UoM e quantita' sono fermi ma la descrizione no.
// Note: si monta il form vero; sono finti lo store, l'anteprima dei componenti,
//       la risoluzione IVA, le UoM e i sotto-componenti.
//
// Indice test:
//   1) cambiata arriva nel payload, vuota spegne Salva
//   2) sulla riga evasa la descrizione viaggia, la quantita' no
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { ref } from 'vue'
import { flushPromises } from '@vue/test-utils'

const aggiornaRiga = vi.fn()

vi.mock('../stores/ddt', () => ({ useDdtStore: () => ({ aggiornaRiga, addRiga: vi.fn() }) }))
vi.mock('../api/ddtApi', () => ({
  previewRigaComponenti: vi.fn().mockResolvedValue({ data: { data: {} } }),
}))
vi.mock('../../_shared/righe/useIvaRisolta', () => ({
  useIvaRisolta: () => ({
    ivaOrigine: ref(null), origineLabel: ref(''), risolviPer: async () => {}, reset: () => {},
  }),
}))
vi.mock('../../../catalogo/composables/useArticoloUomOptions', () => ({
  useArticoloUomOptions: () => ({
    uomOptions: ref([]), uomLoading: ref(false),
    loadUomPerArticolo: async () => [], pickBaseUomId: () => null, resetUomOptions: () => {},
  }),
}))

const { monta } = await import('../../../../test/montaggio')
const { default: DdtRigaForm } = await import('./DdtRigaForm.vue')

const RIGA = {
  id: 7, articolo_id: 'a1b2c3', articolo_codice: 'CALD', articolo_descrizione: 'Caldaia',
  descrizione: 'Caldaia', qta_operativa: '1', prezzo_unitario: '100',
  sconto_percentuale: '0', uom_operativa_id: 2, evasa: false,
}
const STUBS = {
  ArticoloLookup: true,
  IvaSelect: true,
  DdtRigaComponentiPanel: true,
  ComponentiCreateActionsPanel: true,
  ComponentiDialog: true,
  DdtCorreggiQtaEvasaDialog: true,
}

async function apri(riga) {
  const w = monta(DdtRigaForm, { ddtId: 3, riga }, { global: { stubs: STUBS } })
  await flushPromises()
  return w
}
const descrizione = (w) => w.findAllComponents({ name: 'InputText' })[0]
const salva = (w) => w.findAllComponents({ name: 'Button' }).find((b) => b.props('label') === 'common.save')

describe('DdtRigaForm — la descrizione in modifica', () => {
  beforeEach(() => { aggiornaRiga.mockReset().mockResolvedValue({ updated: true }) })

  it('1) cambiata arriva nel payload, vuota spegne Salva', async () => {
    const w = await apri(RIGA)
    await descrizione(w).setValue('  ')
    expect(salva(w).element.disabled).toBe(true)
    await descrizione(w).setValue('Caldaia a condensazione')
    expect(salva(w).element.disabled).toBe(false)
    await salva(w).trigger('click')
    await flushPromises()
    expect(aggiornaRiga.mock.calls[0][2].descrizione).toBe('Caldaia a condensazione')
  })

  it('2) sulla riga evasa la descrizione viaggia, la quantita\' no', async () => {
    const w = await apri({ ...RIGA, evasa: true })
    await descrizione(w).setValue('Caldaia del cantiere')
    await salva(w).trigger('click')
    await flushPromises()
    const payload = aggiornaRiga.mock.calls[0][2]
    expect(payload.descrizione).toBe('Caldaia del cantiere')
    expect(payload).not.toHaveProperty('qta_operativa')
  })
})
