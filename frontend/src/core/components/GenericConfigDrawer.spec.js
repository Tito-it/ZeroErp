// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il drawer generico delle tabelle di configurazione mostra spente le
//        colonne che il verbo non scrive (`scrivibile: false` nel metadata) e
//        non le manda mai.
// Note: si monta il drawer vero, coi suoi campi; sono finti le API e il guscio.
//
// Indice test:
//  1. modifica: il codice si vede spento, la descrizione si scrive, e il PATCH
//     porta la sola descrizione
//  2. creazione: la colonna che non si scrive non c'e'
//  3. col motivo di sola lettura: il motivo si vede, i campi sono spenti e il
//     guscio e' in sola lettura
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'
import InputText from 'primevue/inputtext'
import ToggleSwitch from 'primevue/toggleswitch'

const risposta = (data) => ({ data: { data } })
const colonna = (name, type, scrivibile) => ({
  name, type, scrivibile, nullable: false, has_default: false, default: null,
  is_pk: name === 'id', references: null, references_column: null, references_lookup: false,
})
const updateConfigRecord = vi.fn()
vi.mock('../api/configTables', () => ({
  getConfigTableMetadata: vi.fn(async () => risposta({
    columns: [
      colonna('id', 'number', false),
      colonna('codice', 'text', false),
      colonna('descrizione', 'text', true),
      colonna('attivo', 'boolean', false),
    ],
  })),
  getConfigRecord: vi.fn(async () => risposta({
    id: 14, codice: 'SCARICO_VEN', descrizione: 'Scarico', attivo: true,
  })),
  createConfigRecord: vi.fn(),
  updateConfigRecord,
}))

const { monta } = await import('../../../test/montaggio')
const { default: GenericConfigDrawer } = await import('./GenericConfigDrawer.vue')

const AppDrawerFinto = defineComponent({
  name: 'AppDrawerFinto',
  props: ['readonly'],
  emits: ['save'],
  setup: (_, { slots }) => () => h('div', [slots.default?.()]),
})

async function apri(props) {
  const w = monta(GenericConfigDrawer, { visible: false, rel: 'magazzino.causali', ...props }, {
    global: { stubs: { AppDrawer: AppDrawerFinto } },
  })
  await w.setProps({ visible: true })
  await flushPromises()
  return w
}

describe('GenericConfigDrawer — le colonne che non si scrivono', () => {
  beforeEach(() => {
    updateConfigRecord.mockReset()
    updateConfigRecord.mockResolvedValue(risposta({ updated: true }))
  })

  it('1. in modifica si vedono spente e non viaggiano', async () => {
    const w = await apri({ mode: 'edit', recordId: 14 })
    const [codice, descrizione] = w.findAllComponents(InputText)
    expect(codice.element.value).toBe('SCARICO_VEN')
    expect(codice.element.disabled).toBe(true)
    expect(descrizione.element.disabled).toBe(false)
    expect(w.findComponent(ToggleSwitch).props('disabled')).toBe(true)

    await descrizione.setValue('Scarico da bolla')
    await w.findComponent(AppDrawerFinto).vm.$emit('save')
    await flushPromises()
    expect(updateConfigRecord).toHaveBeenCalledWith('magazzino.causali', 14, { descrizione: 'Scarico da bolla' })
  })

  it('2. in creazione non ci sono', async () => {
    const w = await apri({ mode: 'create' })
    expect(w.findAllComponents(InputText)).toHaveLength(1)
    expect(w.findComponent(ToggleSwitch).exists()).toBe(false)
  })

  it('3. in sola lettura dice perche\' e spegne tutto', async () => {
    const w = await apri({ mode: 'edit', recordId: 14, motivoSolaLettura: 'solo il SUPER_ADMIN' })
    expect(w.text()).toContain('solo il SUPER_ADMIN')
    expect(w.findAllComponents(InputText).every((c) => c.element.disabled)).toBe(true)
    expect(w.findComponent(AppDrawerFinto).props('readonly')).toBe(true)
  })
})
