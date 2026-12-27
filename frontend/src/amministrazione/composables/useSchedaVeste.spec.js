// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Dove porta una veste della lista «Altri accessi» (`destinazioneVeste`):
//        la scheda del cliente se ce n'e' UNA, del fornitore, altrimenti del
//        soggetto — mai un id scelto a caso fra piu' schede (§7.4).
//
// Indice test:
//   1) un cliente: la sua scheda
//   2) piu' clienti: la scheda del soggetto, che li elenca
//   3) un fornitore: la sua scheda
//   4) fornitore di piu' aziende: la scheda del soggetto
//   5) nessun soggetto: nessuna destinazione
//   6) apriSchedaVeste: la lista con la scheda da aprire (`?open=`), non il
//      solo contesto (D-BE-T13-3, 2026-11-30)
// ------------------------------------------------------------

import { describe, expect, it, vi } from 'vitest'
import { createPinia, setActivePinia } from 'pinia'

const push = vi.fn()
vi.mock('vue-router', () => ({ useRouter: () => ({ push }) }))

const { destinazioneVeste, useSchedaVeste } = await import('./useSchedaVeste')

const SOGGETTO = { soggetto_id: 'u-1', soggetto_ruolo_id: 9, soggetto: 'ACME' }

describe('destinazioneVeste', () => {
  it('un cliente: la sua scheda', () => {
    expect(destinazioneVeste({ ...SOGGETTO, cliente_ids: [5], fornitore_ids: [] }))
      .toEqual({ rotta: 'anagrafiche-clienti', tipoRuolo: 'CL', entitaId: 5 })
  })

  it('piu\' clienti: la scheda del soggetto, che li elenca', () => {
    expect(destinazioneVeste({ ...SOGGETTO, cliente_ids: [5, 6], fornitore_ids: [] }))
      .toEqual({ rotta: 'anagrafiche-soggetti', tipoRuolo: null, entitaId: null })
  })

  it('un fornitore: la sua scheda', () => {
    expect(destinazioneVeste({ ...SOGGETTO, cliente_ids: [], fornitore_ids: [77] }))
      .toEqual({ rotta: 'anagrafiche-fornitori', tipoRuolo: 'FO', entitaId: 77 })
  })

  it('fornitore di piu\' aziende: la scheda del soggetto', () => {
    expect(destinazioneVeste({ ...SOGGETTO, cliente_ids: [], fornitore_ids: [77, 78] }))
      .toEqual({ rotta: 'anagrafiche-soggetti', tipoRuolo: null, entitaId: null })
  })

  it('nessun soggetto: nessuna destinazione', () => {
    expect(destinazioneVeste({ cliente_ids: [] })).toBeNull()
    expect(destinazioneVeste(null)).toBeNull()
  })
})

describe('apriSchedaVeste', () => {
  it('la lista con la scheda da aprire', () => {
    setActivePinia(createPinia())
    const { apriSchedaVeste } = useSchedaVeste()
    apriSchedaVeste({ ...SOGGETTO, cliente_ids: [], fornitore_ids: [77] })
    expect(push).toHaveBeenLastCalledWith({ name: 'anagrafiche-fornitori', query: { open: '77' } })
    apriSchedaVeste({ ...SOGGETTO, cliente_ids: [5, 6], fornitore_ids: [] })
    expect(push).toHaveBeenLastCalledWith({ name: 'anagrafiche-soggetti', query: { open: 'u-1' } })
  })
})
