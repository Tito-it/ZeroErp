// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il drawer «Porte del portale» di un'azienda (brief-db-accessi-area-
//        clienti §5.10.5 punto 3, §5.14.6 punto 2): dal 2026-12-04 la lista a
//        catalogo `anagrafiche.emittenti_fiscali_porte` sul BB
//        `ListaConFormInline`, col form `EmittenteFiscalePortaForm`. La porta
//        nuova in POST con l'url com'e' scritto, la correzione in PATCH col solo
//        indirizzo (il form parte dall'URL, non dalla chiave), lo spegnimento
//        in PATCH col solo `attivo`, il titolo di principale in PATCH col solo
//        `principale`, il campo in rosso quando il DB rifiuta l'indirizzo.
// ⚠️ Si fingono l'API (risponde come axios, `{ data: { data } }`), il guscio
//    `AppDrawer`, il guscio `DrawerTabLista` (il vero chiede la config del
//    catalogo: qui rende le azioni di pagina come pulsanti, le righe
//    cliccabili e il kebab di ogni riga) e la conferma (accettata subito: qui
//    si prova cosa parte). Store, `ListaConFormInline` e form sono veri.
//
// Indice test:
//   1) legge col padre e con l'azienda come emittente esplicito; «Nuova
//      porta» → POST con l'url scritto (spazi tolti) e rilettura
//   2) il clic su una porta apre il form con l'URL, e il Salva manda la PATCH
//      col solo indirizzo
//   3) «Disattiva» → PATCH col solo `attivo: false`; su una porta spenta c'e'
//      «Riattiva»
//   4) «Rendi principale» solo sulle porte accese che non lo sono → PATCH col
//      solo `principale: true`
//   5) rifiuto del DB sul campo: il form resta aperto, il campo e' segnato
// ------------------------------------------------------------

import { describe, it, expect, vi, beforeEach } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

vi.mock('vue-router', () => ({
  useRoute: () => ({ query: {} }),
  useRouter: () => ({ push: vi.fn(), replace: vi.fn() }),
}))

const comeAxios = (data) => ({ data: { data } })
const PRINCIPALE = {
  id: 1, url: 'https://www.azienda.example/clienti', indirizzo: 'azienda.example/clienti',
  principale: true, attivo: true,
}
const ACCESA = {
  id: 2, url: 'https://seconda.example', indirizzo: 'seconda.example', principale: false, attivo: true,
}
const SPENTA = {
  id: 3, url: 'https://vecchia.example', indirizzo: 'vecchia.example', principale: false, attivo: false,
}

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

const AppDrawerFinto = defineComponent({
  name: 'AppDrawerFinto',
  setup(_, { slots }) {
    return () => h('div', slots.default?.())
  },
})

let emittenteEsplicito
const DrawerTabListaFinto = defineComponent({
  name: 'DrawerTabListaFinto',
  props: {
    rows: { type: Array, default: () => [] },
    pageActions: { type: Array, default: () => [] },
    emittenteEsplicito: { type: Number, default: null },
  },
  emits: ['row-click'],
  setup(props, { emit, slots }) {
    return () => {
      emittenteEsplicito = props.emittenteEsplicito
      return h('div', [
        ...props.pageActions
          .filter((a) => (typeof a.visible === 'function' ? a.visible() : a.visible !== false))
          .map((a) => h('button', { class: `azione-${a.key}`, onClick: a.command }, a.key)),
        ...props.rows.map((r) => h('div', [
          h('span', { class: 'riga', onClick: () => emit('row-click', r) }, r.url),
          slots.actions?.({ data: r }),
        ])),
      ])
    }
  },
})

async function apri() {
  const w = monta(Drawer, { visible: true, emittenteId: 31 }, {
    global: { stubs: { AppDrawer: AppDrawerFinto, DrawerTabLista: DrawerTabListaFinto } },
  })
  await flushPromises()
  return w
}

const azione = (w, riga, key) => w.findAllComponents(RowActionsMenu)
  .find(m => m.props('row').id === riga.id).props('actions').find(a => a.key === key)
const campo = (w) => w.find('#porta-indirizzo')
const salva = (w) => w.findAll('button').find(b => b.text().includes('common.save'))

