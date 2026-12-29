// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: l'immagine del soggetto a video: la cache per impronta e il ripiego
//        (`useImmagineSoggetto`, `ImmagineSoggetto`), i gesti
//        (`ImmagineSoggettoModifica`) e il marchio dell'azienda
//        (`EmittenteMarchio`). Finte le sole chiamate.
// Note: misure, due righe e fondo bianco sono CSS: li prova il collaudo.
//
// Indice test:
//   1) senza impronta → il ripiego, nessuna chiamata
//   2) la stessa immagine montata due volte → una chiamata; impronta nuova → un'altra
//   3) non arriva → il ripiego, e chi la monta dopo riprova
//   4) una risposta vecchia non copre quella nuova
//   5) il logout svuota la cache e libera gli object URL
//   6) marchio: logo e nome; compatto solo il logo, col nome come testo dell'immagine
//   7) marchio senza logo: icona e nome; compatto il solo nome
//   8) «Tutti gli emittenti»: icona anche da compatto, nessuna chiamata
//   9) caricare → PUT, impronta nuova, profilo riletto, schede avvisate
//  10) un rifiuto non cambia niente
//  11) togliere chiede conferma, poi DELETE
//  12) spenta → niente gesti, il motivo si legge
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

const leggiImmagine = vi.fn()
const caricaImmagine = vi.fn()
const togliImmagine = vi.fn()
vi.mock('../api/immagini', async (originale) => ({
  ...(await originale()),
  leggiImmagine: (...a) => leggiImmagine(...a),
  caricaImmagine: (...a) => caricaImmagine(...a),
  togliImmagine: (...a) => togliImmagine(...a),
}))
const confirmAction = vi.fn()
vi.mock('../composables/useConfirmAction', () => ({ useConfirmAction: () => ({ confirmAction }) }))

const { monta } = await import('../../../test/montaggio')
const { useAuthStore } = await import('../../stores/auth')
const { resetAllUserScopedStores } = await import('../pinia-plugins/auto-reset')
const { useTabEvents } = await import('../composables/useTabEvents')
const { default: ImmagineSoggetto } = await import('./ImmagineSoggetto.vue')
const { default: ImmagineSoggettoModifica } = await import('./ImmagineSoggettoModifica.vue')
const { default: EmittenteMarchio } = await import('./EmittenteMarchio.vue')

const UUID = '01a2beeb-e965-73aa-a16b-6d74ad952341'
let n = 0
const creaUrl = vi.fn(() => `blob:${++n}`)
const revocaUrl = vi.fn()

beforeEach(async () => {
  setActivePinia(createPinia())
  URL.createObjectURL = creaUrl
  URL.revokeObjectURL = revocaUrl
  // La cache e' di modulo: si svuota quella del test di prima.
  resetAllUserScopedStores()
  await flushPromises()
  vi.clearAllMocks()
  leggiImmagine.mockResolvedValue({ data: new Blob(['x']) })
})

const immagine = (props) => monta(ImmagineSoggetto, { fonte: 'soggetto', id: UUID, ...props }, { slots: { default: 'MR' } })

describe('ImmagineSoggetto', () => {
  it('1) senza impronta → il ripiego, nessuna chiamata', async () => {
    const w = immagine({ impronta: null })
    await flushPromises()
    expect(w.text()).toBe('MR')
    expect(leggiImmagine).not.toHaveBeenCalled()
  })

  it("2) la stessa immagine due volte → una chiamata; impronta nuova → un'altra", async () => {
    const a = immagine({ impronta: 'a' })
    immagine({ impronta: 'a' })
    await flushPromises()
    expect(a.find('img').exists()).toBe(true)
    expect(leggiImmagine).toHaveBeenCalledTimes(1)
    await a.setProps({ impronta: 'b' })
    await flushPromises()
    expect(leggiImmagine).toHaveBeenCalledTimes(2)
  })

  it('3) non arriva → il ripiego, e chi la monta dopo riprova', async () => {
    leggiImmagine.mockRejectedValueOnce(new Error('rete'))
    const w = immagine({ impronta: 'a' })
    await flushPromises()
    expect(w.text()).toBe('MR')
    const dopo = immagine({ impronta: 'a' })
    await flushPromises()
    expect(dopo.find('img').exists()).toBe(true)
  })

  it('4) una risposta vecchia non copre quella nuova', async () => {
    let arrivaVecchia
    leggiImmagine.mockReturnValueOnce(new Promise((r) => { arrivaVecchia = r }))
    const w = immagine({ impronta: 'vecchia' })
    await w.setProps({ impronta: 'nuova' })
    await flushPromises()
    const nuovo = w.find('img').attributes('src')
    arrivaVecchia({ data: new Blob(['v']) })
    await flushPromises()
    expect(w.find('img').attributes('src')).toBe(nuovo)
  })

  it('5) il logout svuota la cache e libera gli object URL', async () => {
    immagine({ impronta: 'a' })
    await flushPromises()
    resetAllUserScopedStores()
    await flushPromises()
    expect(revocaUrl).toHaveBeenCalledTimes(1)
    immagine({ impronta: 'a' })
    await flushPromises()
    expect(leggiImmagine).toHaveBeenCalledTimes(2)
  })
})

