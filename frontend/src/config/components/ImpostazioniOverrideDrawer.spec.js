// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Fissa per CHI scrive il drawer dei parametri (S-2, D-VS-8 di
//        brief-be-fe-db-verifica-sicurezza-2026-12): chi amministra sceglie
//        l'utente, e valore, salvataggio e rimozione sono i suoi; chi non
//        amministra apre una soglia in sola consultazione.
// Note: Il rischio e' muto: il proprio valore mostrato, o salvato, sotto il
//       nome di un altro. Le risposte arrivano a mano.
// Indice test:
//   1) una soglia, a chi non amministra: consultazione
//   2) l'utente scelto: la riga riletta per lui, e il salvataggio col suo id
//   3) finche' la riga dell'utente non arriva non si salva
//   4) l'elenco: il clic apre la voce nel form, il cestino toglie il SUO valore
//   5) una risposta superata da un'altra scelta si scarta
//   6) un nome scritto e non scelto ferma il salvataggio
//   7) salvato per un utente: drawer aperto, elenco riletto, form su chi guarda
//   8) una categoria scelta: la riga si rilegge per lei; per l'emittente
//      nessun elenco, e il drawer si chiude
//   9) a chi non amministra l'elenco non si chiede
//  10) riaperto su un altro parametro, la rilettura del primo si scarta
// ------------------------------------------------------------

import { describe, it, expect, vi, beforeEach } from 'vitest'
import { flushPromises } from '@vue/test-utils'
import { nextTick } from 'vue'

const h = vi.hoisted(() => ({
  isSuperAdmin: true, attese: [], elenco: null, saveOverride: null, removeOverride: null,
}))
vi.mock('../../stores/auth', () => ({
  useAuthStore: () => ({ get isSuperAdmin() { return h.isSuperAdmin } }),
}))
vi.mock('../stores/impostazioni', () => ({
  useImpostazioniStore: () => ({ saveOverride: h.saveOverride, removeOverride: h.removeOverride }),
}))
vi.mock('../../core/composables/useConfirmAction', () => ({
  useConfirmAction: () => ({ confirmAction: ({ onAccept }) => onAccept() }),
}))
vi.mock('../../core/apiCore', () => ({
  fetchParameterPersonalizzazioni: vi.fn(() => Promise.resolve({ data: { data: h.elenco } })),
  fetchParameterSettings: vi.fn((params) => new Promise((resolve) => {
    h.attese.push({ params, rispondi: (riga) => resolve({ data: { data: { count: 1, results: [riga] } } }) })
  })),
}))
vi.mock('../../core/components/AppDrawer.vue', () => ({
  default: {
    name: 'AppDrawer',
    props: ['footer', 'saveDisabled', 'modificato'],
    emits: ['save'],
    template: '<div><slot /><slot name="footer-azioni" /></div>',
  },
}))
vi.mock('../../core/components/OperatoreLookup.vue', () => ({
  default: { name: 'OperatoreLookup', props: ['modelValue'], emits: ['update:modelValue', 'update:inSospeso'], template: '<i />' },
}))
vi.mock('../../core/components/LookupSelect.vue', () => ({ default: { name: 'LookupSelect', template: '<i />' } }))

import { fetchParameterPersonalizzazioni } from '../../core/apiCore'
import ImpostazioniOverrideDrawer from './ImpostazioniOverrideDrawer.vue'
import { monta } from '../../../test/montaggio'

const SOGLIA = {
  code: 'VENDITE_MAX_SCONTO_PCT', default_value: '10', resolved_value: '33', user_value: '33',
  user_override_id: 1, ammette_override: true, soglia_autorizzazione: true,
}
const ROSSI = { auth_user_id: 8, username: 'rossi' }
const BIANCHI = { auth_user_id: 9, username: 'bianchi' }

async function apri() {
  const w = monta(ImpostazioniOverrideDrawer, { visible: false, parameter: SOGLIA })
  await w.setProps({ visible: true })
  await flushPromises()
  return w
}
const guscio = (w) => w.findComponent({ name: 'AppDrawer' })
const valore = (w) => w.findAllComponents({ name: 'InputText' }).at(-1).props('modelValue')

async function ambito(w, quale) {
  w.findComponent({ name: 'Select' }).vm.$emit('update:modelValue', quale)
  await nextTick()
}
async function scegli(w, utente) {
  await ambito(w, 'user')
  w.findComponent({ name: 'OperatoreLookup' }).vm.$emit('update:modelValue', utente)
  await flushPromises()
}

