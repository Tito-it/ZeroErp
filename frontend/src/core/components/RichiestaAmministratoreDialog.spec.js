// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: i due dialog della richiesta all'amministratore: che cosa mandano al
//        backend, e quando si chiudono.
//
// Indice test:
//  1) invia: oggetto del rifiuto, nota e scadenza; poi si chiude
//  2) invia: su un rifiuto resta aperto
//  3) rispondi: parte da ESEGUITA, manda l'esito scelto, si chiude
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'
import { monta } from '../../../test/montaggio'
import { richiestaOggetto } from '../richiestaAmministratore'
import MotivoDialog from './MotivoDialog.vue'

const api = vi.hoisted(() => ({ inviaRichiesta: vi.fn(), chiudiRichiesta: vi.fn() }))
vi.mock('../api/richiesteAmministratore', () => api)

const Richiesta = (await import('./RichiestaAmministratoreDialog.vue')).default
const Risposta = (await import('./RispostaAmministratoreDialog.vue')).default

const OGGETTO = {
  target_tipo: 'PSP', target_chiave: '12', codice_rifiuto: 'E_X', campo: 'attivo',
}

beforeEach(() => {
  Object.values(api).forEach(f => f.mockReset())
  richiestaOggetto.value = OGGETTO
})

describe('RichiestaAmministratoreDialog', () => {
  it('1) manda oggetto e nota, e si chiude', async () => {
    api.inviaRichiesta.mockResolvedValue({ data: { data: { pratica_id: 7, gia_aperta: false } } })
    const w = monta(Richiesta, { visible: true })
    w.findComponent(MotivoDialog).vm.$emit('conferma', 'Mi serve')
    await flushPromises()
    expect(api.inviaRichiesta).toHaveBeenCalledWith({ ...OGGETTO, nota: 'Mi serve', data_scadenza: null })
    expect(w.emitted('update:visible')).toEqual([[false]])
  })

  it('2) su un rifiuto resta aperto', async () => {
    api.inviaRichiesta.mockRejectedValue(new Error('no'))
    const w = monta(Richiesta, { visible: true })
    w.findComponent(MotivoDialog).vm.$emit('conferma', null)
    await flushPromises()
    expect(w.emitted('update:visible')).toBeUndefined()
  })
})

describe('RispostaAmministratoreDialog', () => {
  it('3) manda esito e risposta', async () => {
    api.chiudiRichiesta.mockResolvedValue({ data: { data: { status: 'ok' } } })
    const w = monta(Risposta, { visible: true, richiesta: { pratica_id: 7 } })
    w.findComponent(MotivoDialog).vm.$emit('conferma', 'Fatto.')
    await flushPromises()
    expect(api.chiudiRichiesta).toHaveBeenCalledWith(7, { esito: 'ESEGUITA', risposta: 'Fatto.' })
    expect(w.emitted('update:visible').at(-1)).toEqual([false])
  })
})
