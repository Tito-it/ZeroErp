// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il building block «Mostra altre» dell'area clienti: la lettura a
//        finestre e il ricordo della posizione nella voce di cronologia.
//
// Indice test:
//   1) accoda dopo le righe a video, riparte dalla prima, e scrive il ricordo
//      senza toccare lo stato che il router tiene nella stessa voce
//   2) al ritorno: rimette i filtri, rilegge in una volta le righe di prima e
//      riporta la pagina all'altezza di prima
//   3) un ricordo oltre il tetto del backend si rilegge a finestre
//   4) filtri diversi da quelli del ricordo: si parte dall'inizio, senza altezza
//   5) l'altezza si scrive uscendo, e solo nella voce di questa pagina
//   6) la lettura fallita: da capo svuota, «Mostra altre» tiene le righe
//   7) la risposta partita coi filtri di prima si butta, e non scrive il ricordo
//   8) la pagina ricaricata parte dall'inizio, una volta sola: il ritorno dal
//      dettaglio dopo la ricarica riprende; ricaricato il dettaglio, il ritorno
//      all'elenco riprende
// ------------------------------------------------------------
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'

const uscita = vi.hoisted(() => ({ guardia: null }))
vi.mock('vue-router', () => ({ onBeforeRouteLeave: (f) => { uscita.guardia = f } }))
vi.mock('../core/composables/useNotify', () => ({
  useNotify: () => ({ success: vi.fn(), error: vi.fn(), errorConAzioni: vi.fn(), systemError: vi.fn() }),
}))

const { monta } = await import('../../test/montaggio')
const { reactive } = await import('vue')
const { FINESTRA_MASSIMA, useMostraAltre } = await import('./useMostraAltre')

const risposta = (data) => ({ data: { data } })
// Il backend finto: `quanti` elementi in tutto, serviti a finestre.
const backend = (quanti) => vi.fn(({ limit, offset }) => Promise.resolve(risposta({
  count: quanti,
  results: Array.from({ length: Math.max(0, Math.min(limit, quanti - offset)) }, (_, i) => ({ id: offset + i })),
})))
const finestre = (leggi) => leggi.mock.calls.map(([p]) => [p.limit, p.offset])

function usa(opzioni) {
  let elenco
  monta({ template: '<i />', setup() { elenco = useMostraAltre({ chiave: 'prova', perVolta: 20, ...opzioni }) } })
  return elenco
}
const ricordo = () => history.state?.mostraAltre?.prova

