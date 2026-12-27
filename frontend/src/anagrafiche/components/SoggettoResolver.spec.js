// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: La ricerca del soggetto nel `SoggettoResolver` giudica ogni soggetto
//        trovato sulla sua natura di DETTAGLIO, contro le nature di dettaglio
//        che il ruolo ammette (dal backend, cioe' dal BB del DB): il privato
//        non si sceglie per un ruolo che non lo ammette, la ditta individuale
//        si' (D-R-32 di brief-db-reseller §6.6.8). Fino al 2026-12-20 il
//        confronto era sulla natura (PF/PG/ENTE), e il privato passava.
// Note: ⚠️ `AppDrawer` e `SoggettoDrawer` sono FINTI (contorni); il
//       componente sotto esame e' quello vero.
//
// Indice test:
//  1. stessa natura PF: il privato e' bloccato col motivo, la ditta no
//  2. il soggetto bloccato non si sceglie, quello ammesso si' e si conferma
//  3. nessuna natura di dettaglio ammessa: ogni soggetto e' bloccato, e
//     «Crea nuovo» e' spento (al form va l'elenco VUOTO, non «nessun filtro»)
//  4. nature ammesse: «Crea nuovo» acceso, al form vanno i loro id
//  5. la ricerca torna PRIMA della config: il giudizio si rifa' all'arrivo
//  6. il soggetto SENZA natura e' spento col suo motivo, che nomina il ruolo
//     (D-R-36), non con «tipo non ammesso»
//  7. senza un ruolo (la pratica) niente si giudica: ogni soggetto si sceglie
//  8. la config non si legge: avviso, soggetti spenti SENZA motivo e «Crea
//     nuovo» spento; «Riprova» la rilegge e il giudizio si rifa'
//  9. «gia' registrato» solo a chi ha QUEL ruolo fra quelli che il backend rende
// 10. montato GIA' aperto (il drawer torna dalla modifica alla creazione): la
//     config si legge e i soggetti si scelgono
// ------------------------------------------------------------
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

const api = vi.hoisted(() => ({
  listSoggetti: vi.fn(), getConfigResolver: vi.fn(), listSoggettoContatti: vi.fn(),
}))
vi.mock('../api/anagrafiche', () => api)
vi.mock('./SoggettoDrawer.vue', () => ({
  default: { name: 'SoggettoDrawer', props: ['tipiAmmessiIds', 'tipoDefaultId'], render: () => null },
}))
vi.mock('../../core/components/AppDrawer.vue', () => ({
  default: defineComponent({
    name: 'AppDrawer',
    props: { visible: Boolean },
    setup: (props, { slots }) => () => (props.visible ? h('div', slots.default?.()) : null),
  }),
}))

const { monta } = await import('../../../test/montaggio')
const { utenteConPermessi } = await import('../../../test/permessi')
const { default: SoggettoResolver } = await import('./SoggettoResolver.vue')

const risposta = (data) => ({ data: { data } })

// Due nature di dettaglio della STESSA natura (persona fisica): il privato e
// la ditta individuale. Gli id sono del test, non del seed.
const PRIVATO = 1
const DITTA = 2
const soggetto = (id, dettaglio) => ({
  id, ragione_sociale_completa: `Soggetto ${id}`, natura_soggetto: 'PF',
  tipo_soggetto_dettaglio_id: dettaglio, ruoli: [],
})

// Scopo: il resolver aperto per il ruolo, con la ricerca gia' fatta.
async function cerca(dettagliAmmessi, results = [soggetto('a', PRIVATO), soggetto('b', DITTA)], tipoRuoloCodice = 'RE') {
  api.getConfigResolver.mockResolvedValue(risposta({
    tipo_ruolo: 'RE',
    nature_ammesse: dettagliAmmessi.length ? ['PF'] : [],
    tipi_soggetto_dettaglio: dettagliAmmessi.map(id => ({ id, natura_soggetto: 'PF' })),
    default_tipo_soggetto_dettaglio_id: null,
    min_search_length: 3,
  }))
  api.listSoggetti.mockResolvedValue(risposta({ results }))
  const w = monta(SoggettoResolver, { visible: false, tipoRuoloCodice })
  await w.setProps({ visible: true })
  await flushPromises()
  await w.find('input').setValue('sogg')
  await vi.advanceTimersByTimeAsync(300)
  await flushPromises()
  return w
}