describe('EmittenteFiscalePorteDrawer', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    listEmittentePorte.mockReset()
      .mockResolvedValue(comeAxios({ count: 3, results: [PRINCIPALE, ACCESA, SPENTA] }))
    createEmittentePorta.mockReset().mockResolvedValue(comeAxios({ id: 4 }))
    updateEmittentePorta.mockReset().mockResolvedValue(comeAxios({ updated: true }))
  })

  it('1) legge col padre e l\'azienda esplicita; «Nuova porta» → POST e rilettura', async () => {
    const w = await apri()
    expect(listEmittentePorte).toHaveBeenCalledTimes(1)
    const [padre, params] = listEmittentePorte.mock.calls[0]
    expect(padre).toBe(31)
    // ⭐ La lista e' `perimetro_emittente`: l'azienda del drawer e' il suo
    //    emittente, anche per il SUPER_ADMIN su «tutti».
    expect(params.emittente_fiscale_id).toBe(31)
    expect(emittenteEsplicito).toBe(31)
    expect(campo(w).exists()).toBe(false)

    await w.find('.azione-new').trigger('click')
    await campo(w).setValue('  https://www.nuova.example/  ')
    await salva(w).trigger('click')
    await flushPromises()

    expect(createEmittentePorta).toHaveBeenCalledWith(31, { indirizzo: 'https://www.nuova.example/' })
    expect(listEmittentePorte).toHaveBeenCalledTimes(2)
    expect(campo(w).exists()).toBe(false)
  })

  it('2) il clic apre il form con l\'URL; il Salva manda la PATCH col solo indirizzo', async () => {
    const w = await apri()
    await w.findAll('.riga')[0].trigger('click')
    // L'url pubblico, non la chiave: e' quello che il super admin ha scritto.
    expect(campo(w).element.value).toBe(PRINCIPALE.url)
    await campo(w).setValue('https://www.azienda.example/portale')
    await salva(w).trigger('click')
    await flushPromises()
    expect(updateEmittentePorta).toHaveBeenCalledWith(31, 1, { indirizzo: 'https://www.azienda.example/portale' })
  })

  it('3) «Disattiva» → PATCH col solo attivo; sulla porta spenta c\'e\' «Riattiva»', async () => {
    const w = await apri()
    expect(azione(w, ACCESA, 'disattiva').visible).toBe(true)
    expect(azione(w, ACCESA, 'riattiva').visible).toBe(false)
    expect(azione(w, SPENTA, 'riattiva').visible).toBe(true)

    azione(w, ACCESA, 'disattiva').command()
    await flushPromises()
    expect(updateEmittentePorta).toHaveBeenCalledWith(31, 2, { attivo: false })
    expect(listEmittentePorte).toHaveBeenCalledTimes(2)
  })

  it('4) «Rendi principale» solo sulle accese non principali → PATCH col solo principale', async () => {
    const w = await apri()
    expect(azione(w, PRINCIPALE, 'principale').visible).toBe(false)
    expect(azione(w, SPENTA, 'principale').visible).toBe(false)
    expect(azione(w, ACCESA, 'principale').visible).toBe(true)

    azione(w, ACCESA, 'principale').command()
    await flushPromises()
    expect(updateEmittentePorta).toHaveBeenCalledWith(31, 2, { principale: true })
    expect(listEmittentePorte).toHaveBeenCalledTimes(2)
  })

  it('5) rifiuto del DB sul campo: il form resta aperto, il campo e\' segnato', async () => {
    createEmittentePorta.mockRejectedValue({
      response: { status: 409, data: { error: {
        code: 'E_PORTA_INDIRIZZO_OCCUPATO', message: 'Indirizzo gia\' usato', fields: ['indirizzo'],
      } } },
    })
    const w = await apri()
    await w.find('.azione-new').trigger('click')
    await campo(w).setValue('https://azienda.example/clienti')
    await salva(w).trigger('click')
    await flushPromises()
    expect(campo(w).exists()).toBe(true)
    expect(campo(w).classes()).toContain('p-invalid')
    expect(listEmittentePorte).toHaveBeenCalledTimes(1)
  })
})