describe('useMostraAltre', () => {
  beforeEach(() => {
    history.replaceState({ current: '/portale/fatture', back: '/portale' }, '')
    window.scrollTo = vi.fn()
  })
  afterEach(() => history.replaceState(null, ''))

  it('1) accoda, riparte, e scrive il ricordo accanto allo stato del router', async () => {
    const leggi = backend(45)
    const filtri = reactive({ filtro: 'TUTTE' })
    const elenco = usa({ leggi, filtri: () => ({ ...filtri }) })
    await elenco.avvia()
    await elenco.carica()
    expect(finestre(leggi)).toEqual([[20, 0], [20, 20]])
    expect(leggi).toHaveBeenLastCalledWith({ filtro: 'TUTTE', limit: 20, offset: 20 })
    expect(elenco.righe.value.map((r) => r.id)).toEqual(Array.from({ length: 40 }, (_, i) => i))
    expect(elenco.totale.value).toBe(45)
    expect(history.state).toEqual({
      current: '/portale/fatture', back: '/portale',
      mostraAltre: { prova: { righe: 40, filtri: { filtro: 'TUTTE' } } },
    })
    filtri.filtro = 'SCADUTE'
    await elenco.ricarica()
    expect(leggi).toHaveBeenLastCalledWith({ filtro: 'SCADUTE', limit: 20, offset: 0 })
    expect(elenco.righe.value).toHaveLength(20)
    expect(ricordo()).toEqual({ righe: 20, filtri: { filtro: 'SCADUTE' } })
  })

  it('2) al ritorno rimette filtri, righe e altezza', async () => {
    history.replaceState({
      current: '/portale/fatture',
      mostraAltre: { prova: { righe: 60, filtri: { filtro: 'SCADUTE', data_da: '2026-12-01' }, altezza: 1480 } },
    }, '')
    const leggi = backend(90)
    const filtri = reactive({ filtro: 'TUTTE', data_da: null })
    const elenco = usa({ leggi, filtri: () => ({ ...filtri }), riprendi: (r) => Object.assign(filtri, r) })
    await elenco.avvia()
    expect(filtri).toEqual({ filtro: 'SCADUTE', data_da: '2026-12-01' })
    expect(leggi).toHaveBeenCalledTimes(1)
    expect(leggi).toHaveBeenLastCalledWith({ filtro: 'SCADUTE', data_da: '2026-12-01', limit: 60, offset: 0 })
    expect(elenco.righe.value).toHaveLength(60)
    expect(window.scrollTo).toHaveBeenCalledWith({ top: 1480 })
    // L'altezza e' servita: un ricaricamento della pagina non ci torna.
    expect(ricordo()).toEqual({ righe: 60, filtri: { filtro: 'SCADUTE', data_da: '2026-12-01' } })
    // «Mostra altre» prosegue da li', alla misura di sempre.
    await elenco.carica()
    expect(leggi).toHaveBeenLastCalledWith(expect.objectContaining({ limit: 20, offset: 60 }))
  })

  it('3) un ricordo oltre il tetto del backend si rilegge a finestre', async () => {
    history.replaceState({ mostraAltre: { prova: { righe: 450, filtri: {} } } }, '')
    const leggi = backend(1000)
    const elenco = usa({ leggi })
    await elenco.avvia()
    expect(finestre(leggi)).toEqual([[FINESTRA_MASSIMA, 0], [FINESTRA_MASSIMA, 200], [50, 400]])
    expect(elenco.righe.value).toHaveLength(450)
    // L'elenco nel frattempo si e' accorciato: ci si ferma alla fine.
    history.replaceState({ mostraAltre: { prova: { righe: 450, filtri: {} } } }, '')
    const corto = backend(230)
    const dopo = usa({ leggi: corto })
    await dopo.avvia()
    expect(finestre(corto)).toEqual([[200, 0], [200, 200]])
    expect(dopo.righe.value).toHaveLength(230)
  })

  it('4) filtri diversi da quelli del ricordo: dall\'inizio, senza altezza', async () => {
    history.replaceState({ mostraAltre: { prova: { righe: 72, filtri: { search: 'tubo' }, altezza: 900 } } }, '')
    const leggi = backend(100)
    // Come il catalogo: i filtri li da' l'indirizzo, e qui e' un altro.
    const elenco = usa({ leggi, filtri: () => ({ search: 'valvola', categoria_id: undefined }) })
    await elenco.avvia()
    expect(finestre(leggi)).toEqual([[20, 0]])
    expect(window.scrollTo).not.toHaveBeenCalled()
    // Un filtro assente (`undefined`) e uno non scritto sono lo stesso filtro.
    history.replaceState({ mostraAltre: { prova: { righe: 72, filtri: { search: 'valvola' } } } }, '')
    const stesso = backend(100)
    await usa({ leggi: stesso, filtri: () => ({ search: 'valvola', categoria_id: undefined }) }).avvia()
    expect(finestre(stesso)).toEqual([[72, 0]])
  })

  it('5) l\'altezza si scrive uscendo, e solo nella voce di questa pagina', async () => {
    const elenco = usa({ leggi: backend(45) })
    // Prima di una lettura riuscita non c'e' niente da ricordare.
    uscita.guardia({}, { fullPath: '/portale/fatture' })
    expect(ricordo()).toBeUndefined()
    await elenco.avvia()
    Object.defineProperty(window, 'scrollY', { value: 640, configurable: true })
    uscita.guardia({}, { fullPath: '/portale/fatture' })
    expect(ricordo()).toEqual({ righe: 20, filtri: {}, altezza: 640 })
    // Con «indietro» il browser e' gia' su un'altra voce: li' non si scrive.
    history.replaceState({ current: '/portale', mostraAltre: { prova: { righe: 20, filtri: {} } } }, '')
    uscita.guardia({}, { fullPath: '/portale/fatture' })
    expect(ricordo().altezza).toBeUndefined()
  })

  it('6) la lettura fallita: da capo svuota, «Mostra altre» tiene le righe', async () => {
    const leggi = backend(45)
    const elenco = usa({ leggi })
    await elenco.avvia()
    leggi.mockRejectedValueOnce(new Error('giu'))
    await elenco.carica()
    expect(elenco.fallito.value).toBe(true)
    expect(elenco.righe.value).toHaveLength(20)
    expect(elenco.totale.value).toBe(45)
    leggi.mockRejectedValueOnce(new Error('giu'))
    await elenco.ricarica()
    expect(elenco.fallito.value).toBe(true)
    expect(elenco.righe.value).toEqual([])
    expect(elenco.totale.value).toBeNull()
    await elenco.ricarica()
    expect(elenco.fallito.value).toBe(false)
    expect(elenco.righe.value).toHaveLength(20)
  })

  it('7) la risposta partita coi filtri di prima si butta', async () => {
    let lenta
    const leggi = vi.fn()
      .mockReturnValueOnce(new Promise((r) => { lenta = r }))
      .mockResolvedValueOnce(risposta({ count: 1, results: [{ id: 'nuova' }] }))
    const filtri = reactive({ filtro: 'TUTTE' })
    const elenco = usa({ leggi, filtri: () => ({ ...filtri }) })
    elenco.avvia()
    filtri.filtro = 'SCADUTE'
    await elenco.ricarica()
    lenta(risposta({ count: 2, results: [{ id: 'vecchia' }, { id: 'vecchia-2' }] }))
    await flushPromises()
    expect(elenco.righe.value).toEqual([{ id: 'nuova' }])
    expect(ricordo()).toEqual({ righe: 1, filtri: { filtro: 'SCADUTE' } })
  })

  it('8) la pagina ricaricata parte dall\'inizio; il ritorno dopo la ricarica riprende', async () => {
    const conRicordo = () => history.replaceState({
      mostraAltre: { prova: { righe: 60, filtri: { filtro: 'SCADUTE' } } },
    }, '')
    // Il modulo appena caricato, come dopo una ricarica del documento.
    const ricaricatoSu = async (indirizzo) => {
      vi.resetModules()
      vi.spyOn(performance, 'getEntriesByType').mockReturnValue([{ type: 'reload', name: indirizzo }])
      const modulo = await import('./useMostraAltre')
      return (opzioni) => {
        let elenco
        monta({ template: '<i />', setup() { elenco = modulo.useMostraAltre({ chiave: 'prova', perVolta: 20, ...opzioni }) } })
        return elenco
      }
    }
    const conFiltri = () => {
      const filtri = reactive({ filtro: 'TUTTE' })
      return { filtri: () => ({ ...filtri }), riprendi: (r) => Object.assign(filtri, r) }
    }

    // Ricaricato l'elenco: le prime righe, coi filtri di partenza.
    let usaNuovo = await ricaricatoSu(location.href)
    conRicordo()
    let leggi = backend(90)
    await usaNuovo({ leggi, ...conFiltri() }).avvia()
    expect(leggi.mock.calls).toEqual([[{ filtro: 'TUTTE', limit: 20, offset: 0 }]])
    // Poi si apre un dettaglio e si torna: e' un ritorno.
    conRicordo()
    leggi = backend(90)
    await usaNuovo({ leggi, ...conFiltri() }).avvia()
    expect(leggi.mock.calls).toEqual([[{ filtro: 'SCADUTE', limit: 60, offset: 0 }]])

    // Ricaricato il dettaglio: il ritorno all'elenco riprende.
    usaNuovo = await ricaricatoSu('http://localhost/portale/fatture/9')
    conRicordo()
    leggi = backend(90)
    await usaNuovo({ leggi, ...conFiltri() }).avvia()
    expect(leggi.mock.calls).toEqual([[{ filtro: 'SCADUTE', limit: 60, offset: 0 }]])
    vi.restoreAllMocks()
  })
})
