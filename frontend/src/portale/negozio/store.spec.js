// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: lo stato del negozio: quale fornitura, le scritture in fila, che cosa
//        parte con la conferma e che cosa succede quando si ferma.
//
// Indice test:
//   1) una fornitura sola si sceglie da se'; con piu' d'una no, salvo quella
//      gia' scelta in questa scheda del browser
//   2) due «+» veloci: la seconda scrittura parte dalla quantita' della prima
//   3) dal catalogo un articolo gia' nel carrello resta nella sua unita'
//   3-bis) senza un carrello letto non si scrive: prima si legge, e se non
//      arriva non parte niente
//   4) la risposta di una fornitura lasciata si butta
//   5) la conferma manda versione e totale a video, e svuota il carrello
//   6) prezzo cambiato: si rilegge, si dice il prezzo di prima, non si riprova
//   7) l'uscita dimentica tutto
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

const api = vi.hoisted(() => ({
  listClientiNegozio: vi.fn(), getCarrello: vi.fn(), mettiNelCarrello: vi.fn(),
  scegliConsegna: vi.fn(), chiediPrezzo: vi.fn(), confermaCarrello: vi.fn(),
}))
vi.mock('./api', () => api)
vi.mock('../../core/composables/useNotify', () => ({
  useNotify: () => ({ success: vi.fn(), error: vi.fn(), errorConAzioni: vi.fn(), systemError: vi.fn() }),
}))

const { useNegozioStore } = await import('./store')

const risposta = (data) => ({ data: { data } })
const errore = (code) => Object.assign(new Error(code), {
  response: { status: 409, data: { error: { code, message: `messaggio ${code}`, hint: 'rileggi' } } },
})
const riga = (extra = {}) => ({
  riga_id: 1, articolo_id: 'a', uom_id: 10, quantita: 2, stato: 'PRONTA', imponibile: 8.9, prezzo_con_iva: 10.858, ...extra,
})
const carrello = (righe, extra = {}) => ({ carrello_id: 5, versione: 3, righe, totale_con_iva: 21.72, ...extra })
const forniture = (...id) => risposta({ results: id.map((cliente_id) => ({ cliente_id, righe_carrello: 4 })) })

async function pronto(contenuto) {
  api.listClientiNegozio.mockResolvedValue(forniture(7))
  api.getCarrello.mockResolvedValue(risposta(contenuto))
  const store = useNegozioStore()
  await store.caricaClienti()
  await store.caricaCarrello()
  return store
}

