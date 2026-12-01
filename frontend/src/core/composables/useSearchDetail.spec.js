// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Le righe di dettaglio della ricerca universale (`useSearchDetail`):
//        l'id dell'entita' che il ramo generico del DB porta fuori dalle righe
//        (`entita_detail.righe[].entita_id`: vettore, PSP) arriva su ciascuna
//        riga, e le righe dei rami propri (cliente, fornitore) restano com'erano.
// Note: ⚠️ La risposta finta ha la FORMA VERA di `script.fn_get_search_detail`
//       (ramo ELSE) con `script.fn_get_entita_ruolo_detail`, presa dal DB il
//       2026-11-30. La prima stesura fingeva `entita_detail.entita_id`, che il
//       DB non scrive: lo spec era verde e il drawer non si apriva mai.
//
// Indice test:
//  1. ramo generico: `entita_id` di `entita_detail.righe` copiato sulle righe
//  2. ramo generico senza entita' o con piu' entita': righe invariate
//  3. ramo proprio: righe invariate, nessun `entita_id`
// ------------------------------------------------------------
import { describe, it, expect, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'

const risposta = { value: null }
vi.mock('../api/ricerca', () => ({ dettaglioRicercaSoggetto: vi.fn() }))
vi.mock('./useApiHandler', () => ({
  useApiHandler: () => ({ execute: async () => risposta.value, loading: { value: false } }),
}))

const { useSearchDetail } = await import('./useSearchDetail')

// La forma del ramo generico, come la scrive il DB.
function rispostaGenerica(righeEntita) {
  return {
    tipo_ruolo: 'VT',
    righe: [{ soggetto_ruolo_id: 7, soggetto_id: 'u', indirizzo: '', comune: '' }],
    entita_detail: { tipo_ruolo: 'VT', righe: righeEntita },
  }
}

describe('useSearchDetail', () => {
  it('ramo generico: entita_id di entita_detail.righe copiato sulle righe', async () => {
    risposta.value = rispostaGenerica([
      { uid: 'x', meta: {}, attivo: true, codice: 'VET-1', entita_id: 42, descrizione: 'd' },
    ])
    const { detailRows } = useSearchDetail({ row: { soggetto_id: 'u', tipo_ruolo_id: 9 } })
    await flushPromises()
    expect(detailRows.value).toEqual([
      { entita_id: 42, soggetto_ruolo_id: 7, soggetto_id: 'u', indirizzo: '', comune: '' },
    ])
  })

  it('ramo generico senza entita\' o con piu\' entita\': righe invariate', async () => {
    for (const righeEntita of [[], [{ entita_id: 1 }, { entita_id: 2 }]]) {
      risposta.value = rispostaGenerica(righeEntita)
      const { detailRows } = useSearchDetail({ row: { soggetto_id: 'u', tipo_ruolo_id: 9 } })
      await flushPromises()
      expect(detailRows.value).toEqual(risposta.value.righe)
    }
  })

  it('ramo proprio: righe invariate', async () => {
    risposta.value = { tipo_ruolo: 'FO', righe: [{ fornitore_id: 3, codice: 'F-3' }] }
    const { detailRows } = useSearchDetail({ row: { soggetto_id: 'u', tipo_ruolo_id: 2 } })
    await flushPromises()
    expect(detailRows.value).toEqual([{ fornitore_id: 3, codice: 'F-3' }])
  })
})
