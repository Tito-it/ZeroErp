// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il ritiro nel drawer del magazzino (brief-db-revisione-magazzino
//        §15.6): la data nel DELTA del PATCH, `null` per rimettere in uso.
// Note: si monta il drawer vero; sono finti lo store, l'emittente della
//       sessione, il guscio, i sotto-drawer e il calendario.
//
// Indice test:
//  1. data scelta: il PATCH porta la sola `obsoleto_dal`, come `YYYY-MM-DD`
//  2. data cancellata: `obsoleto_dal: null`
//  3. data non toccata: nessun PATCH
//  4. «Scegli» l'indirizzo segue la LETTURA dell'oggetto indirizzo: spento,
//     col motivo, solo se e' BLOCCATO (D-SO-13)
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'
import Button from 'primevue/button'

const fetchDetail = vi.fn()
const update = vi.fn()
vi.mock('../stores/magazzini', () => ({
  useMagazziniStore: () => ({ fetchDetail, update, create: vi.fn() }),
}))

const { monta } = await import('../../../test/montaggio')
const { utenteConPermessi } = await import('../../../test/permessi')
const { default: MagazzinoDrawer } = await import('./MagazzinoDrawer.vue')

const AppDrawerFinto = defineComponent({
  name: 'AppDrawerFinto',
  emits: ['save'],
  setup: (_, { slots }) => () => h('div', [slots.default?.()]),
})
const DatePickerFinto = defineComponent({
  name: 'DatePickerFinto',
  props: { modelValue: { type: null, default: null } },
  emits: ['update:modelValue'],
  render: () => null,
})

async function apri(dettaglio = {}) {
  fetchDetail.mockResolvedValue({
    id: 3, codice: 'MAG', descrizione: 'Deposito', indirizzo_dettaglio_id: 5, attivo: true, ...dettaglio,
  })
  const w = monta(MagazzinoDrawer, { visible: false, mode: 'edit', magazzinoId: 3 }, {
    global: {
      stubs: {
        AppDrawer: AppDrawerFinto, DatePicker: DatePickerFinto,
        EmittenteFiscaleField: true, IndirizziSoggettoDrawer: true, MagazzinoUbicazioniDrawer: true,
      },
    },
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

describe('MagazzinoDrawer — il ritiro', () => {
  beforeEach(() => {
    fetchDetail.mockReset()
    update.mockReset()
    update.mockResolvedValue({ id: 3 })
  })

  it('1. data scelta: il PATCH porta la sola data', async () => {
    await salvaCon(await apri({ obsoleto_dal: null }), new Date(2026, 11, 1))
    expect(update).toHaveBeenCalledWith(3, { obsoleto_dal: '2026-12-01' })
  })

  it('2. data cancellata: null, e torna in uso', async () => {
    await salvaCon(await apri({ obsoleto_dal: '2026-12-01', ritirato: true }), null)
    expect(update).toHaveBeenCalledWith(3, { obsoleto_dal: null })
  })

  it('3. data non toccata: nessun PATCH', async () => {
    await salvaCon(await apri({ obsoleto_dal: '2026-12-01', ritirato: true }))
    expect(update).not.toHaveBeenCalled()
  })
})

describe('MagazzinoDrawer — la scelta dell\'indirizzo', () => {
  it.each([['BLOCCATO', true], ['LETTURA', false]])('4. indirizzo in %s: «Scegli» spento = %s', async (livello, spento) => {
    setActivePinia(createPinia())
    utenteConPermessi({
      aree: { anagrafiche: 'TUTTO', magazzino: 'TUTTO' }, oggetti: { 'anagrafiche.indirizzo': livello },
    })
    const w = await apri({ emittente_soggetto_id: 'u-1' })
    const scegli = w.findAllComponents(Button).find((b) => b.props('label') === 'magazzino.magazzini.scegli_indirizzo')
    expect(scegli.element.disabled).toBe(spento)
    expect(w.text().includes('anagrafiche.permessi_figli.bloccato')).toBe(spento)
  })
})