const creaNuovo = (w) => w.findAll('button').find(b => b.text().includes('resolver.create_new'))
const alForm = (w) => w.findComponent({ name: 'SoggettoDrawer' }).props('tipiAmmessiIds')

const righe = (w) => w.findAll('li.resolver-suggestion').map(li => ({
  bloccato: li.classes('resolver-blocked'),
  scelto: li.classes('resolver-picked'),
  motivo: li.find('.resolver-warning').exists() ? li.find('.resolver-warning').text() : null,
}))

describe('SoggettoResolver — la natura di dettaglio ammessa dal ruolo', () => {
  beforeEach(() => {
    vi.useFakeTimers()
    setActivePinia(createPinia())
    utenteConPermessi({ aree: { anagrafiche: 'TUTTO' } })
    Object.values(api).forEach(f => f.mockReset())
    api.listSoggettoContatti.mockResolvedValue(risposta({ results: [] }))
  })
  afterEach(() => vi.useRealTimers())

  it('stessa natura PF: il privato e\' bloccato col motivo, la ditta individuale no', async () => {
    const w = await cerca([DITTA])
    expect(righe(w)).toEqual([
      { bloccato: true, scelto: false, motivo: 'resolver.natura_blocked' },
      { bloccato: false, scelto: false, motivo: null },
    ])
  })

  it('il bloccato non si sceglie; l\'ammesso si sceglie e si conferma con la sua natura', async () => {
    const w = await cerca([DITTA])
    const li = w.findAll('li.resolver-suggestion')
    await li[0].trigger('click')
    expect(righe(w).map(r => r.scelto)).toEqual([false, false])
    await li[1].trigger('click')
    expect(righe(w).map(r => r.scelto)).toEqual([false, true])
    const conferma = w.findAll('button').find(b => b.text().includes('resolver.confirm_selection'))
    await conferma.trigger('click')
    await flushPromises()
    expect(w.emitted('soggetto-selezionato')[0][0]).toMatchObject({
      id: 'b', tipo_soggetto_dettaglio_id: DITTA,
    })
  })

  it('«gia\' registrato» solo a chi ha quel ruolo fra quelli resi', async () => {
    const w = await cerca([DITTA], [
      { ...soggetto('a', DITTA), ruoli: [{ codice: 'RE', descrizione: 'Reseller' }] },
      { ...soggetto('b', DITTA), ruoli: [{ codice: 'VT', descrizione: 'Vettore' }] },
    ])
    expect(righe(w).map(r => [r.bloccato, r.motivo])).toEqual([
      [false, 'resolver.already_role'], [false, null],
    ])
  })

  it('nessuna natura di dettaglio ammessa: ogni soggetto e\' bloccato, mai «tutti ammessi»', async () => {
    const w = await cerca([])
    expect(righe(w).map(r => r.bloccato)).toEqual([true, true])
    expect(creaNuovo(w).attributes('disabled')).toBeDefined()
    expect(alForm(w)).toEqual([])
  })

  it('nature ammesse: «Crea nuovo» e\' acceso e al form vanno i loro id', async () => {
    const w = await cerca([DITTA])
    expect(creaNuovo(w).attributes('disabled')).toBeUndefined()
    expect(alForm(w)).toEqual([DITTA])
  })

  it('la ricerca torna prima della config: il giudizio si rifa\' quando la config arriva', async () => {
    let arriva
    api.getConfigResolver.mockReturnValue(new Promise((ok) => { arriva = ok }))
    api.listSoggetti.mockResolvedValue(risposta({
      results: [soggetto('a', PRIVATO), soggetto('b', DITTA)],
    }))
    const w = monta(SoggettoResolver, { visible: false, tipoRuoloCodice: 'RE' })
    await w.setProps({ visible: true })
    await w.find('input').setValue('sogg')
    await vi.advanceTimersByTimeAsync(300)
    await flushPromises()
    // Config non ancora arrivata: niente si sceglie, senza un motivo falso.
    expect(righe(w).map(r => r.bloccato)).toEqual([true, true])
    expect(righe(w).map(r => r.motivo)).toEqual([null, null])
    expect(creaNuovo(w).attributes('disabled')).toBeDefined()
    expect(alForm(w)).toBeNull()
    arriva(risposta({
      tipo_ruolo: 'RE', nature_ammesse: ['PF'],
      tipi_soggetto_dettaglio: [{ id: DITTA, natura_soggetto: 'PF' }],
      default_tipo_soggetto_dettaglio_id: null, min_search_length: 3,
    }))
    await flushPromises()
    expect(righe(w).map(r => r.bloccato)).toEqual([true, false])
  })

  it('il soggetto senza natura e\' spento col suo motivo, non con «tipo non ammesso»', async () => {
    const w = await cerca([PRIVATO, DITTA], [soggetto('a', null), soggetto('b', DITTA)])
    expect(righe(w)).toEqual([
      { bloccato: true, scelto: false, motivo: expect.stringContaining('resolver.natura_mancante') },
      { bloccato: false, scelto: false, motivo: null },
    ])
    await w.findAll('li.resolver-suggestion')[0].trigger('click')
    expect(righe(w)[0].scelto).toBe(false)
  })

  it('senza un ruolo niente si giudica: anche il soggetto senza natura si sceglie', async () => {
    const w = await cerca([], [soggetto('a', PRIVATO), soggetto('b', null)], '')
    expect(api.getConfigResolver).not.toHaveBeenCalled()
    expect(righe(w).map(r => r.bloccato)).toEqual([false, false])
    await w.findAll('li.resolver-suggestion')[1].trigger('click')
    expect(righe(w)[1].scelto).toBe(true)
  })

  it('la config non si legge: avviso, nessun motivo falso, e «Riprova» la rilegge', async () => {
    api.getConfigResolver.mockRejectedValueOnce(new Error('rete')).mockResolvedValueOnce(risposta({
      tipo_ruolo: 'RE', nature_ammesse: ['PF'],
      tipi_soggetto_dettaglio: [{ id: DITTA, natura_soggetto: 'PF' }],
      default_tipo_soggetto_dettaglio_id: null, min_search_length: 3,
    }))
    api.listSoggetti.mockResolvedValue(risposta({ results: [soggetto('a', PRIVATO), soggetto('b', DITTA)] }))
    const w = monta(SoggettoResolver, { visible: false, tipoRuoloCodice: 'RE' })
    await w.setProps({ visible: true })
    await flushPromises()
    await w.find('input').setValue('sogg')
    await vi.advanceTimersByTimeAsync(300)
    await flushPromises()
    expect(w.text()).toContain('resolver.config_non_letta')
    expect(righe(w)).toEqual([
      { bloccato: true, scelto: false, motivo: null },
      { bloccato: true, scelto: false, motivo: null },
    ])
    await w.findAll('li.resolver-suggestion')[1].trigger('click')
    expect(righe(w)[1].scelto).toBe(false)
    expect(creaNuovo(w).attributes('disabled')).toBeDefined()

    await w.findAll('button').find(b => b.text().includes('common.retry')).trigger('click')
    await flushPromises()
    expect(w.text()).not.toContain('resolver.config_non_letta')
    expect(righe(w).map(r => r.bloccato)).toEqual([true, false])
    expect(creaNuovo(w).attributes('disabled')).toBeUndefined()
  })

  it('montato gia\' aperto: la config si legge e i soggetti si scelgono', async () => {
    api.getConfigResolver.mockResolvedValue(risposta({
      tipi_soggetto_dettaglio: [{ id: PRIVATO, natura_soggetto: 'PF' }], min_search_length: 3,
    }))
    api.listSoggetti.mockResolvedValue(risposta({ results: [soggetto('a', PRIVATO)] }))
    const w = monta(SoggettoResolver, { visible: true, tipoRuoloCodice: 'CL' })
    await flushPromises()
    await w.find('input').setValue('sogg')
    await vi.advanceTimersByTimeAsync(300)
    await flushPromises()
    expect(api.getConfigResolver).toHaveBeenCalledTimes(1)
    await w.find('li.resolver-suggestion').trigger('click')
    expect(righe(w)).toEqual([{ bloccato: false, scelto: true, motivo: null }])
  })
})
