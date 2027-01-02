// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: «I miei ordini» per periodo, il PDF dell'ordine, «Le tue forniture».
//
// Indice test:
//   1) il periodo parte dalla prima pagina e va al backend; «Mostra altri» lo tiene
//   1-bis) al ritorno dal dettaglio l'elenco riprende da dov'era: periodo e
//      righe (`useMostraAltre`)
//   2) una risposta partita col periodo di prima non torna a video
//   3) il PDF: spento col suo motivo finche' il dettaglio non dice che c'e'
//   4) le forniture: la consegna abituale scelta torna dal backend; a negozio
//      chiuso non si cambia
//   5) «Inserito da»: sui soli ordini che non vengono dal negozio, in elenco e
//      nel dettaglio, col nome dell'azienda quando la cornice lo offre
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

const api = vi.hoisted(() => ({
  listOrdini: vi.fn(), getOrdine: vi.fn(), scaricaOrdinePdf: vi.fn(), listForniture: vi.fn(),
  scegliConsegnaAbituale: vi.fn(), listIndirizziConsegna: vi.fn(),
}))
vi.mock('../api', () => api)
vi.mock('vue-router', () => ({
  useRoute: () => ({ params: { ordineId: 9 }, meta: {} }), useRouter: () => ({}), onBeforeRouteLeave: vi.fn(),
}))
const download = vi.hoisted(() => vi.fn())
vi.mock('../../../core/composables/useFileDownload', async () => {
  const { ref } = await import('vue')
  return { useFileDownload: () => ({ download, loading: ref(false) }) }
})
vi.mock('../../../core/composables/useNotify', () => ({
  useNotify: () => ({ success: vi.fn(), error: vi.fn(), errorConAzioni: vi.fn(), systemError: vi.fn() }),
}))

const { monta } = await import('../../../../test/montaggio')
const { h, ref } = await import('vue')
const { fornisciAziendaDellArea } = await import('../../aziendaDellArea')
const { default: OrdineInseritoDa } = await import('../components/OrdineInseritoDa.vue')
const { default: FiltroPeriodo } = await import('../../../core/components/FiltroPeriodo.vue')
const { default: FornitureProfilo } = await import('../components/FornitureProfilo.vue')
const { default: SceltaConsegna } = await import('../components/SceltaConsegna.vue')
const { default: OrdineView } = await import('./OrdineView.vue')
const { default: OrdiniView } = await import('./OrdiniView.vue')

const risposta = (data) => ({ data: { data } })
const ordini = (ids, count = ids.length) => risposta({
  count, results: ids.map((id) => ({ ordine_id: id, numero: `ORD-${id}`, data: '2026-12-30', totale_con_iva: 10 })),
})
const stubs = { global: { stubs: { RouterLink: { template: '<a><slot /></a>' }, TornaIndietro: true } } }

