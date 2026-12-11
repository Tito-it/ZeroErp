// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il ritiro nel drawer dell'ubicazione (brief-db-revisione-magazzino
//        §15.6): la data nel DELTA del PATCH, `null` per rimettere in uso, e
//        il padre ritirato che resta leggibile nella tendina.
// Note: si monta il drawer vero; sono finti lo store, il guscio, la tendina e
//       il calendario (che il test muove col suo evento).
//
// Indice test:
//  1. data scelta: il PATCH porta la sola `obsoleto_dal`, come `YYYY-MM-DD`
//  2. data cancellata: `obsoleto_dal: null`
//  3. data non toccata: nessun PATCH
//  4. il padre del dettaglio viaggia come voce corrente; senza padre, nessuna
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'

const fetchDetail = vi.fn()
const update = vi.fn()
vi.mock('../stores/ubicazioni', () => ({
  useUbicazioniStore: () => ({ fetchDetail, update, create: vi.fn() }),
}))

const { monta } = await import('../../../test/montaggio')
const { default: UbicazioneDrawer } = await import('./UbicazioneDrawer.vue')

const AppDrawerFinto = defineComponent({
  name: 'AppDrawerFinto',
  emits: ['save'],
  setup: (_, { slots }) => () => h('div', [slots.default?.()]),
})
const LookupSelectFinta = defineComponent({
  name: 'LookupSelectFinta',
  props: { labelField: { type: String, default: '' }, voceCorrente: { type: Object, default: null } },
  render: () => null,
})
const DatePickerFinto = defineComponent({
  name: 'DatePickerFinto',
  props: { modelValue: { type: null, default: null } },
  emits: ['update:modelValue'],
  render: () => null,
})

async function apri(dettaglio = {}) {
  fetchDetail.mockResolvedValue({ id: 9, codice: 'A-01', tipo_id: 2, parent_id: null, attivo: true, ...dettaglio })
  const w = monta(UbicazioneDrawer, { visible: false, magazzinoId: 3, ubicazioneId: 9 }, {
    global: { stubs: { AppDrawer: AppDrawerFinto, LookupSelect: LookupSelectFinta, DatePicker: DatePickerFinto } },
  })
  await w.setProps({ visible: true })
  await flushPromises()
  return w
}

async function salvaCon(w, data) {
  if (data !== undefined) await w.findComponent(DatePickerFinto).vm.$emit('update:modelValue', data)
  await w.findComponent(AppDrawerFinto).vm.$emit('save')
  await flushPromises()
}

describe('UbicazioneDrawer — il ritiro', () => {
  beforeEach(() => {
    fetchDetail.mockReset()
    update.mockReset()
    update.mockResolvedValue({ id: 9 })
  })

  it('1. data scelta: il PATCH porta la sola data', async () => {
    await salvaCon(await apri({ obsoleto_dal: null }), new Date(2026, 11, 1))
    expect(update).toHaveBeenCalledWith(9, { obsoleto_dal: '2026-12-01' })
  })

  it('2. data cancellata: null, e torna in uso', async () => {
    await salvaCon(await apri({ obsoleto_dal: '2026-12-01', ritirato: true }), null)
    expect(update).toHaveBeenCalledWith(9, { obsoleto_dal: null })
  })

  it('3. data non toccata: nessun PATCH', async () => {
    await salvaCon(await apri({ obsoleto_dal: '2026-12-01', ritirato: true }))
    expect(update).not.toHaveBeenCalled()
  })

  it('4. il padre del dettaglio e\' la voce corrente della tendina', async () => {
    const padre = (w) => w.findAllComponents(LookupSelectFinta).find((s) => s.props('labelField') === 'etichetta')
    expect(padre(await apri({ parent_id: 4, parent_codice: 'A' })).props('voceCorrente')).toEqual({ id: 4, etichetta: 'A' })
    expect(padre(await apri()).props('voceCorrente')).toBeNull()
  })
})
