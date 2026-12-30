// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: i componenti del negozio che leggono dal backend, con le chiamate finte.
//
// Indice test:
//   1) la scheda aspetta il carrello: parte dalla quantita' della riga anche se
//      il carrello arriva dopo l'articolo
//   2) una ricerca che non riesce non lascia a video gli articoli di prima
//   3) gli indirizzi che non arrivano si richiedono
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'
import { reactive } from 'vue'

const api = vi.hoisted(() => ({
  getArticolo: vi.fn(), getCarrello: vi.fn(), listArticoli: vi.fn(), listCategorie: vi.fn(),
  listIndirizziConsegna: vi.fn(),
}))
vi.mock('../api', () => api)
const route = reactive({ query: {}, meta: {} })
vi.mock('vue-router', () => ({ useRoute: () => route, useRouter: () => ({ push: vi.fn(), replace: vi.fn() }) }))
vi.mock('../../../core/composables/useNotify', () => ({
  useNotify: () => ({ success: vi.fn(), error: vi.fn(), errorConAzioni: vi.fn(), systemError: vi.fn() }),
}))

const { monta } = await import('../../../../test/montaggio')
const { useNegozioStore } = await import('../store')
const { default: ArticoloScheda } = await import('./ArticoloScheda.vue')
const { default: CarrelloConsegna } = await import('./CarrelloConsegna.vue')
const { default: CatalogoGriglia } = await import('./CatalogoGriglia.vue')
const { default: SelettoreQuantita } = await import('./SelettoreQuantita.vue')

const risposta = (data) => ({ data: { data } })
const stubs = { global: { stubs: { RouterLink: true, ArticoloCard: { template: '<li class="card" />' } } } }

describe('negozio: le letture dei componenti', () => {
  let negozio
  beforeEach(() => {
    setActivePinia(createPinia())
    Object.values(api).forEach((f) => f.mockReset())
    route.query = {}
    negozio = useNegozioStore()
    negozio.clienti = [{ cliente_id: 7, prezzi_iva_inclusa: false }]
    negozio.clienteId = 7
  })

  it('1) la scheda aspetta il carrello', async () => {
    let arriva
    api.getCarrello.mockReturnValue(new Promise((r) => { arriva = r }))
    api.getArticolo.mockResolvedValue(risposta({
      articolo_id: 'a', codice: 'A', descrizione: 'Valvola', categorie: [], testi: [], componenti: [], e_kit: false,
      unita: [{ uom_id: 10, uom_codice: 'pz', predefinita: true, passo: 1, ordinabile: true, imponibile: 1 }],
    }))
    negozio.caricaCarrello()
    const w = monta(ArticoloScheda, { articoloId: 'a' }, stubs)
    await flushPromises()
    arriva(risposta({ carrello_id: 5, versione: 1, righe: [{ riga_id: 1, articolo_id: 'a', uom_id: 10, quantita: 5, modificabile: true }] }))
    await flushPromises()
    expect(w.findComponent(SelettoreQuantita).props('modelValue')).toBe(5)
  })

  it('2) la ricerca che non riesce', async () => {
    api.listCategorie.mockResolvedValue(risposta({ results: [] }))
    api.listArticoli.mockResolvedValueOnce(risposta({ count: 1, results: [{ articolo_id: 'a' }] }))
    const w = monta(CatalogoGriglia, {}, stubs)
    await flushPromises()
    expect(w.findAll('.card')).toHaveLength(1)
    api.listArticoli.mockRejectedValueOnce(new Error('giu'))
    route.query = { q: 'tubo' }
    await flushPromises()
    expect(w.findAll('.card')).toHaveLength(0)
    expect(w.text()).toContain('portale.negozio.errore_titolo')
  })

  it('3) gli indirizzi si richiedono', async () => {
    api.listIndirizziConsegna.mockRejectedValueOnce(new Error('giu'))
      .mockResolvedValueOnce(risposta({ results: [{ origine: 'RUOLO', indirizzo_id: 1, indirizzo: 'Via Roma 1', tipo_descrizione: 'Sede' }] }))
    const w = monta(CarrelloConsegna, {}, stubs)
    await flushPromises()
    await w.find('.negozio-btn').trigger('click')
    await flushPromises()
    expect(w.text()).toContain('Via Roma 1')
  })
})