describe('ImpostazioniOverrideDrawer — per chi vale', () => {
  beforeEach(() => {
    h.isSuperAdmin = true
    h.attese.length = 0
    fetchParameterPersonalizzazioni.mockClear()
    h.elenco = {
      utenti: [
        { override_id: 70, auth_user_id: 8, username: 'rossi', denominazione: 'Rossi Mario', is_active: true, value: '7' },
        { override_id: 90, auth_user_id: 9, username: 'bianchi', denominazione: null, is_active: false, value: '9' },
      ],
      categorie_cliente: [
        { override_id: 50, categoria_cliente_id: 3, codice: 'ORO', descrizione: 'Oro', is_active: true, value: '5' },
      ],
    }
    h.saveOverride = vi.fn().mockResolvedValue({ override_id: 5 })
    h.removeOverride = vi.fn().mockResolvedValue({ deleted: true })
  })

  it('una soglia, a chi non amministra: consultazione', async () => {
    h.isSuperAdmin = false
    const w = await apri()
    expect(guscio(w).props('footer')).toBe('chiudi')
    expect(w.text()).toContain('config.impostazioni.soglia_hint')
  })

  it("l'utente scelto: la riga riletta per lui, e il salvataggio col suo id", async () => {
    const w = await apri()
    await scegli(w, ROSSI)
    expect(h.attese[0].params).toEqual({ code: SOGLIA.code, django_user_id: 8 })
    h.attese[0].rispondi({ ...SOGLIA, user_value: '7', resolved_value: '7', user_override_id: 70 })
    await flushPromises()
    expect(valore(w)).toBe('7')
    guscio(w).vm.$emit('save')
    await flushPromises()
    expect(h.saveOverride).toHaveBeenCalledWith(SOGLIA.code, '7', 'user', { djangoUserId: 8 })
  })

  it("finche' la riga dell'utente non arriva non si salva, ne' si legge la propria", async () => {
    const w = await apri()
    await scegli(w, ROSSI)
    expect(guscio(w).props('saveDisabled')).toBe(true)
    expect(valore(w)).toBe('')
  })

  it("l'elenco: il clic apre la voce nel form, il cestino toglie il SUO valore", async () => {
    const w = await apri()
    await ambito(w, 'user')
    expect(w.findAll('tbody tr').map((r) => r.find('button').text())).toEqual(['Rossi Mario', 'bianchi'])
    await w.findAll('tbody tr')[0].trigger('click')
    await flushPromises()
    expect(h.attese[0].params).toEqual({ code: SOGLIA.code, django_user_id: 8 })
    expect(w.findComponent({ name: 'OperatoreLookup' }).props('modelValue').auth_user_id).toBe(8)
    // Il cestino di un ALTRO, col primo aperto nel form.
    await w.findAll('tbody tr')[1].findComponent({ name: 'Button' }).trigger('click')
    await flushPromises()
    expect(h.removeOverride).toHaveBeenCalledWith(90, SOGLIA.code, 'user', { djangoUserId: 9 })
  })

  it('una risposta superata da un\'altra scelta si scarta', async () => {
    const w = await apri()
    await scegli(w, ROSSI)
    await scegli(w, BIANCHI)
    h.attese[1].rispondi({ ...SOGLIA, user_value: '9', user_override_id: 90 })
    await flushPromises()
    h.attese[0].rispondi({ ...SOGLIA, user_value: '7', user_override_id: 70 })
    await flushPromises()
    expect(valore(w)).toBe('9')
  })

  it('un nome scritto e non scelto ferma il salvataggio', async () => {
    const w = await apri()
    await scegli(w, ROSSI)
    h.attese[0].rispondi({ ...SOGLIA, user_value: '7', user_override_id: 70 })
    await flushPromises()
    const lookup = w.findComponent({ name: 'OperatoreLookup' })
    lookup.vm.$emit('update:inSospeso', true)
    await nextTick()
    expect(guscio(w).props('saveDisabled')).toBe(true)
    lookup.vm.$emit('update:inSospeso', false)
    await nextTick()
    expect(guscio(w).props('saveDisabled')).toBe(false)
  })

  it('salvato per un utente: drawer aperto, elenco riletto, form su chi guarda', async () => {
    const w = await apri()
    await scegli(w, ROSSI)
    h.attese[0].rispondi({ ...SOGLIA, user_value: '7', user_override_id: 70 })
    await flushPromises()
    guscio(w).vm.$emit('save')
    await flushPromises()
    expect(h.attese[1].params).toEqual({ code: SOGLIA.code })
    h.attese[1].rispondi({ ...SOGLIA, user_value: '34' })
    await flushPromises()
    expect(w.emitted('saved')).toHaveLength(1)
    expect(w.emitted('update:visible')).toBeUndefined()
    expect(fetchParameterPersonalizzazioni).toHaveBeenCalledTimes(2)
    expect(w.findComponent({ name: 'OperatoreLookup' }).props('modelValue')).toBeNull()
    expect(valore(w)).toBe('34')
    expect(guscio(w).props('modificato')).toBe(false)
  })

  it("una categoria scelta: la riga si rilegge per lei; per l'emittente nessun elenco", async () => {
    const w = await apri()
    expect(w.find('tbody').exists()).toBe(false)
    await ambito(w, 'categoria_cliente')
    await w.find('tbody tr').trigger('click')
    await flushPromises()
    expect(h.attese[0].params).toEqual({ code: SOGLIA.code, categoria_cliente_id: 3 })
    h.attese[0].rispondi({ ...SOGLIA, categoria_cliente_value: '5', categoria_cliente_override_id: 50 })
    await flushPromises()
    expect(valore(w)).toBe('5')
    guscio(w).vm.$emit('save')
    await flushPromises()
    expect(h.saveOverride).toHaveBeenCalledWith(SOGLIA.code, '5', 'categoria_cliente', { categoriaClienteId: 3 })
    await ambito(w, 'emittente')
    guscio(w).vm.$emit('save')
    await flushPromises()
    expect(w.emitted('update:visible').at(-1)).toEqual([false])
  })

  it('riaperto su un altro parametro, la rilettura del primo si scarta', async () => {
    const w = await apri()
    await scegli(w, ROSSI)
    h.attese[0].rispondi({ ...SOGLIA, user_value: '7', user_override_id: 70 })
    await flushPromises()
    guscio(w).vm.$emit('save')
    await flushPromises()
    await w.setProps({ visible: false })
    await w.setProps({ visible: true, parameter: { ...SOGLIA, code: 'ALTRO', resolved_value: '99' } })
    await flushPromises()
    h.attese[1].rispondi({ ...SOGLIA, resolved_value: '34' })
    await flushPromises()
    expect(valore(w)).toBe('99')
  })

  it("a chi non amministra l'elenco non si chiede", async () => {
    h.isSuperAdmin = false
    const w = await apri()
    expect(fetchParameterPersonalizzazioni).not.toHaveBeenCalled()
    expect(w.find('table').exists()).toBe(false)
  })
})
