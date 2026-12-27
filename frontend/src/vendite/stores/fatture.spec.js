// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio del COLLEGAMENTO d'arrivo della lista fatture (giro 5 di
//        brief-fe-content-tab-piu-schede-stessa-pagina, 2026-12-08): sta
//        nello store, torna con gli ultimi filtri della pagina (D8), e il
//        banner lo mostra solo finche' il criterio e' nei filtri.
//
// Indice test eseguiti:
//  1. applicato e rimosso: il collegamento e il filtro vanno insieme
//  2. ⭐ chiusa la scheda col collegamento, la pagina riaperta lo ritrova col
//     suo filtro (il banner torna con la lista ristretta)
//  3. il criterio uscito dai filtri spegne il banner
//  4. un filtro data rimesso: il banner resta, senza «senza limite di data»
//  5. le uscite dal lotto: nascoste e contate di norma, l'interruttore le chiede
//     al backend, non conta come filtro attivo, e un collegamento lo spegne
//  6. tolti i filtri la lista si svuota, e il numero dell'interruttore con lei
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { createApp } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'
import { useTabsStore } from '../../stores/tabs'
import { autoResetPlugin } from '../../core/pinia-plugins/auto-reset'
import { nellaScheda } from '../../core/stores/storeDellaScheda'
import { useFattureStore } from './fatture'
import { listFatture } from '../api/fatture'
import { segnoFiltri } from '../../core/utils/segnoFiltri'

// Tutti gli export che lo store importa: il modulo vero caricherebbe il
// client HTTP.
vi.mock('../api/fatture', () => ({
  listFatture: vi.fn().mockResolvedValue({ data: { results: [], count: 0 } }),
}))

describe('store fatture — il collegamento d\'arrivo', () => {
  let tabs
  beforeEach(() => {
    sessionStorage.clear()
    const pinia = createPinia()
    pinia.use(autoResetPlugin)
    createApp({}).use(pinia)
    setActivePinia(pinia)
    tabs = useTabsStore()
  })

  const apri = () => tabs.openTab({ path: '/vendite/fatture', rotta: 'vendite-fatture', domain: 'vendite' })
  const fattureDi = (scheda) => nellaScheda(scheda.id, () => useFattureStore({ diCasa: true }))

  it('1) applicato e rimosso: il collegamento e il filtro vanno insieme', async () => {
    const store = fattureDi(apri())
    await store.applicaCollegamento({ billingAccountId: 12, etichetta: 'Rossi' })
    expect(store.collegamentoAttivo).toEqual({ billingAccountId: 12, etichetta: 'Rossi' })
    expect(store.filters.billing_account_id).toBe(12)
    // Il pavimento temporale e' tolto: «le SUE fatture», non le recenti.
    expect(store.filters.data_da).toBeNull()
    await store.rimuoviCollegamento()
    expect(store.collegamentoAttivo).toBeNull()
    expect(store.filters.billing_account_id).toBeNull()
    expect(store.filters.data_da).not.toBeNull()
  })

  it('2) ⭐ chiusa la scheda col collegamento, la pagina riaperta lo ritrova col suo filtro', async () => {
    const a = apri()
    await fattureDi(a).applicaCollegamento({ idFiscale: 'RSSMRA80A01H501U' })
    tabs.removeTab(a.id)
    await flushPromises()
    const riaperta = fattureDi(apri())
    expect(riaperta.filters.id_fiscale).toBe('RSSMRA80A01H501U')
    // ⛔ Ricordati i soli filtri, la lista ripartirebbe ristretta al soggetto
    //    col banner spento: l'elenco filtrato che si legge come completo.
    expect(riaperta.collegamentoAttivo).toEqual({ idFiscale: 'RSSMRA80A01H501U' })
  })

  it('3) il criterio uscito dai filtri spegne il banner', async () => {
    const store = fattureDi(apri())
    await store.applicaCollegamento({ billingAccountId: 12, etichetta: 'Rossi' })
    // Un altro cliente scelto dalla toolbar: il banner direbbe il falso.
    store.filters.billing_account_id = 13
    expect(store.collegamentoAttivo).toBeNull()
    expect(store.collegamentoSenzaLimiteData).toBe(false)
  })

  it('4) un filtro data rimesso: il banner resta, ma non dice piu\' «senza limite di data»', async () => {
    const store = fattureDi(apri())
    await store.applicaCollegamento({ idFiscale: 'RSSMRA80A01H501U' })
    expect(store.collegamentoSenzaLimiteData).toBe(true)
    store.filters.data_da = '2026-01-01'
    expect(store.collegamentoAttivo).toEqual({ idFiscale: 'RSSMRA80A01H501U' })
    expect(store.collegamentoSenzaLimiteData).toBe(false)
    store.filters.data_da = null
    store.filters.data_a = '2026-06-30'
    expect(store.collegamentoSenzaLimiteData).toBe(false)
  })

  it('5) le uscite dal lotto: nascoste e contate, mostrate a richiesta', async () => {
    const store = fattureDi(apri())
    const segno = () => segnoFiltri(
      store.filters, store.chiaviFiltro, store.filtriDefault, store.filtriNeutri,
    ).conteggio
    listFatture.mockResolvedValueOnce({
      data: { data: { results: [], count: 0, uscite_dal_lotto_count: 2 } },
    })
    await store.fetchList()
    expect(listFatture.mock.lastCall[0]).not.toHaveProperty('uscite_dal_lotto')
    expect(store.usciteDalLottoCount).toBe(2)
    const spento = segno()

    store.filters.uscite_dal_lotto = true
    await store.fetchList()
    expect(listFatture.mock.lastCall[0].uscite_dal_lotto).toBe(true)
    // L'export parte dagli stessi parametri.
    expect(store.paramsFiltro().uscite_dal_lotto).toBe(true)
    expect(segno()).toBe(spento)

    await store.applicaCollegamento({ billingAccountId: 12, etichetta: 'Rossi' })
    expect(listFatture.mock.lastCall[0]).not.toHaveProperty('uscite_dal_lotto')
  })
  it('6) tolti i filtri la lista si svuota, e il numero con lei', async () => {
    const store = fattureDi(apri())
    listFatture.mockResolvedValueOnce({
      data: { data: { results: [], count: 0, uscite_dal_lotto_count: 2 } },
    })
    await store.fetchList()
    expect(store.usciteDalLottoCount).toBe(2)

    store.filters.data_da = null
    await store.fetchList()
    expect(store.hasSearched).toBe(false)
    expect(store.usciteDalLottoCount).toBe(0)
  })
})