describe('negozio: lo store', () => {
  beforeEach(() => {
    sessionStorage.clear()
    setActivePinia(createPinia())
    Object.values(api).forEach((f) => f.mockReset())
  })

  it('1) la fornitura', async () => {
    const sola = await pronto(carrello([]))
    expect(sola.clienteId).toBe(7)

    setActivePinia(createPinia())
    sessionStorage.clear()
    api.listClientiNegozio.mockResolvedValue(forniture(7, 8))
    const due = useNegozioStore()
    await due.caricaClienti()
    expect(due.cliente).toBe(null)
    due.scegliCliente(8)
    expect(due.numeroRighe).toBe(4)

    setActivePinia(createPinia())
    const ricaricata = useNegozioStore()
    await ricaricata.caricaClienti()
    expect(ricaricata.clienteId).toBe(8)
  })

  it('2) le scritture vanno in fila', async () => {
    const store = await pronto(carrello([riga()]))
    api.mettiNelCarrello.mockImplementation(async (_id, _a, { quantita }) => risposta(carrello([riga({ quantita })])))
    const articolo = { articolo_id: 'a', uom_id: 10 }
    await Promise.all([store.aggiungiUno(articolo), store.aggiungiUno(articolo)])
    expect(api.mettiNelCarrello.mock.calls.map((c) => c[2].quantita)).toEqual([3, 4])
    expect(store.righe[0].quantita).toBe(4)
    expect(store.inScrittura).toBe(false)
  })

  it('3) l\'unita\' resta quella della riga', async () => {
    const store = await pronto(carrello([riga({ uom_id: 99 })]))
    api.mettiNelCarrello.mockResolvedValue(risposta(carrello([riga()])))
    await store.aggiungiUno({ articolo_id: 'a', uom_id: 10 })
    await store.aggiungiUno({ articolo_id: 'nuovo', uom_id: 10 })
    expect(api.mettiNelCarrello.mock.calls.map((c) => c[2])).toEqual([
      { quantita: 3, uom_id: 99 }, { quantita: 1, uom_id: 10 },
    ])
  })

  it('3-ter) il «+» si muove del passo dell\'unita\': quello della riga, o quello del catalogo', async () => {
    const store = await pronto(carrello([riga({ quantita: 0.2, passo: '0.1' })]))
    api.mettiNelCarrello.mockResolvedValue(risposta(carrello([riga()])))
    await store.aggiungiUno({ articolo_id: 'a', uom_id: 10, passo: '5' })
    await store.aggiungiUno({ articolo_id: 'nuovo', uom_id: 10, passo: '5' })
    await store.aggiungiUno({ articolo_id: 'altro', uom_id: 10, passo: null })
    expect(api.mettiNelCarrello.mock.calls.map((c) => c[2].quantita)).toEqual([0.3, 5, 1])
  })

  it('3-bis) un carrello che non si e\' letto si legge prima di scrivere', async () => {
    api.listClientiNegozio.mockResolvedValue(forniture(7))
    api.getCarrello.mockRejectedValue(errore('E_X'))
    api.mettiNelCarrello.mockResolvedValue(risposta(carrello([riga({ quantita: 3 })])))
    const store = useNegozioStore()
    await store.caricaClienti()
    await store.caricaCarrello()
    expect(await store.aggiungiUno({ articolo_id: 'a', uom_id: 10 })).toBe(false)
    expect(api.mettiNelCarrello).not.toHaveBeenCalled()
    api.getCarrello.mockResolvedValue(risposta(carrello([riga()])))
    expect(await store.aggiungiUno({ articolo_id: 'a', uom_id: 10 })).toBe(true)
    expect(api.mettiNelCarrello.mock.calls[0][2]).toEqual({ quantita: 3, uom_id: 10 })
  })

  it('4) una risposta in ritardo non cambia il carrello di un\'altra fornitura', async () => {
    const store = await pronto(carrello([riga()]))
    let arriva
    api.mettiNelCarrello.mockReturnValue(new Promise((r) => { arriva = r }))
    const scritta = store.metti('a', 9, 10)
    await flushPromises()
    store.scegliCliente(8)
    arriva(risposta(carrello([riga({ quantita: 9 })])))
    expect(await scritta).toBe(false)
    expect(store.carrello).toBe(null)
  })

  it('5) la conferma manda cio\' che e\' a video', async () => {
    const store = await pronto(carrello([riga()]))
    api.confermaCarrello.mockResolvedValue(risposta({ ordine_id: 12 }))
    api.getCarrello.mockResolvedValue(risposta({ carrello_id: null, righe: [] }))
    expect(await store.conferma()).toEqual({ ordine_id: 12 })
    expect(api.confermaCarrello).toHaveBeenCalledWith(7, { carrello_id: 5, versione: 3, totale_visto: 21.72 })
    expect(store.numeroRighe).toBe(0)
  })

  it('6) un prezzo cambiato torna al cliente', async () => {
    const store = await pronto(carrello([riga(), riga({ riga_id: 2, articolo_id: 'b' })]))
    api.confermaCarrello.mockRejectedValue(errore('E_SHOP_TOTALE_CAMBIATO'))
    api.getCarrello.mockResolvedValue(risposta(carrello([
      riga({ imponibile: 9.2, prezzo_con_iva: 11.224 }), riga({ riga_id: 2, articolo_id: 'b' }),
    ], { totale_con_iva: 22.4 })))
    expect(await store.conferma()).toBe(null)
    expect(api.confermaCarrello).toHaveBeenCalledTimes(1)
    expect(store.prezziDiPrima).toEqual({ 1: { imponibile: 8.9, prezzo_con_iva: 10.858 } })
    expect(store.rifiuto).toMatchObject({ codice: 'E_SHOP_TOTALE_CAMBIATO', soluzione: 'rileggi' })
    expect(store.carrello.totale_con_iva).toBe(22.4)

    // Una scrittura riuscita chiude l'avviso.
    api.mettiNelCarrello.mockResolvedValue(risposta(carrello([riga()])))
    await store.metti('a', 1, 10)
    expect(store.rifiuto).toBe(null)
  })

  it('7) l\'uscita dimentica tutto', async () => {
    const store = await pronto(carrello([riga()]))
    store.clearUserState()
    expect([store.clienti, store.clienteId, store.carrello]).toEqual([null, null, null])
    expect(sessionStorage.length).toBe(0)
  })
})
