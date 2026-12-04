// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il drawer «Porte del portale» di un'azienda (brief-db-accessi-area-
//        clienti §5.10.5, punto 3): la lista dal BE, la porta nuova in POST
//        con l'indirizzo com'e' scritto, la correzione in PATCH col solo
//        indirizzo, lo spegnimento in PATCH col solo `attivo`, il campo acceso
//        in rosso quando il DB rifiuta l'indirizzo.
// ⚠️ Si fingono l'API (risponde come axios, `{ data: { data } }`), il guscio
//    `AppDrawer` e la conferma (accettata subito: qui si prova cosa parte).
//
// Indice test:
//   1) la lista mostra gli indirizzi; «Nuova porta» apre il form, e il Salva
//      manda la POST con l'indirizzo scritto (spazi tolti) e rilegge la lista
//   2) «Correggi l'indirizzo» riempie il form e manda la PATCH col solo indirizzo
//   3) «Disattiva» manda la PATCH col solo `attivo: false`; su una porta spenta
//      c'e' «Riattiva»
//   4) rifiuto del DB col campo `indirizzo`: il form resta aperto e il campo e'
//      segnato
// ------------------------------------------------------------

import { describe, it, expect, vi, beforeEach } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'

const comeAxios = (data) => ({ data: { data } })
const ACCESA = { id: 1, indirizzo: 'azienda.example/clienti', attivo: true }
const SPENTA = { id: 2, indirizzo: 'vecchia.example', attivo: false }

const listEmittentePorte = vi.fn()
const createEmittentePorta = vi.fn()
const updateEmittentePorta = vi.fn()
vi.mock('../api/emittentiFiscali', () => ({
  listEmittentePorte: (...a) => listEmittentePorte(...a),
  createEmittentePorta: (...a) => createEmittentePorta(...a),
  updateEmittentePorta: (...a) => updateEmittentePorta(...a),
}))
vi.mock('../../core/composables/useConfirmAction', () => ({
  useConfirmAction: () => ({ confirmAction: ({ onAccept }) => onAccept() }),
}))

const { monta } = await import('../../../test/montaggio')
const { default: Drawer } = await import('./EmittenteFiscalePorteDrawer.vue')
const { default: RowActionsMenu } = await import('../../core/components/RowActionsMenu.vue')
const { default: PageActionsBar } = await import('../../core/components/PageActionsBar.vue')

const AppDrawerFinto = defineComponent({
  name: 'AppDrawerFinto',
  setup(_, { slots }) {
    return () => h('div', slots.default?.())
  },
})

async function apri() {
  const w = monta(Drawer, { visible: true, emittenteId: 31 }, {
    global: { stubs: { AppDrawer: AppDrawerFinto } },
  })
  await flushPromises()
  return w
}

const menuDi = (w, indirizzo) => w.findAllComponents(RowActionsMenu)
  .find(m => m.props('row').indirizzo === indirizzo)
const azione = (w, indirizzo, key) => menuDi(w, indirizzo).props('actions').find(a => a.key === key)
const campo = (w) => w.find('#porta-indirizzo')
const salva = (w) => w.findAll('button').find(b => b.text().includes('common.save'))

describe('EmittenteFiscalePorteDrawer', () => {
  beforeEach(() => {
    listEmittentePorte.mockReset().mockResolvedValue(comeAxios({ count: 2, results: [ACCESA, SPENTA] }))
    createEmittentePorta.mockReset().mockResolvedValue(comeAxios({ id: 3 }))
    updateEmittentePorta.mockReset().mockResolvedValue(comeAxios({ id: 1 }))
  })

  it('1) lista, poi «Nuova porta»: POST con l\'indirizzo scritto e rilettura', async () => {
    const w = await apri()
    expect(listEmittentePorte).toHaveBeenCalledWith(31)
    expect(w.text()).toContain('azienda.example/clienti')
    expect(campo(w).exists()).toBe(false)

    w.findComponent(PageActionsBar).props('actions').find(a => a.key === 'new').command()
    await flushPromises()
    await campo(w).setValue('  https://www.nuova.example/  ')
    await salva(w).trigger('click')
    await flushPromises()

    expect(createEmittentePorta).toHaveBeenCalledWith(31, { indirizzo: 'https://www.nuova.example/' })
    expect(listEmittentePorte).toHaveBeenCalledTimes(2)
    expect(campo(w).exists()).toBe(false)
  })

  it('2) «Correggi l\'indirizzo»: PATCH col solo indirizzo', async () => {
    const w = await apri()
    azione(w, ACCESA.indirizzo, 'modifica').command()
    await flushPromises()
    expect(campo(w).element.value).toBe(ACCESA.indirizzo)
    await campo(w).setValue('azienda.example/portale')
    await salva(w).trigger('click')
    await flushPromises()
    expect(updateEmittentePorta).toHaveBeenCalledWith(31, 1, { indirizzo: 'azienda.example/portale' })
  })

  it('3) «Disattiva»: PATCH col solo attivo; sulla porta spenta c\'e\' «Riattiva»', async () => {
    const w = await apri()
    expect(azione(w, ACCESA.indirizzo, 'disattiva').visible).toBe(true)
    expect(azione(w, ACCESA.indirizzo, 'riattiva').visible).toBe(false)
    expect(azione(w, SPENTA.indirizzo, 'riattiva').visible).toBe(true)

    azione(w, ACCESA.indirizzo, 'disattiva').command()
    await flushPromises()
    expect(updateEmittentePorta).toHaveBeenCalledWith(31, 1, { attivo: false })
    expect(listEmittentePorte).toHaveBeenCalledTimes(2)
  })

  it('4) rifiuto del DB sul campo: il form resta aperto, il campo e\' segnato', async () => {
    createEmittentePorta.mockRejectedValue({
      response: { status: 409, data: { error: {
        code: 'E_PORTA_INDIRIZZO_OCCUPATO', message: 'Indirizzo gia\' usato', fields: ['indirizzo'],
      } } },
    })
    const w = await apri()
    w.findComponent(PageActionsBar).props('actions').find(a => a.key === 'new').command()
    await flushPromises()
    await campo(w).setValue('azienda.example/clienti')
    await salva(w).trigger('click')
    await flushPromises()
    expect(campo(w).exists()).toBe(true)
    expect(campo(w).classes()).toContain('p-invalid')
    expect(listEmittentePorte).toHaveBeenCalledTimes(1)
  })
})
