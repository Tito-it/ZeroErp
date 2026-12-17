// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: le tendine dei canali offrono solo quelli in uso, e dicono l'azienda
//        quando l'elenco ne porta piu' d'una (R-G5-4 di
//        brief-db-revisione-pagamenti).
//
// Indice test:
//  1. si chiedono gli attivi e non ritirati
//  2. una sola azienda: la descrizione e basta; due: la dice l'etichetta
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent } from 'vue'

const listEntiIncasso = vi.fn()
vi.mock('../api/pagamenti', () => ({ listEntiIncasso: (...a) => listEntiIncasso(...a) }))

const { monta } = await import('../../../test/montaggio')
const { useCanaliIncasso } = await import('./useCanaliIncasso')

// Il composable vive nel setup di un componente (toast e i18n dell'app).
function inUnComponente() {
  let esposto
  monta(defineComponent({ setup() { esposto = useCanaliIncasso(); return () => null } }))
  return esposto
}

const canale = (id, azienda) => ({
  id, descrizione: 'Banca', emittente_soggetto_ruolo_id: azienda, emittente_codice: `AZ${azienda}`,
})
const risposta = (...results) => ({ data: { data: { count: results.length, results } } })

describe('useCanaliIncasso', () => {
  beforeEach(() => listEntiIncasso.mockReset())

  it('1. chiede i canali in uso: attivi e non ritirati', async () => {
    listEntiIncasso.mockResolvedValue(risposta(canale(1, 7)))
    const { carica, canali } = inUnComponente()
    await carica()
    expect(listEntiIncasso).toHaveBeenCalledWith(expect.objectContaining({ attivo: true, ritirato: false }))
    expect(canali.value).toHaveLength(1)
  })

  it('2. l\'azienda si dice solo quando sono piu\' d\'una', async () => {
    listEntiIncasso.mockResolvedValueOnce(risposta(canale(1, 7), canale(2, 7)))
    const { carica, canali, etichettaCanale } = inUnComponente()
    await carica()
    expect(canali.value.map(etichettaCanale)).toEqual(['Banca', 'Banca'])
    listEntiIncasso.mockResolvedValueOnce(risposta(canale(1, 7), canale(2, 8)))
    await carica()
    expect(canali.value.map(etichettaCanale)).toEqual(['Banca · AZ7', 'Banca · AZ8'])
  })
})
