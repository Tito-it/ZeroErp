// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: `RecuperoNumeriSceltaDialog` — la scelta di registro e contatore che
//        precede la procedura di recupero dei numeri, dal pulsante della lista
//        dei recuperi (Tool fatturazione).
// Note: si monta il dialog vero; sono finti le letture, il guscio, la `Select`
//       e la procedura (che ha il suo spec).
//
// Indice test:
//   1) più registri: nessuno preselezionato, «Avanti» spento; scelto registro
//      e contatore, la procedura si apre su quelli e la scelta si chiude
//   2) un registro e un contatore soli: già scelti
//   3) registro che non ha mai numerato: lo dice, «Avanti» resta spento
//   4) i contatori di un registro lasciato non finiscono su quello nuovo
//   5) il recupero riuscito si propaga a chi ha aperto la scelta
//   6) la lettura dei registri fallita si legge nel dialog
//   7) i contatori non letti: l'errore non sopravvive alla riapertura
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'

const listRegistriRecuperabili = vi.fn()
const getRegistro = vi.fn()
vi.mock('../api/recuperoNumeri', () => ({
  listRegistriRecuperabili: (...a) => listRegistriRecuperabili(...a),
}))
vi.mock('../api/registriNumerazione', () => ({ getRegistro: (...a) => getRegistro(...a) }))
vi.mock('./RecuperoNumeriDialog.vue', async () => {
  const { defineComponent: def } = await import('vue')
  return {
    default: def({
      name: 'ProceduraFinta',
      props: ['visible', 'registroId', 'anno', 'serie'],
      emits: ['update:visible', 'recuperato'],
      render: () => null,
    }),
  }
})

const { monta } = await import('../../../test/montaggio')
const { default: SceltaDialog } = await import('./RecuperoNumeriSceltaDialog.vue')

const AppDialogFinto = defineComponent({
  name: 'AppDialogFinto',
  props: ['visible', 'header', 'saveDisabled'],
  emits: ['save', 'update:visible'],
  setup(_, { slots }) { return () => h('div', slots.default?.()) },
})
const SelectFinta = defineComponent({
  name: 'SelectFinta',
  props: ['modelValue', 'options', 'inputId', 'disabled'],
  emits: ['update:modelValue'],
  render: () => null,
})

const risposta = (data) => Promise.resolve({ data: { data } })
const registro = (id) => ({ id, codice: `R${id}`, descrizione: 'Fatture', attivo: true })
const contatore = (anno, serie = '') => ({ anno, serie, last_numero: 109 })

async function apri() {
  const w = monta(SceltaDialog, { visible: false }, {
    global: { stubs: { AppDialog: AppDialogFinto, Select: SelectFinta } },
  })
  await w.setProps({ visible: true })
  await flushPromises()
  return w
}
const guscio = (w) => w.findComponent(AppDialogFinto)
const procedura = (w) => w.findComponent({ name: 'ProceduraFinta' })
const campo = (w, id) => w.findAllComponents(SelectFinta).find((s) => s.props('inputId') === id)
async function scegli(w, id, valore) {
  campo(w, id).vm.$emit('update:modelValue', valore)
  await flushPromises()
}

describe('RecuperoNumeriSceltaDialog', () => {
  beforeEach(() => {
    listRegistriRecuperabili.mockReset()
    getRegistro.mockReset()
  })

  it('scelti registro e contatore apre la procedura su quelli', async () => {
    listRegistriRecuperabili.mockReturnValue(risposta({ results: [registro(7), registro(8)] }))
    getRegistro.mockReturnValue(risposta({ progressivi: [contatore(2026, 'A'), contatore(2025)] }))
    const w = await apri()
    expect(campo(w, 'recupero-registro').props('modelValue')).toBeNull()
    expect(guscio(w).props('saveDisabled')).toBe(true)

    await scegli(w, 'recupero-registro', 8)
    expect(getRegistro).toHaveBeenCalledWith(8)
    expect(guscio(w).props('saveDisabled')).toBe(true)
    await scegli(w, 'recupero-contatore', campo(w, 'recupero-contatore').props('options')[0].value)
    guscio(w).vm.$emit('save')
    await flushPromises()

    expect(procedura(w).props()).toMatchObject({ visible: true, registroId: 8, anno: 2026, serie: 'A' })
    expect(w.emitted('update:visible')).toEqual([[false]])
  })

  it('un registro e un contatore soli sono già scelti', async () => {
    listRegistriRecuperabili.mockReturnValue(risposta({ results: [registro(7)] }))
    getRegistro.mockReturnValue(risposta({ progressivi: [contatore(0)] }))
    const w = await apri()
    expect(campo(w, 'recupero-registro').props('modelValue')).toBe(7)
    expect(guscio(w).props('saveDisabled')).toBe(false)
  })

  it('un registro che non ha mai numerato lo dice', async () => {
    listRegistriRecuperabili.mockReturnValue(risposta({ results: [registro(7)] }))
    getRegistro.mockReturnValue(risposta({ progressivi: [] }))
    const w = await apri()
    expect(w.find('[data-test="nessun-contatore"]').exists()).toBe(true)
    expect(guscio(w).props('saveDisabled')).toBe(true)
  })

  it('i contatori di un registro lasciato si scartano', async () => {
    listRegistriRecuperabili.mockReturnValue(risposta({ results: [registro(7), registro(8)] }))
    let lenta
    getRegistro
      .mockReturnValueOnce(new Promise((r) => { lenta = r }))
      .mockReturnValueOnce(risposta({ progressivi: [contatore(2026), contatore(2025)] }))
    const w = await apri()
    await scegli(w, 'recupero-registro', 7)
    await scegli(w, 'recupero-registro', 8)
    lenta({ data: { data: { progressivi: [contatore(1999)] } } })
    await flushPromises()
    expect(campo(w, 'recupero-contatore').props('options').map((o) => o.value.anno)).toEqual([2026, 2025])
    expect(guscio(w).props('saveDisabled')).toBe(true)
  })

  it('il recupero riuscito si propaga', async () => {
    listRegistriRecuperabili.mockReturnValue(risposta({ results: [] }))
    const w = await apri()
    expect(w.find('[data-test="nessun-registro"]').exists()).toBe(true)
    procedura(w).vm.$emit('recuperato', { recupero_id: 3 })
    expect(w.emitted('recuperato')).toEqual([[{ recupero_id: 3 }]])
  })

  it('la lettura dei registri fallita si legge nel dialog', async () => {
    listRegistriRecuperabili.mockReturnValue(Promise.reject({
      response: { status: 422, data: { error: { code: 'E_X', message: 'Scegli un\'azienda.' } } },
    }))
    const w = await apri()
    expect(w.find('[data-test="errore-registri"]').text()).toContain('Scegli un\'azienda.')
  })

  it('l\'errore dei contatori non sopravvive alla riapertura', async () => {
    listRegistriRecuperabili.mockImplementation(() => risposta({ results: [registro(7), registro(8)] }))
    getRegistro.mockImplementation(() => Promise.reject({
      response: { status: 500, data: { error: { code: 'E_X', message: 'Non letto.' } } },
    }))
    const w = await apri()
    await scegli(w, 'recupero-registro', 7)
    expect(w.find('[data-test="errore-contatori"]').text()).toContain('Non letto.')

    await w.setProps({ visible: false })
    await w.setProps({ visible: true })
    await flushPromises()
    expect(w.find('[data-test="errore-contatori"]').exists()).toBe(false)
    expect(campo(w, 'recupero-contatore')).toBeTruthy()
  })
})
