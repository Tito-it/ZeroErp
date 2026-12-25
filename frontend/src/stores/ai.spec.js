// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Le proposte di scrittura dell'assistente AI (S-8 di
//        brief-be-fe-db-verifica-sicurezza-2026-12): «Conferma» e «Annulla»
//        portano l'identificativo della proposta che l'utente ha davanti.
//
// Indice test:
//  1. con due proposte, la conferma della prima manda la prima
//  2. la risposta toglie quella proposta e lascia l'altra
//  3. l'annullamento manda il suo identificativo
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { createPinia, setActivePinia } from 'pinia'

vi.mock('../core/api/ai-api', () => ({ queryAI: vi.fn() }))
vi.mock('../core/routerApp', () => ({ routerApp: () => ({ push: vi.fn() }) }))
vi.mock('../core/composables/useApiHandler', async () => {
  const { ref } = await import('vue')
  return { useApiHandler: () => ({ loading: ref(false), execute: async (fn) => await fn() }) }
})

import { queryAI } from '../core/api/ai-api'
import { useAiStore } from './ai'

const risposta = (actions = []) => ({ conversation_id: 'conv', response: 'ok', actions })

describe('ai store — proposte di scrittura', () => {
  let store
  beforeEach(async () => {
    setActivePinia(createPinia())
    queryAI.mockReset()
    store = useAiStore()
    queryAI.mockResolvedValueOnce(risposta([
      { type: 'confirm', label: 'Prima', confirmation_id: 'c1' },
      { type: 'confirm', label: 'Seconda', confirmation_id: 'c2' },
    ]))
    await store.sendMessage('fai due cose')
    queryAI.mockResolvedValue(risposta())
  })

  const aperte = () => store.messages.flatMap(m => m.conferme || []).map(c => c.confirmationId)

  it('1-2. conferma quella premuta, e resta aperta l\'altra', async () => {
    expect(aperte()).toEqual(['c1', 'c2'])
    await store.confirmOperation('c1')
    expect(queryAI).toHaveBeenLastCalledWith('__confirm__', 'conv', 'c1')
    expect(aperte()).toEqual(['c2'])
  })

  it('3. annulla quella premuta', async () => {
    await store.cancelOperation('c2')
    expect(queryAI).toHaveBeenLastCalledWith('__cancel__', 'conv', 'c2')
    expect(aperte()).toEqual(['c1'])
  })
})
