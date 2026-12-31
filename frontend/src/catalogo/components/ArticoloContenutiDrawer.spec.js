// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il sub-drawer delle immagini e dei testi di un articolo. Finte le sole
//        chiamate, la conferma e il guscio `AppDrawer`.
//
// Indice test:
//   1) apre → legge i due elenchi; chiuso non chiama
//   2) sposta → tutti gli id nel nuovo ordine, la principale resta quella
//   3) rendi principale → stesso ordine, principale nuova
//   4) carica → il file, l'elenco dalla risposta, `saved`
//   5) togliere chiede conferma, poi chiama
//   6) un testo: nuovo e corretto; un rifiuto lascia il form aperto
//   7) sola lettura → si guarda e basta
//   1-bis) un elenco che non si legge non dice «nessuna immagine»
//   8) la risposta di un articolo di prima non finisce su quello nuovo
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'
import { ref } from 'vue'

vi.mock('vue-router', () => ({
  useRoute: () => ({ query: {}, fullPath: '/catalogo/articoli' }),
}))
const confirmAction = vi.fn((o) => o.onAccept())
vi.mock('../../core/composables/useConfirmAction', () => ({ useConfirmAction: () => ({ confirmAction }) }))

const api = vi.hoisted(() => Object.fromEntries([
  'listArticoloImmagini', 'leggiArticoloImmagine', 'caricaArticoloImmagine', 'ordinaArticoloImmagini',
  'togliArticoloImmagine', 'listArticoloTesti', 'createArticoloTesto', 'updateArticoloTesto',
  'deleteArticoloTesto',
].map((nome) => [nome, null])))
vi.mock('../api/catalogo', () => Object.fromEntries(
  Object.keys(api).map((nome) => [nome, (...a) => api[nome](...a)]),
))

const { monta } = await import('../../../test/montaggio')
const { READONLY_KEY } = await import('../../core/composables/useReadonlyMode')
const { default: ArticoloContenutiDrawer } = await import('./ArticoloContenutiDrawer.vue')

const A = '00000000-0000-0000-0000-00000000000a'
const B = '00000000-0000-0000-0000-00000000000b'
const elenco = (results) => ({ data: { data: { count: results.length, results } } })
const immagine = (id, principale = false) => ({
  id, principale, ordine: id, file_name: `${id}.png`, file_size_bytes: 1, sha256: `s${id}`,
})
const testo = (id, descrizione, attivo = true) => ({ id, descrizione, ordine: id, attivo })

beforeEach(() => {
  confirmAction.mockClear()
  URL.createObjectURL = () => 'blob:x'
  URL.revokeObjectURL = () => {}
  for (const nome of Object.keys(api)) api[nome] = vi.fn().mockResolvedValue(elenco([]))
  api.leggiArticoloImmagine.mockResolvedValue({ data: new Blob(['x']) })
  api.listArticoloImmagini.mockResolvedValue(elenco([immagine(1, true), immagine(2), immagine(3)]))
  api.listArticoloTesti.mockResolvedValue(elenco([testo(7, 'Primo')]))
})

async function apri(props = {}, { readonly = false } = {}) {
  const w = monta(ArticoloContenutiDrawer, { visible: true, articoloId: A, ...props }, {
    global: {
      provide: { [READONLY_KEY]: ref(readonly) },
      stubs: { AppDrawer: { template: '<div><slot /></div>' } },
    },
  })
  await flushPromises()
  return w
}
const pulsanti = (w, etichetta) => w.findAll('button').filter((b) =>
  b.attributes('aria-label') === etichetta || b.text() === etichetta)

