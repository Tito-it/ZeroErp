// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Le POST «senza corpo» di `ui-api` partono davvero senza corpo.
//        Si prova il corpo SERIALIZZATO dall'istanza axios vera (adapter
//        finto, niente rete), non l'argomento passato a un mock: `null` con
//        `Content-Type: application/json` diventava la stringa `"null"`, che
//        il BE rifiuta con 400 `E_VALIDATION_INPUT` (2026-12-12, «Ignora»
//        del banner preset aggiornato rotto su liste e dashboard).
//
// Indice test:
//   1) «Ignora» lista e dashboard: nessun corpo, Idempotency-Key presente
//   2) config della lista: l'emittente esplicito col suo nome, il padre senza
//      emittente come segnale (`padre_senza_emittente=1`), l'assenza come niente
// ------------------------------------------------------------

import { describe, it, expect, beforeEach, afterEach } from 'vitest'
import api from '../api'
import { ignorePresetUpdate, ignoreDashboardPresetUpdate, getListaConfig } from './ui-api'
import { PADRE_SENZA_EMITTENTE } from '../composables/useListaStoreCore'

describe('ui-api, POST senza corpo', () => {
  let adapterOriginale
  let inviate

  beforeEach(() => {
    inviate = []
    adapterOriginale = api.defaults.adapter
    api.defaults.adapter = async (config) => {
      inviate.push(config)
      return { data: { data: {} }, status: 200, statusText: 'OK', headers: {}, config }
    }
  })

  afterEach(() => { api.defaults.adapter = adapterOriginale })

  it('1) «Ignora» lista e dashboard: nessun corpo, Idempotency-Key presente', async () => {
    await ignorePresetUpdate('anagrafiche.soggetti')
    await ignoreDashboardPresetUpdate('home')

    expect(inviate.map((c) => c.url)).toEqual([
      '/ui/liste/anagrafiche.soggetti/preferenza/ignore-preset-update/',
      '/ui/dashboard/home/preferenza/ignore-preset-update/',
    ])
    for (const c of inviate) {
      expect(c.data).toBeUndefined()
      expect(c.headers['Idempotency-Key']).toBeTruthy()
    }
  })

  // ⭐ Il simbolo non va mai sul filo: diventa il segnale del padre senza
  //    emittente, e il backend non chiede una scelta (2026-12-14).
  it('2) config: emittente esplicito, padre senza emittente, assenza', async () => {
    await getListaConfig('a.b', { emittenteEsplicito: 4 })
    await getListaConfig('a.b', { emittenteEsplicito: PADRE_SENZA_EMITTENTE })
    await getListaConfig('a.b', { emittenteEsplicito: '' })

    expect(inviate.map((c) => c.params)).toEqual([
      { emittente_esplicito: 4 },
      { padre_senza_emittente: 1 },
      {},
    ])
  })
})
