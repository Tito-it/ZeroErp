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
//   2-bis) al ritorno dalla scheda il catalogo ritrova le righe di prima, solo
//      se i filtri dell'indirizzo sono quelli (`useMostraAltre`)
//   3) gli indirizzi che non arrivano si richiedono, e la scelta va a chi ospita
//   4) la consegna gia' scelta si legge; a negozio chiuso non si cambia
//   5) la scheda mostra l'immagine principale intera, e lascia scegliere le altre
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'
import { reactive } from 'vue'

const api = vi.hoisted(() => ({
  getArticolo: vi.fn(), getCarrello: vi.fn(), listArticoli: vi.fn(), listCategorie: vi.fn(),
  listIndirizziConsegna: vi.fn(), leggiImmagineArticolo: vi.fn(),
}))
vi.mock('../api', () => api)
const route = reactive({ query: {}, meta: {} })
vi.mock('vue-router', () => ({
  useRoute: () => route, useRouter: () => ({ push: vi.fn(), replace: vi.fn() }), onBeforeRouteLeave: vi.fn(),
}))
vi.mock('../../../core/composables/useNotify', () => ({
  useNotify: () => ({ success: vi.fn(), error: vi.fn(), errorConAzioni: vi.fn(), systemError: vi.fn() }),
}))

const { monta } = await import('../../../../test/montaggio')
const { useNegozioStore } = await import('../store')
const { default: ArticoloScheda } = await import('./ArticoloScheda.vue')
const { default: SceltaConsegna } = await import('./SceltaConsegna.vue')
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
      immagini: [],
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

  it('2-bis) al ritorno dalla scheda il catalogo ritrova le righe di prima, coi filtri dell\'indirizzo', async () => {
    api.listCategorie.mockResolvedValue(risposta({ results: [] }))
    api.listArticoli.mockResolvedValue(risposta({ count: 90, results: [{ articolo_id: 'a' }] }))
    route.query = { q: 'tubo' }
    history.replaceState({ mostraAltre: { catalogo: { righe: 48, filtri: { search: 'tubo' } } } }, '')
    monta(CatalogoGriglia, {}, stubs)
    await flushPromises()
    expect(api.listArticoli).toHaveBeenLastCalledWith(7, { search: 'tubo', categoria_id: undefined, limit: 48, offset: 0 })
    // Un indirizzo con un'altra ricerca non eredita quelle righe.
    api.listArticoli.mockClear()
    route.query = { q: 'valvola' }
    history.replaceState({ mostraAltre: { catalogo: { righe: 48, filtri: { search: 'tubo' } } } }, '')
    monta(CatalogoGriglia, {}, stubs)
    await flushPromises()
    history.replaceState(null, '')
    expect(api.listArticoli).toHaveBeenLastCalledWith(7, { search: 'valvola', categoria_id: undefined, limit: 12, offset: 0 })
  })

  it('3) gli indirizzi si richiedono', async () => {
    api.listIndirizziConsegna.mockRejectedValueOnce(new Error('giu'))
      .mockResolvedValueOnce(risposta({ results: [{ origine: 'RUOLO', indirizzo_id: 1, indirizzo: 'Via Roma 1', tipo_descrizione: 'Sede' }] }))
    const scegli = vi.fn().mockResolvedValue(true)
    const w = monta(SceltaConsegna, { clienteId: 7, consegna: null, titolo: 'Consegna a', scegli }, stubs)
    await flushPromises()
    await w.find('.negozio-btn').trigger('click')
    await flushPromises()
    expect(api.listIndirizziConsegna).toHaveBeenLastCalledWith(7)
    expect(w.text()).toContain('Via Roma 1')
    await w.find('.consegna__voce').trigger('click')
    expect(scegli).toHaveBeenCalledWith(expect.objectContaining({ origine: 'RUOLO', indirizzo_id: 1 }))
  })

  it('4) la consegna gia\' scelta si legge; l\'elenco si apre con «Cambia», e non a negozio chiuso', async () => {
    api.listIndirizziConsegna.mockResolvedValue(risposta({ results: [
      { origine: 'RUOLO', indirizzo_id: 1, indirizzo: 'Via Roma 1', tipo_descrizione: 'Sede', tipo_codice: 'SL' },
      { origine: 'SOGGETTO', indirizzo_id: 1, indirizzo: 'Via Po 9', tipo_descrizione: 'Consegna', tipo_codice: 'CON' },
    ] }))
    const consegna = { origine: 'SOGGETTO', indirizzo_id: 1, indirizzo: 'Via Po 9' }
    const w = monta(SceltaConsegna, { clienteId: 7, consegna, titolo: 'Consegna abituale', scegli: vi.fn() }, stubs)
    await flushPromises()
    expect(api.listIndirizziConsegna).not.toHaveBeenCalled()
    expect(w.text()).toContain('Via Po 9')
    await w.find('.negozio-btn').trigger('click')
    await flushPromises()
    // Due candidati con lo stesso id e origine diversa: scelto e' il solo del soggetto.
    expect(w.findAll('.consegna__voce').map((v) => v.attributes('aria-pressed'))).toEqual(['false', 'true'])

    const ferma = monta(SceltaConsegna, {
      clienteId: 7, consegna: null, titolo: 'Consegna abituale', scegli: vi.fn(), modificabile: false,
    }, stubs)
    await flushPromises()
    expect(ferma.find('.negozio-btn').exists()).toBe(false)
    expect(ferma.text()).toContain('portale.negozio.consegna.assente')
  })

  it('5) la scheda: l\'immagine principale intera, e le altre a scelta', async () => {
    URL.createObjectURL = vi.fn((blob) => `blob:${blob}`)
    api.leggiImmagineArticolo.mockImplementation(async (_c, id, { intera = false } = {}) => (
      { data: `${id}-${intera ? 'intera' : 'miniatura'}` }
    ))
    api.getCarrello.mockResolvedValue(risposta({ carrello_id: null, righe: [] }))
    api.getArticolo.mockResolvedValue(risposta({
      articolo_id: 'a', codice: 'A', descrizione: 'Valvola', categorie: [], testi: [], componenti: [], e_kit: false,
      immagini: [{ immagine_id: 31, ordine: 1, principale: false }, { immagine_id: 32, ordine: 2, principale: true }],
      unita: [{ uom_id: 10, uom_codice: 'pz', predefinita: true, passo: 1, ordinabile: true, imponibile: 1 }],
    }))
    negozio.caricaCarrello()
    const w = monta(ArticoloScheda, { articoloId: 'a' }, stubs)
    await flushPromises()
    const grande = () => w.find('.scheda-articolo__immagine img')
    expect(grande().attributes('src')).toBe('blob:32-intera')
    expect(grande().attributes('alt')).toBe('Valvola')
    const miniature = w.findAll('.scheda-articolo__miniature button')
    expect(miniature.map((m) => m.attributes('aria-pressed'))).toEqual(['false', 'true'])
    expect(miniature[0].find('img').attributes('src')).toBe('blob:31-miniatura')
    await miniature[0].trigger('click')
    await flushPromises()
    expect(grande().attributes('src')).toBe('blob:31-intera')
    // Per la fornitura scelta, e mai due volte lo stesso file.
    expect(api.leggiImmagineArticolo.mock.calls.every((c) => c[0] === 7)).toBe(true)
    expect(api.leggiImmagineArticolo).toHaveBeenCalledTimes(4)
  })
})