describe('ArticoloContenutiDrawer', () => {
  it('1-bis) un elenco non letto non e\' un elenco vuoto', async () => {
    api.listArticoloImmagini.mockRejectedValue(new Error('giu'))
    api.listArticoloTesti.mockResolvedValue(elenco([]))
    const w = await apri()
    expect(w.text()).not.toContain('catalogo.contenuti.nessuna_immagine')
    expect(w.text()).toContain('catalogo.contenuti.nessun_testo')
  })

  it('1) apre e legge; chiuso non chiama', async () => {
    const w = await apri()
    expect(w.findAll('img')).toHaveLength(3)
    expect(w.text()).toContain('Primo')
    api.listArticoloImmagini.mockClear()
    await apri({ visible: false })
    expect(api.listArticoloImmagini).not.toHaveBeenCalled()
  })

  it('2) sposta: tutti gli id, la principale resta quella', async () => {
    const w = await apri()
    api.ordinaArticoloImmagini.mockResolvedValue(elenco([immagine(2), immagine(1, true), immagine(3)]))
    await pulsanti(w, 'catalogo.contenuti.sposta_dopo')[0].trigger('click')
    await flushPromises()
    expect(api.ordinaArticoloImmagini).toHaveBeenCalledWith(A, { immagine_ids: [2, 1, 3], principale_id: 1 })
    expect(w.findAll('.contenuti-immagine-nome').map((n) => n.text())).toEqual(['2.png', '1.png', '3.png'])
    expect(pulsanti(w, 'catalogo.contenuti.sposta_prima')[0].attributes('disabled')).toBeDefined()
    expect(pulsanti(w, 'catalogo.contenuti.sposta_dopo')[2].attributes('disabled')).toBeDefined()
  })

  it('3) rendi principale: stesso ordine', async () => {
    const w = await apri()
    await pulsanti(w, 'catalogo.contenuti.rendi_principale')[1].trigger('click')
    expect(api.ordinaArticoloImmagini).toHaveBeenCalledWith(A, { immagine_ids: [1, 2, 3], principale_id: 3 })
  })

  it('4) carica', async () => {
    const w = await apri()
    api.caricaArticoloImmagine.mockResolvedValue(elenco([immagine(9, true)]))
    const file = new File(['x'], 'nuova.png')
    const campo = w.find('input[type=file]')
    Object.defineProperty(campo.element, 'files', { value: [file] })
    await campo.trigger('change')
    await flushPromises()
    expect(api.caricaArticoloImmagine).toHaveBeenCalledWith(A, file)
    expect(w.findAll('.contenuti-immagine')).toHaveLength(1)
    expect(w.emitted('saved')).toHaveLength(1)
  })

  it('5) togliere chiede conferma', async () => {
    const w = await apri()
    confirmAction.mockImplementationOnce(() => {})
    await pulsanti(w, 'catalogo.contenuti.togli')[1].trigger('click')
    expect(api.togliArticoloImmagine).not.toHaveBeenCalled()
    await pulsanti(w, 'catalogo.contenuti.togli')[1].trigger('click')
    expect(api.togliArticoloImmagine).toHaveBeenCalledWith(A, 2)
  })

  it('6) un testo: nuovo, corretto, rifiutato', async () => {
    const w = await apri()
    await pulsanti(w, 'catalogo.contenuti.aggiungi_testo')[0].trigger('click')
    expect(w.find('button[type=submit]').attributes('disabled')).toBeDefined()
    await w.find('textarea').setValue('Secondo')
    api.createArticoloTesto.mockResolvedValue(elenco([testo(7, 'Primo'), testo(8, 'Secondo')]))
    await w.find('form').trigger('submit')
    await flushPromises()
    expect(api.createArticoloTesto).toHaveBeenCalledWith(A, { descrizione: 'Secondo', attivo: true })
    expect(w.find('form').exists()).toBe(false)

    await pulsanti(w, 'common.edit')[0].trigger('click')
    expect(w.find('textarea').element.value).toBe('Primo')
    api.updateArticoloTesto.mockRejectedValue(new Error('no'))
    await w.find('form').trigger('submit')
    await flushPromises()
    expect(api.updateArticoloTesto).toHaveBeenCalledWith(A, 7, { descrizione: 'Primo', attivo: true })
    expect(w.find('form').exists()).toBe(true)
  })

  it('7) sola lettura', async () => {
    const w = await apri({}, { readonly: true })
    expect(w.findAll('img')).toHaveLength(3)
    expect(w.findAll('button')).toHaveLength(0)
    expect(w.find('input[type=file]').exists()).toBe(false)
  })

  it("8) la risposta dell'articolo di prima si butta", async () => {
    let arriva
    api.listArticoloImmagini.mockReturnValueOnce(new Promise((r) => { arriva = r }))
    const w = await apri()
    api.listArticoloImmagini.mockResolvedValue(elenco([immagine(5, true)]))
    await w.setProps({ articoloId: B })
    await flushPromises()
    arriva(elenco([immagine(1, true), immagine(2)]))
    await flushPromises()
    expect(w.findAll('.contenuti-immagine-nome').map((n) => n.text())).toEqual(['5.png'])
  })
})