describe('area clienti: ordini e forniture', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    Object.values(api).forEach((f) => f.mockReset())
    download.mockReset()
  })

  it('1) il periodo va al backend e riparte dalla prima pagina', async () => {
    api.listOrdini.mockResolvedValueOnce(ordini([1, 2], 3)).mockResolvedValueOnce(ordini([7], 2))
      .mockResolvedValueOnce(ordini([8], 2))
    const w = monta(OrdiniView, {}, stubs)
    await flushPromises()
    expect(api.listOrdini).toHaveBeenLastCalledWith({ data_da: null, data_a: null, limit: 10, offset: 0 })
    expect(w.findAll('.ordine-voce')).toHaveLength(2)

    w.findComponent(FiltroPeriodo).props('periodo').setDa(new Date(2026, 11, 1))
    await flushPromises()
    expect(api.listOrdini).toHaveBeenLastCalledWith({ data_da: '2026-12-01', data_a: null, limit: 10, offset: 0 })
    expect(w.findAll('.ordine-voce').map((v) => v.text())).toEqual([expect.stringContaining('ORD-7')])

    await w.find('button.negozio-btn').trigger('click')
    await flushPromises()
    expect(api.listOrdini).toHaveBeenLastCalledWith({ data_da: '2026-12-01', data_a: null, limit: 10, offset: 1 })
    expect(w.findAll('.ordine-voce')).toHaveLength(2)
  })

  it('1-bis) al ritorno dal dettaglio: il periodo e le righe di prima', async () => {
    history.replaceState({ mostraAltre: { ordini: { righe: 40, filtri: { data_da: '2026-12-01', data_a: null } } } }, '')
    api.listOrdini.mockResolvedValue(ordini([1, 2], 57))
    const w = monta(OrdiniView, {}, stubs)
    await flushPromises()
    history.replaceState(null, '')
    expect(api.listOrdini).toHaveBeenCalledTimes(1)
    expect(api.listOrdini).toHaveBeenLastCalledWith({ data_da: '2026-12-01', data_a: null, limit: 40, offset: 0 })
    expect(w.findComponent(FiltroPeriodo).props('periodo').da.value).toEqual(new Date(2026, 11, 1))
  })

  it('2) la risposta del periodo di prima si butta; senza ordini nel periodo lo dice', async () => {
    let lenta
    api.listOrdini.mockReturnValueOnce(new Promise((r) => { lenta = r })).mockResolvedValueOnce(ordini([]))
    const w = monta(OrdiniView, {}, stubs)
    w.findComponent(FiltroPeriodo).props('periodo').setA(new Date(2026, 0, 31))
    await flushPromises()
    lenta(ordini([1, 2]))
    await flushPromises()
    expect(w.findAll('.ordine-voce')).toHaveLength(0)
    expect(w.text()).toContain('portale.negozio.ordini.vuoto_periodo_titolo')
  })

  it('3) il PDF dell\'ordine', async () => {
    const ordine = {
      ordine_id: 9, numero: 'ORD-9', data: '2026-12-30', righe: [], note: [], riepilogo_iva: [], documento: 'FATTURA',
      pdf_disponibile: false, pdf_motivo_key: 'shop.documenti.pdf_reason.non_disponibile',
    }
    api.getOrdine.mockResolvedValueOnce(risposta(ordine))
    const senza = monta(OrdineView, {}, stubs)
    await flushPromises()
    expect(senza.find('.ordine-pdf button').attributes('disabled')).toBeDefined()
    expect(senza.find('.ordine-pdf').text()).toContain('shop.documenti.pdf_reason.non_disponibile')

    api.getOrdine.mockResolvedValueOnce(risposta({ ...ordine, pdf_disponibile: true, pdf_motivo_key: null }))
    const con = monta(OrdineView, {}, stubs)
    await flushPromises()
    await con.find('.ordine-pdf button').trigger('click')
    expect(download).toHaveBeenCalledTimes(1)
    await download.mock.calls[0][0]()
    expect(api.scaricaOrdinePdf).toHaveBeenCalledWith(9)
  })

  it('4) le forniture e la consegna abituale', async () => {
    const aperta = {
      cliente_id: 7, utility_descrizione: 'Commercio', fornitura_indirizzo: 'Via Roma 1', consegna_origine: null,
      consegna_indirizzo_id: null, consegna_indirizzo: null, consegna_scelta: false, consegna_modificabile: true,
      fatturazione_indirizzo: 'Via Po 9',
    }
    const chiusa = { ...aperta, cliente_id: 8, utility_descrizione: 'Gas', consegna_modificabile: false, fatturazione_indirizzo: null }
    api.listForniture.mockResolvedValue(risposta({ count: 2, results: [aperta, chiusa] }))
    api.listIndirizziConsegna.mockResolvedValue(risposta({ results: [
      { origine: 'SOGGETTO', indirizzo_id: 4, indirizzo: 'Via Verdi 2', tipo_descrizione: 'Consegna', tipo_codice: 'CON' },
    ] }))
    api.scegliConsegnaAbituale.mockResolvedValue(risposta({
      ...aperta, consegna_origine: 'SOGGETTO', consegna_indirizzo_id: 4, consegna_indirizzo: 'Via Verdi 2', consegna_scelta: true,
    }))
    const w = monta(FornitureProfilo, {}, stubs)
    await flushPromises()
    const scelte = w.findAllComponents(SceltaConsegna)
    expect(scelte.map((s) => s.props('modificabile'))).toEqual([true, false])
    // I candidati si chiedono per la sola fornitura che si puo' cambiare.
    expect(api.listIndirizziConsegna.mock.calls).toEqual([[7]])
    expect(w.text()).toContain('portale.profile.forniture.consegna_ferma')
    expect(w.text()).toContain('portale.profile.forniture.fatturazione_assente')

    await scelte[0].find('.consegna__voce').trigger('click')
    await flushPromises()
    expect(api.scegliConsegnaAbituale).toHaveBeenCalledWith(7, { origine: 'SOGGETTO', indirizzo_id: 4 })
    expect(w.findAllComponents(SceltaConsegna)[0].props('consegna')).toEqual({
      origine: 'SOGGETTO', indirizzo_id: 4, indirizzo: 'Via Verdi 2',
    })
  })

  it('5) «Inserito da» sta sui soli ordini che non vengono dal negozio', async () => {
    const SENZA_NOME = 'portale.negozio.ordini.inserito_dall_azienda'
    const canali = ['SHOP', 'ADMIN', 'PORTALE', null, undefined]
    api.listOrdini.mockResolvedValueOnce(risposta({
      count: canali.length,
      results: canali.map((canale_origine, i) => ({
        ordine_id: i + 1, numero: `ORD-${i + 1}`, data: '2026-12-30', totale_con_iva: 10, canale_origine,
      })),
    }))
    const elenco = monta(OrdiniView, {}, stubs)
    await flushPromises()
    // Il canale lo dice il backend: senza, nessun segno (non si deduce).
    expect(elenco.findAll('.ordine-voce').map((v) => v.text().includes(SENZA_NOME)))
      .toEqual([false, true, true, false, false])

    const ordine = {
      ordine_id: 9, numero: 'ORD-9', data: '2026-12-30', righe: [], note: [], riepilogo_iva: [], documento: 'FATTURA',
      pdf_disponibile: true, pdf_motivo_key: null,
    }
    api.getOrdine.mockResolvedValueOnce(risposta({ ...ordine, canale_origine: 'ADMIN' }))
    const scritto = monta(OrdineView, {}, stubs)
    await flushPromises()
    expect(scritto.find('.negozio-testata').text()).toContain(SENZA_NOME)

    api.getOrdine.mockResolvedValueOnce(risposta({ ...ordine, canale_origine: 'SHOP' }))
    const confermato = monta(OrdineView, {}, stubs)
    await flushPromises()
    expect(confermato.findComponent(OrdineInseritoDa).exists()).toBe(true)
    expect(confermato.find('.ordine-inserito-da').exists()).toBe(false)

    // Dentro la cornice dell'area il segno nomina l'azienda da cui si entra.
    const azienda = ref(undefined)
    const Cornice = {
      setup() {
        fornisciAziendaDellArea(azienda)
        return () => h(OrdineInseritoDa, { canale: 'ADMIN' })
      },
    }
    const dentro = monta(Cornice)
    expect(dentro.text()).toBe(SENZA_NOME)
    azienda.value = { nome: 'Rossi Srl', immagine_sha256: null }
    await flushPromises()
    expect(dentro.text()).toBe('portale.negozio.ordini.inserito_da')
  })
})
