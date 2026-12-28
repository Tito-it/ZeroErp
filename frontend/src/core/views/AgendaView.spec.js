// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il calendario dell'agenda. Lo store e' quello vero; si finge la sola API.
//
// Indice test:
//  1) la settimana di oggi: i giorni chiesti, le voci nel loro giorno
//  2) il mese e' a settimane intere, tiene tre voci per giorno, le altre aprono il giorno
//  3) un mese dopo il 31 gennaio e' febbraio
//  4) la voce apre la pratica; una richiesta apre il giorno, coi suoi gesti
//  5) oltre il tetto di una lettura si leggono le pagine dopo
//  6) un periodo non letto non e' un periodo vuoto, e si riprova
//  7) una risposta arrivata tardi non copre il periodo nuovo
//  8) la vista del reparto si offre a chi puo', e rilegge
//  9) una pratica cambiata altrove lo rilegge
// 10) gli eventi: nei giorni che toccano, prima delle voci, nello stesso tetto
// 11) il proprio evento si apre nel form, quello di un collega nel suo giorno
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { createPinia, setActivePinia } from 'pinia'
import { flushPromises } from '@vue/test-utils'
import SelectButton from 'primevue/selectbutton'
import { monta } from '../../../test/montaggio'

const getAgenda = vi.hoisted(() => vi.fn())
const getEventiAgenda = vi.hoisted(() => vi.fn())
const push = vi.hoisted(() => vi.fn())
vi.mock('../api/agenda', () => ({ getAgenda, getEventiAgenda }))
vi.mock('../../stores/auth', () => ({ useAuthStore: () => ({ perimetroMultiEmittente: false }) }))
vi.mock('../components/RichiestaAmministratoreVoce.vue', () => ({ default: { template: '<div class="finta-richiesta" />' } }))
vi.mock('vue-router', async (originale) => ({
  ...await originale(), useRouter: () => ({ push }), useRoute: () => ({ name: 'agenda' }),
}))
vi.mock('../utils/date', async (originale) => ({ ...await originale(), oggiAziendaleString: () => '2026-01-14' }))

vi.mock('../components/EventoAgendaDialog.vue', () => ({
  default: { props: ['visible', 'evento', 'giorno'], template: '<div />' },
}))

const { default: EventoAgendaDialog } = await import('../components/EventoAgendaDialog.vue')
const { default: AgendaView } = await import('./AgendaView.vue')
const { useAgendaStore } = await import('../stores/agenda')
const { useTabEvents } = await import('../composables/useTabEvents')
const { TAB_ENTITIES } = await import('../constants')

let progressivo = 0
const voce = (data_scadenza, extra) => ({
  tipo: 'ATTIVITA', fascia: 'PRESTO', data_scadenza, pratica_id: ++progressivo, flusso_id: progressivo,
  flusso_descrizione: `Voce ${progressivo}`, stato_codice_interno: 'DA_ESEGUIRE', stato_descrizione: '', richiesta: null, ...extra,
})
const pagina = (results, extra) => ({ data: { data: {
  vista_reparto_disponibile: false, conteggi: [], count: results.length, results, ...extra,
} } })
const chiesti = () => getAgenda.mock.calls.at(-1)[0]

beforeEach(() => {
  setActivePinia(createPinia())
  progressivo = 0
  push.mockReset()
  getEventiAgenda.mockReset().mockResolvedValue({ data: { data: { count: 0, results: [] } } })
  getAgenda.mockReset().mockResolvedValue(pagina([]))
})
async function montaVista(scelta) {
  if (scelta) useAgendaStore().vaiNelCalendario(scelta)
  const w = monta(AgendaView)
  await flushPromises()
  return w
}
const celle = (w) => w.findAll('.calendario-cella')
const dopo = async (w) => {
  await w.find('[aria-label="core.agenda.calendario.successivo"]').trigger('click')
  await flushPromises()
}

