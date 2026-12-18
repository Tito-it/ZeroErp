// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Fissa il contratto del sesso in `useSoggettoForm`
//        (brief-db-sesso-senza-default §6.3, 2026-10-09): QUANDO serve lo dice
//        `sesso_policy` del tipo scelto; il form PROPONE «M» solo per un
//        privato (REQUIRED) e solo in creazione, e ritira la proposta se il
//        tipo cambia. Per la ditta individuale (OPTIONAL) il valore di partenza
//        e' il vuoto; per societa' ed enti (NONE) il sesso non c'e'.
//        Dal 2026-10-10 anche il regime fiscale (brief-db-dati-fiscali-e-
//        societari-del-soggetto, A): cliente PA e split payment si mostrano
//        solo dove la natura li ammette, letti dal lookup.
//        Allo stesso modo i titoli IVA (`titoli_iva_ammessi`).
//        Dal 2026-12-02 la matrice degli indirizzi della natura: si rilegge
//        anche dopo un reset che rimette lo stesso tipo (la sezione indirizzi
//        del soggetto nuovo restava vuota dalla seconda creazione).
// Note: si mocka il lookup dei tipi: qui si prova il form, non l'API.
// ------------------------------------------------------------

import { describe, it, expect, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'

vi.mock('../../core/composables/useLookup', async () => {
  const { ref } = await import('vue')
  const tipi = [
    { id: 1, codice_interno: 'PR', natura_soggetto: 'PF', sesso_policy: 'REQUIRED',
      cliente_pa_ammesso: false, split_payment_ammesso: false, titoli_iva_ammessi: false },
    { id: 2, codice_interno: 'DI', natura_soggetto: 'PF', sesso_policy: 'OPTIONAL',
      cliente_pa_ammesso: false, split_payment_ammesso: false, titoli_iva_ammessi: true },
    { id: 4, codice_interno: 'SP', natura_soggetto: 'PG', sesso_policy: 'NONE',
      cliente_pa_ammesso: false, split_payment_ammesso: true },
    { id: 5, codice_interno: 'ENC', natura_soggetto: 'ENTE', sesso_policy: 'NONE',
      cliente_pa_ammesso: true, split_payment_ammesso: true },
  ]
  return {
    useLookup: () => ({ items: ref(tipi), loading: ref(false), loaded: ref(true), load: async () => {} }),
  }
})

// La matrice degli indirizzi: una riga col tipo letto, per vedere QUALE
// lettura e' arrivata in fondo.
const { lookupTipiIndirizzoNatura } = vi.hoisted(() => ({
  lookupTipiIndirizzoNatura: vi.fn(async (id) => ({
    data: { data: { results: [{ codice_interno: `DA_TIPO_${id}` }] } },
  })),
}))
vi.mock('../../core/apiCore', () => ({
  lookupTipiSoggettoDettaglio: vi.fn(),
  lookupTipiIndirizzoNatura,
}))

// Gli stati (B8): il lookup lo carica il drawer, qui non serve.
vi.mock('../api/anagrafiche', () => ({ lookupStati: vi.fn() }))

const { useSoggettoForm } = await import('./useSoggettoForm')

const PR = 1
const DI = 2
const SP = 4
const ENC = 5

describe('useSoggettoForm — sesso dalla policy della natura', () => {
  it('nasce senza sesso: nessun default', () => {
    const { form } = useSoggettoForm()
    expect(form.sesso).toBe('')
  })

  it('privato in creazione: propone «M», a video, ed e\' obbligatorio', () => {
    const s = useSoggettoForm()
    s.form.tipo_soggetto_dettaglio_id = PR
    expect(s.form.sesso).toBe('M')
    expect([s.showSesso.value, s.requireSesso.value]).toEqual([true, true])
  })

  it('privato in modifica: non propone, e il vuoto blocca il salvataggio', () => {
    const s = useSoggettoForm({ proponiSesso: () => false })
    Object.assign(s.form, { tipo_soggetto_dettaglio_id: PR, cognome: 'Rossi', nome: 'Mario', codice_fiscale: 'X' })
    expect(s.form.sesso).toBe('')
    expect(s.validate()).toContain('sesso')
  })

  it('ditta individuale: nessuna proposta, il vuoto e\' ammesso', () => {
    const s = useSoggettoForm()
    Object.assign(s.form, { tipo_soggetto_dettaglio_id: DI, cognome: 'Rossi', nome: 'Mario', codice_fiscale: 'X' })
    expect(s.form.sesso).toBe('')
    expect([s.showSesso.value, s.requireSesso.value]).toEqual([true, false])
    expect(s.validate()).not.toContain('sesso')
  })

  it('da privato a ditta individuale: la proposta si ritira, una scelta resta', () => {
    const s = useSoggettoForm()
    s.form.tipo_soggetto_dettaglio_id = PR
    s.form.tipo_soggetto_dettaglio_id = DI
    expect(s.form.sesso).toBe('')

    s.form.tipo_soggetto_dettaglio_id = PR
    s.form.sesso = 'F'
    s.form.tipo_soggetto_dettaglio_id = DI
    expect(s.form.sesso).toBe('F')
  })

  it('societa\': il campo non c\'e\' e un sesso scelto prima si toglie', () => {
    const s = useSoggettoForm()
    s.form.tipo_soggetto_dettaglio_id = PR
    s.form.sesso = 'F'
    s.form.tipo_soggetto_dettaglio_id = SP
    expect(s.form.sesso).toBe('')
    expect(s.showSesso.value).toBe(false)
  })

  it('tipo forzato con il lookup gia\' caricato: la proposta arriva subito', () => {
    expect(useSoggettoForm({ tipoForzato: PR }).form.sesso).toBe('M')
    expect(useSoggettoForm({ tipoForzato: PR, proponiSesso: () => false }).form.sesso).toBe('')
  })

  it('reset e stesso tipo di default: la proposta torna', () => {
    const s = useSoggettoForm()
    s.form.tipo_soggetto_dettaglio_id = PR
    s.reset()
    s.form.tipo_soggetto_dettaglio_id = PR
    expect(s.form.sesso).toBe('M')
  })
})

describe('useSoggettoForm — regime fiscale dalla natura', () => {
  it('privato e ditta individuale: nessuno dei due flag', () => {
    const s = useSoggettoForm()
    for (const tipo of [PR, DI]) {
      s.form.tipo_soggetto_dettaglio_id = tipo
      expect([s.showClientePa.value, s.showSplitPayment.value]).toEqual([false, false])
    }
  })

  it('societa\': lo split si, la PA no', () => {
    const s = useSoggettoForm({ tipoForzato: SP })
    expect([s.showClientePa.value, s.showSplitPayment.value]).toEqual([false, true])
  })

  it('ente: tutti e due', () => {
    const s = useSoggettoForm({ tipoForzato: ENC })
    expect([s.showClientePa.value, s.showSplitPayment.value]).toEqual([true, true])
  })

  it('senza tipo: nessuno dei due', () => {
    const s = useSoggettoForm()
    expect([s.showClientePa.value, s.showSplitPayment.value]).toEqual([false, false])
  })
})

describe('useSoggettoForm — titoli IVA dalla natura', () => {
  it.each([[PR, false], [DI, true], [null, false]])('tipo %s: %s', (tipo, atteso) => {
    const f = useSoggettoForm()
    f.form.tipo_soggetto_dettaglio_id = tipo
    expect(f.showTitoliIva.value).toBe(atteso)
  })
})

describe('useSoggettoForm — matrice degli indirizzi della natura', () => {
  it('reset e stesso tipo di default: la matrice si rilegge', async () => {
    const s = useSoggettoForm()
    s.form.tipo_soggetto_dettaglio_id = PR
    await flushPromises()
    expect(s.matriceIndirizzi.value).toEqual([{ codice_interno: 'DA_TIPO_1' }])
    // Come il drawer all'apertura: reset, poi lo stesso tipo di default.
    s.reset()
    s.form.tipo_soggetto_dettaglio_id = PR
    await flushPromises()
    expect(s.matriceIndirizzi.value).toEqual([{ codice_interno: 'DA_TIPO_1' }])
  })

  it('tipo forzato: la matrice si legge alla nascita', async () => {
    const s = useSoggettoForm({ tipoForzato: SP })
    await flushPromises()
    expect(s.matriceIndirizzi.value).toEqual([{ codice_interno: 'DA_TIPO_4' }])
  })

  it('la lettura di un tipo lasciato non sovrascrive quella del tipo scelto dopo', async () => {
    let sbloccaPrima
    lookupTipiIndirizzoNatura.mockImplementationOnce(
      (id) => new Promise((ok) => { sbloccaPrima = () => ok({ data: { data: { results: [{ codice_interno: `DA_TIPO_${id}` }] } } }) }),
    )
    const s = useSoggettoForm()
    s.form.tipo_soggetto_dettaglio_id = PR
    s.form.tipo_soggetto_dettaglio_id = SP
    await flushPromises()
    sbloccaPrima()
    await flushPromises()
    expect(s.matriceIndirizzi.value).toEqual([{ codice_interno: 'DA_TIPO_4' }])
  })

  it('la lettura in volo prima del reset non arriva dopo', async () => {
    let sblocca
    lookupTipiIndirizzoNatura.mockImplementationOnce(
      (id) => new Promise((ok) => { sblocca = () => ok({ data: { data: { results: [{ codice_interno: `DA_TIPO_${id}` }] } } }) }),
    )
    const s = useSoggettoForm()
    s.form.tipo_soggetto_dettaglio_id = PR
    s.reset()
    sblocca()
    await flushPromises()
    expect(s.matriceIndirizzi.value).toEqual([])
  })
})
