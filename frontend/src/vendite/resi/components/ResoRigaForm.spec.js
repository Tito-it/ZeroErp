// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la DESCRIZIONE della riga di reso (§7 riga 4 di brief-db-righe-
//        documento-posizione-descrizione-note): in creazione la prende dalla
//        riga di bolla e il form non la chiede; in modifica si cambia, e
//        viaggia nel payload. L'articolo resta fermo, col suo nome.
// Note: si monta il form vero; sono finti lo store, la lettura delle righe di
//       bolla e la tendina del tipo di reso.
//
// Indice test:
//   1) in modifica la descrizione cambiata arriva nel payload; l'articolo
//      mostra il suo nome, non la descrizione della riga
//   2) in modifica una descrizione vuota spegne Salva
//   3) in creazione il campo non c'e'
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'

const aggiornaRiga = vi.fn()
vi.mock('../stores/resi', () => ({ useResiStore: () => ({ aggiornaRiga, addRiga: vi.fn() }) }))
vi.mock('../api/resiApi', () => ({
  getRigheDdtPerReso: () => Promise.resolve({ data: { data: [] } }),
}))

const { monta } = await import('../../../../test/montaggio')
const { default: ResoRigaForm } = await import('./ResoRigaForm.vue')

const RIGA = {
  id: 7, ddt_riga_id: 70, articolo_codice: 'CALD', articolo_descrizione: 'Caldaia',
  descrizione: 'Caldaia del piano terra', tipo_reso_id: 1, qta_operativa: '2', motivo: null,
}

async function apri(riga) {
  const w = monta(ResoRigaForm, { resoId: 9, ddtOrigineId: 30, riga }, { global: { stubs: { LookupSelect: true } } })
  await flushPromises()
  return w
}
const testi = (w) => w.findAllComponents({ name: 'InputText' })
const salva = (w) => w.findComponent({ name: 'FormFooter' })

describe('ResoRigaForm — la descrizione della riga', () => {
  beforeEach(() => { aggiornaRiga.mockReset().mockResolvedValue({ data: { data: { updated: true } } }) })

  it('in modifica la descrizione cambiata arriva nel payload', async () => {
    const w = await apri(RIGA)
    expect(testi(w)[0].props('modelValue')).toBe('CALD — Caldaia')
    await testi(w)[1].setValue('Caldaia resa dal cantiere')
    salva(w).vm.$emit('save')
    await flushPromises()
    const [resoId, rigaId, payload] = aggiornaRiga.mock.calls[0]
    expect([resoId, rigaId]).toEqual([9, 7])
    expect(payload.descrizione).toBe('Caldaia resa dal cantiere')
  })

  it('in modifica una descrizione vuota spegne Salva', async () => {
    const w = await apri(RIGA)
    expect(salva(w).props('disabled')).toBe(false)
    await testi(w)[1].setValue('  ')
    expect(salva(w).props('disabled')).toBe(true)
  })

  it('in creazione il campo non c\'e\'', async () => {
    expect((await apri(RIGA)).text()).toContain('vendite.resi.riga_descrizione')
    expect((await apri(null)).text()).not.toContain('vendite.resi.riga_descrizione')
  })
})