describe('AgendaView', () => {
  it('1) la settimana di oggi', async () => {
    getAgenda.mockResolvedValue(pagina([voce('2026-01-16')]))
    const w = await montaVista()
    expect(chiesti()).toMatchObject({ vista: 'PERSONALE', dal: '2026-01-12', al: '2026-01-18' })
    expect(celle(w)).toHaveLength(7)
    expect(celle(w)[4].text()).toContain('Voce 1')
    expect(celle(w)[3].text()).not.toContain('Voce 1')
  })

  it('2) il mese', async () => {
    getAgenda.mockResolvedValue(pagina(Array.from({ length: 5 }, () => voce('2026-01-20'))))
    const w = await montaVista({ modo: 'MESE' })
    expect(chiesti()).toMatchObject({ dal: '2025-12-29', al: '2026-02-01' })
    expect(celle(w)).toHaveLength(35)
    expect(w.findAll('.calendario-voce')).toHaveLength(3)
    await w.find('.calendario-altre').trigger('click')
    expect(useAgendaStore().calendario).toEqual({ modo: 'GIORNO', giorno: '2026-01-20' })
  })

  it('3) un mese dopo il 31 gennaio e’ febbraio', async () => {
    const w = await montaVista({ modo: 'MESE', giorno: '2026-01-31' })
    await dopo(w)
    expect(useAgendaStore().calendario.giorno).toBe('2026-02-01')
    // Febbraio 2026 comincia di domenica: cinque settimane.
    expect(chiesti()).toMatchObject({ dal: '2026-01-26', al: '2026-03-01' })
  })

  it('4) aprire una voce', async () => {
    getAgenda.mockResolvedValue(pagina([
      voce('2026-01-14'), voce('2026-01-15', { tipo: 'RICHIESTA_DA_CHIUDERE', flusso_descrizione: null, richiesta: {} }),
    ]))
    const w = await montaVista()
    const [attivita, richiesta] = w.findAll('.calendario-voce')
    await attivita.trigger('click')
    expect(push).toHaveBeenCalledWith({ name: 'pratiche-gestione', query: { pratica_id: 1, flusso_id: 1 } })
    expect(richiesta.text()).toBe('core.agenda.tipi.RICHIESTA_DA_CHIUDERE')
    await richiesta.trigger('click')
    await flushPromises()
    expect(push).toHaveBeenCalledTimes(1)
    expect(w.find('.finta-richiesta').exists()).toBe(true)
  })

  it('5) oltre il tetto si leggono le pagine dopo', async () => {
    getAgenda.mockImplementation(async ({ offset }) =>
      pagina([voce(offset ? '2026-01-17' : '2026-01-12')], { count: 2 }))
    const w = await montaVista()
    expect(getAgenda.mock.calls.map(([p]) => p.offset)).toEqual([0, 1])
    expect(celle(w)[5].find('.calendario-voce').exists()).toBe(true)
  })

  it('6) un periodo non letto non e’ un periodo vuoto', async () => {
    const w = await montaVista()
    getAgenda.mockRejectedValue(new Error('rete'))
    await dopo(w)
    expect(w.text()).toContain('core.agenda.errore_lettura')
    expect(celle(w)).toHaveLength(0)
    getAgenda.mockResolvedValue(pagina([]))
    await w.find('.app-msg-riga button').trigger('click')
    await flushPromises()
    expect(celle(w)).toHaveLength(7)
  })

  it('7) una risposta tardiva non copre il periodo nuovo', async () => {
    const w = await montaVista()
    let tardi
    getAgenda.mockImplementationOnce(() => new Promise((r) => { tardi = r }))
    await dopo(w)
    getAgenda.mockResolvedValue(pagina([voce('2026-01-26')]))
    await dopo(w)
    tardi(pagina([]))
    await flushPromises()
    expect(w.findAll('.calendario-voce')).toHaveLength(1)
  })

  it('8) la vista del reparto', async () => {
    expect((await montaVista()).findAllComponents(SelectButton)).toHaveLength(1)
    getAgenda.mockResolvedValue(pagina([], { vista_reparto_disponibile: true }))
    const w = await montaVista()
    w.findAllComponents(SelectButton)[0].vm.$emit('update:modelValue', 'REPARTO')
    await flushPromises()
    expect(chiesti().vista).toBe('REPARTO')
  })

  it('9) una pratica cambiata altrove lo rilegge', async () => {
    await montaVista()
    const prima = getAgenda.mock.calls.length
    useTabEvents().emitDataChanged(TAB_ENTITIES.PRATICA, 1)
    expect(getAgenda.mock.calls.length).toBeGreaterThan(prima)
  })

  const evento = (titolo, extra) => ({
    evento_uid: titolo, giorno: '2026-01-13', titolo, giornata_intera: true, mio: true, visibilita: 'PERSONALE',
    giorno_dal: '2026-01-13', giorno_al: '2026-01-14', ...extra,
  })
  const fingeEventi = (...results) =>
    getEventiAgenda.mockResolvedValue({ data: { data: { count: results.length, results } } })

  it('10) gli eventi nei giorni che toccano', async () => {
    fingeEventi(evento('Fiera'))
    getAgenda.mockResolvedValue(pagina(Array.from({ length: 3 }, () => voce('2026-01-13'))))
    const w = await montaVista({ modo: 'MESE' })
    expect(getEventiAgenda).toHaveBeenCalledWith({ vista: 'PERSONALE', dal: '2025-12-29', al: '2026-02-01' })
    const [primo, secondo] = celle(w).slice(15, 17)
    expect(primo.findAll('.calendario-voce').map(v => v.text())).toEqual(['Fiera', 'Voce 1', 'Voce 2'])
    expect(primo.find('.calendario-altre').exists()).toBe(true)
    expect(secondo.findAll('.calendario-voce').map(v => v.text())).toEqual(['Fiera'])
    expect(w.findAll('.calendario-voce.evento')).toHaveLength(2)
  })

  it('11) aprire un evento', async () => {
    fingeEventi(evento('Mio'), evento('Suo', { mio: false, proprietario: 'Rossi' }))
    const w = await montaVista()
    const dialogo = w.findComponent(EventoAgendaDialog)
    const [mio, suo] = w.findAll('.calendario-voce.evento')
    await mio.trigger('click')
    expect(dialogo.props()).toMatchObject({ visible: true, evento: { titolo: 'Mio' } })
    expect(useAgendaStore().calendario.modo).toBe('SETTIMANA')
    await suo.trigger('click')
    expect(useAgendaStore().calendario).toEqual({ modo: 'GIORNO', giorno: '2026-01-13' })
  })
})
