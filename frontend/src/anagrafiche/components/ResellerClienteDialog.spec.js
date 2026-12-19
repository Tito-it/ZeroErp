// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: `ResellerClienteDialog` — il reseller di un cliente esistente
//        (brief-db-reseller §6.5, punti 2 e 3).
//
// ⚠️ Il `<Dialog>` di PrimeVue qui e' un FINTO che rende slot e footer, e il
//    client API e' finto: si prova CHE COSA il dialog chiede e manda.
//
// Indice test:
//   1) all'apertura legge i proposti del cliente; il reseller attuale, se e'
//      fra loro, e' gia' scelto e «Assegna» resta spento finche' non cambia
//   2) scelto un altro reseller, «Assegna» manda il suo id ed emette `saved`
//   3) «Togli il reseller» c'e' solo se il cliente ne ha uno, e manda `null`
//   4) nessun reseller proponibile: l'avviso al posto della tendina
//   5) un rifiuto del backend non emette `saved` e non chiude
//   6) la lettura dei proposti fallisce: niente avviso «nessun reseller», che
//      sarebbe falso (/verifica 2026-12-19)
// ------------------------------------------------------------

import { describe, it, expect, beforeEach, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { setActivePinia, createPinia } from 'pinia'

// La rotta della pagina (la legge «modifiche non salvate»).
vi.mock('vue-router', () => ({
  useRoute: () => ({ path: '/anagrafiche/clienti', query: {}, fullPath: '/anagrafiche/clienti' }),
}))
vi.mock('../api/anagrafiche', () => ({
  lookupResellersCliente: vi.fn(),
  assegnaResellerCliente: vi.fn(),
}))

import { lookupResellersCliente, assegnaResellerCliente } from '../api/anagrafiche'
import ResellerClienteDialog from './ResellerClienteDialog.vue'
import { monta } from '../../../test/montaggio'

const DialogFinto = defineComponent({
  name: 'DialogFinto',
  props: ['visible', 'header', 'pt'],
  emits: ['update:visible'],
  setup(props, { slots }) {
    return () =>
      h('div', { class: 'dialog-finto' }, [
        h('main', slots.default?.()),
        h('footer', slots.footer?.()),
      ])
  },
})

const MESSAGGI = {
  anagrafiche: { clienti: {
    reseller_dialog_titolo: 'Reseller del cliente', reseller_hint: 'hint',
    field_reseller: 'Reseller', reseller_select: 'Scegli', reseller_assegna: 'Assegna',
    reseller_togli: 'Togli il reseller', reseller_nessuno_proponibile: 'Nessun reseller',
    reseller_assegnato: 'Assegnato', reseller_tolto: 'Tolto',
  } },
  common: { cancel: 'Annulla', save: 'Salva' },
}

const PROPOSTI = [
  { id: 3, codice: 'RES-000003', descrizione: 'Alfa' },
  { id: 4, codice: 'RES-000004', descrizione: 'Beta' },
]

// Si monta chiuso e si apre: i proposti si leggono all'apertura.
async function apri(resellerAttualeId = null) {
  const w = monta(
    ResellerClienteDialog,
    { visible: false, clienteId: 7, resellerAttualeId },
    { messages: MESSAGGI, global: { stubs: { Dialog: DialogFinto } } },
  )
  await w.setProps({ visible: true })
  await flushPromises()
  return w
}

const pulsante = (w, testo) => w.find('footer').findAll('button').find((b) => b.text() === testo)
const tendina = (w) => w.findComponent({ name: 'Select' })

describe('ResellerClienteDialog', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    lookupResellersCliente.mockReset().mockResolvedValue({ data: { data: { results: PROPOSTI } } })
    assegnaResellerCliente.mockReset().mockResolvedValue({ data: { data: { billing_account_aggiornati: 1 } } })
  })

  it('1) legge i proposti; il reseller attuale e\' gia\' scelto, Assegna spento', async () => {
    const w = await apri(4)
    expect(lookupResellersCliente).toHaveBeenCalledWith(7)
    expect(tendina(w).props('options').map((o) => o.etichetta))
      .toEqual(['RES-000003 — Alfa', 'RES-000004 — Beta'])
    expect(tendina(w).props('modelValue')).toBe(4)
    expect(pulsante(w, 'Assegna').attributes('disabled')).toBeDefined()
  })

  it('2) scelto un altro reseller, Assegna manda il suo id', async () => {
    const w = await apri(4)
    tendina(w).vm.$emit('update:modelValue', 3)
    await flushPromises()
    await pulsante(w, 'Assegna').trigger('click')
    await flushPromises()
    expect(assegnaResellerCliente).toHaveBeenCalledWith(7, 3)
    expect(w.emitted('saved')).toHaveLength(1)
    expect(w.emitted('update:visible')).toEqual([[false]])
  })

  it('3) Togli il reseller: solo se ne ha uno, e manda null', async () => {
    const senza = await apri(null)
    expect(pulsante(senza, 'Togli il reseller')).toBeUndefined()
    const w = await apri(4)
    await pulsante(w, 'Togli il reseller').trigger('click')
    await flushPromises()
    expect(assegnaResellerCliente).toHaveBeenCalledWith(7, null)
    expect(w.emitted('saved')).toHaveLength(1)
  })

  it('4) nessun reseller proponibile: l\'avviso al posto della tendina', async () => {
    lookupResellersCliente.mockResolvedValue({ data: { data: { results: [] } } })
    const w = await apri(null)
    expect(w.text()).toContain('Nessun reseller')
    expect(tendina(w).exists()).toBe(false)
  })

  it('5) un rifiuto non emette saved e non chiude', async () => {
    assegnaResellerCliente.mockRejectedValue({
      response: { status: 409, data: { error: { code: 'E_BA_RESELLER_CON_STORIA', message: 'no' } } },
    })
    const w = await apri(4)
    await pulsante(w, 'Togli il reseller').trigger('click')
    await flushPromises()
    expect(w.emitted('saved')).toBeUndefined()
    expect(w.emitted('update:visible')).toBeUndefined()
  })

  it('6) lettura dei proposti fallita: niente avviso «nessun reseller»', async () => {
    lookupResellersCliente.mockRejectedValue({
      response: { status: 500, data: { error: { code: 'E_INTERNO', message: 'no' } } },
    })
    const w = await apri(null)
    expect(w.text()).not.toContain('Nessun reseller')
  })
})