describe('EmittenteMarchio', () => {
  const marchio = async (props) => {
    const w = monta(EmittenteMarchio, { nome: 'Rossi Srl', id: 7, impronta: 'a', ...props })
    await flushPromises()
    return w
  }

  it("6) logo e nome; compatto solo il logo, col nome come testo dell'immagine", async () => {
    const largo = await marchio({})
    expect(leggiImmagine).toHaveBeenCalledWith('azienda', 7)
    expect(largo.find('img').attributes('alt')).toBe('')
    expect(largo.text()).toBe('Rossi Srl')
    const compatto = await marchio({ compatto: true })
    expect(compatto.find('img').attributes('alt')).toBe('Rossi Srl')
    expect(compatto.text()).toBe('')
  })

  it('7) senza logo: icona e nome; compatto il solo nome', async () => {
    const largo = await marchio({ impronta: null })
    expect(largo.find('i').exists()).toBe(true)
    expect(largo.text()).toBe('Rossi Srl')
    const compatto = await marchio({ impronta: null, compatto: true })
    expect(compatto.find('i').exists()).toBe(false)
    expect(compatto.text()).toBe('Rossi Srl')
  })

  it('8) «Tutti gli emittenti»: icona anche da compatto, nessuna chiamata', async () => {
    const w = await marchio({ nome: 'Tutti', id: null, impronta: null, compatto: true })
    expect(w.find('i').exists()).toBe(true)
    expect(w.text()).toBe('Tutti')
    expect(leggiImmagine).not.toHaveBeenCalled()
  })
})

describe('ImmagineSoggettoModifica', () => {
  const file = new File(['x'], 'foto.png', { type: 'image/png' })
  let auth
  beforeEach(() => {
    auth = useAuthStore()
    auth.rileggiProfilo = vi.fn().mockResolvedValue(undefined)
  })
  const modifica = (props) =>
    monta(ImmagineSoggettoModifica, { fonte: 'soggetto', id: UUID, soggettoId: UUID, ...props })
  async function scegli(w) {
    const input = w.find('input[type=file]')
    Object.defineProperty(input.element, 'files', { value: [file] })
    await input.trigger('change')
    await flushPromises()
  }

  it('9) caricare → PUT, impronta nuova, profilo riletto, schede avvisate', async () => {
    caricaImmagine.mockResolvedValue({ data: { data: { immagine_sha256: 'b' } } })
    const visti = []
    const smetti = useTabEvents().onDataChanged((e) => visti.push([e.entityType, e.entityId]))
    const w = modifica({ impronta: null })
    expect(w.findAll('button')).toHaveLength(1)
    await scegli(w)
    smetti()
    expect(caricaImmagine).toHaveBeenCalledWith('soggetto', UUID, file)
    expect(w.emitted('cambiata')).toEqual([['b']])
    expect(visti).toEqual([['soggetto', UUID]])
    expect(auth.rileggiProfilo).toHaveBeenCalledTimes(1)
  })

  it('10) un rifiuto non cambia niente', async () => {
    caricaImmagine.mockRejectedValue({ response: { status: 400, data: { error: { code: 'E_X', message: 'no' } } } })
    const w = modifica({ impronta: null })
    await scegli(w)
    expect(w.emitted('cambiata')).toBeUndefined()
    expect(auth.rileggiProfilo).not.toHaveBeenCalled()
  })

  it('11) togliere chiede conferma, poi DELETE', async () => {
    togliImmagine.mockResolvedValue({ data: { data: { immagine_sha256: null } } })
    const w = modifica({ impronta: 'a' })
    await w.findAll('button')[1].trigger('click')
    expect(togliImmagine).not.toHaveBeenCalled()
    confirmAction.mock.calls[0][0].onAccept()
    await flushPromises()
    expect(togliImmagine).toHaveBeenCalledWith('soggetto', UUID)
    expect(w.emitted('cambiata')).toEqual([[null]])
  })

  it('12) spenta → niente gesti, il motivo si legge', () => {
    const w = modifica({ impronta: 'a', disabled: true, motivo: 'riservata' })
    expect(w.findAll('button').every((b) => b.attributes('disabled') !== undefined)).toBe(true)
    expect(w.text()).toContain('riservata')
  })
})
