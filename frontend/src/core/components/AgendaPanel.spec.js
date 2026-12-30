// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il contenuto dell'agenda: avvisi, settimana, giorno scelto, vista del
//        reparto, e i gesti sulle richieste all'amministratore che ci stanno
//        dentro. Lo store e' quello vero; si finge la sola API.
//
// Indice test:
//  1) gli avvisi vengono dai conteggi; in testa scadute, sotto le voci di oggi
//  2) il click apre la pratica, sul passo se la voce ne ha uno
//  3) la vista del reparto si offre solo a chi puo', e dice di chi e' la voce
//  4) una lettura fallita si dice, tiene l'elenco e non diventa «niente da fare»
//  5) agenda vuota
//  6) «mostra altre» allarga la finestra; il cambio di vista la riporta all'inizio
//  7) le attivita' da prendere: rimando a chi ha una coda, il solo numero agli altri
//  8) chi ha chiesto ritira, o segna letta la risposta
//  9) il SUPER_ADMIN lavora una richiesta solo dentro la sua azienda; una sospesa no
// 10) chiuso il dialog della risposta l'elenco si rilegge, anche dopo un rifiuto
// 11) con piu' aziende a video ogni voce dice la sua
// 12) «mostra altre» fallito si puo' riprovare
// 13) una richiesta col passo sospeso si dice sospesa
// 14) un avviso apre la sua fascia, un secondo clic torna al giorno
// 15) il clic su un giorno ne mostra le voci, senza rileggere
// 16) la settimana dopo si legge, e si guarda dal suo lunedi'
// 17) una fascia di cui non si e' letta nessuna voce conta fra le altre
// 18) il calendario si apre sul giorno che si guarda
// 19) un giorno scelto durante una lettura resta, anche se poi una lettura fallisce
// 20) passata la settimana, il giorno scelto non resta fuori da quella a video
// 21) gli eventi del giorno si vedono anche senza lavoro, e non toccano i numeri
// 22) «Nuovo evento» carica il suo dialog e lo apre sul giorno scelto
// ------------------------------------------------------------
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { createPinia, setActivePinia } from 'pinia'
import { flushPromises } from '@vue/test-utils'
import SelectButton from 'primevue/selectbutton'
import { monta } from '../../../test/montaggio'
import AgendaVoce from './AgendaVoce.vue'
import RowActionsMenu from './RowActionsMenu.vue'
import RispostaAmministratoreDialog from './RispostaAmministratoreDialog.vue'
import EventoAgendaDialog from './EventoAgendaDialog.vue'

const getAgenda = vi.hoisted(() => vi.fn())
const getEventiAgenda = vi.hoisted(() => vi.fn())
const richieste = vi.hoisted(() => ({
  ritiraRichiesta: vi.fn(), segnaRispostaLetta: vi.fn(), chiudiRichiesta: vi.fn(),
}))
const push = vi.hoisted(() => vi.fn())
const auth = vi.hoisted(() => ({}))
vi.mock('../api/agenda', () => ({ getAgenda, getEventiAgenda }))
vi.mock('../api/richiesteAmministratore', () => richieste)
vi.mock('../../stores/auth', () => ({ useAuthStore: () => auth }))
vi.mock('../bersaglioGesto', () => ({ azioniDaBersagli: () => [] }))
vi.mock('vue-router', async (originale) => ({ ...await originale(), useRouter: () => ({ push }), useRoute: () => ({ name: 'home' }) }))

const orologio = vi.hoisted(() => ({ oggi: '2026-01-14' }))
vi.mock('../utils/date', async (originale) => ({
  ...await originale(), oggiAziendaleString: () => orologio.oggi,
}))

const Panel = (await import('./AgendaPanel.vue')).default
const { useAgendaStore } = await import('../stores/agenda')
const { useTabEvents } = await import('../composables/useTabEvents')
const { TAB_ENTITIES } = await import('../constants')

const attivita = (extra) => ({
  tipo: 'ATTIVITA', fascia: 'SCADUTA', data_scadenza: '2026-01-11', giorni_mancanti: -3,
  pratica_id: 7, pratica_codice: 'PRA-7', pratica_descrizione: 'Voltura', flusso_id: 70,
  flusso_descrizione: 'Verifica dati', stato_codice_interno: 'DA_ESEGUIRE', stato_descrizione: 'Da eseguire',
  assegnatario: null, reparto: 'Attivazioni', emittente_ragione_sociale: 'Alfa', richiesta: null, ...extra,
})
const richiesta = (tipo, extra) => {
  const riga = {
    pratica_id: 7, pratica_codice: 'PRA-7', emittente_fiscale_id: 1, emittente_ragione_sociale: 'Alfa',
    target_tipo: 'PSP', target_etichetta_key: 'config.tipi_entita.psp', target_chiave: '12',
    stato_pratica: 'APERTA', stato_flusso: 'DA_ESEGUIRE', flusso_id: 70,
    in_carico_risorsa_umana_id: null, data_scadenza: '2099-01-01',
    aperta: true, ritirabile: true, risposta_da_leggere: false, ...extra,
  }
  const fascia = { RICHIESTA_INVIATA: 'IN_ATTESA', RISPOSTA_DA_LEGGERE: 'RISPOSTA' }[tipo] ?? 'OGGI'
  return { tipo, fascia, data_scadenza: '2026-01-14', pratica_id: riga.pratica_id, flusso_id: 70, richiesta: riga }
}
// I conteggi come li da' il database: ogni fascia, anche a zero.
const FASCE = ['RISPOSTA', 'SCADUTA', 'OGGI', 'PRESTO', 'PROSSIMA', 'OLTRE', 'SENZA_DATA', 'IN_ATTESA', 'SOSPESA']
const risposta = (voci, { numeri = {}, ...extra } = {}) => ({ data: { data: {
  vista: 'PERSONALE',
  vista_reparto_disponibile: false,
  conteggi: [...FASCE, ...('DA_PRENDERE' in numeri ? ['DA_PRENDERE'] : [])].map(fascia => ({
    fascia, giorni: fascia === 'PRESTO' ? 5 : null,
    numero: numeri[fascia] ?? voci.filter(v => v.fascia === fascia).length,
  })),
  count: voci.length,
  results: voci,
  ...extra,
} } })

// Le due letture dell'agenda: l'elenco, e la settimana (quella con `dal`).
const SETTIMANA_VUOTA = { data: { data: { count: 0, results: [] } } }
function finge(elenco, settimana = SETTIMANA_VUOTA) {
  getAgenda.mockImplementation(async (params) => (params.dal ? settimana : elenco))
}
const letture = () => getAgenda.mock.calls.map(([p]) => p).filter(p => !p.dal)
const settimane = () => getAgenda.mock.calls.map(([p]) => p).filter(p => p.dal)

async function montaPannello() {
  const w = monta(Panel)
  await useAgendaStore().carica()
  await flushPromises()
  return w
}
const gesti = (w) => w.findAllComponents(RowActionsMenu).map(m => m.props('actions').map(a => a.key))
const pulsante = (w, testo) => w.findAll('button').find(b => b.text().includes(testo))

// Un gesto annuncia che la pratica e' cambiata; chi rilegge e' `AgendaLaterale`,
// che qui non c'e'.
const annunci = vi.fn()
let smetti
afterEach(() => smetti())
beforeEach(() => {
  annunci.mockReset()
  smetti = useTabEvents().onDataChanged(({ entityType, entityId }) => {
    annunci(entityType, entityId)
    useAgendaStore().carica()
  })
  getEventiAgenda.mockReset().mockResolvedValue({ data: { data: { count: 0, results: [] } } })
  orologio.oggi = '2026-01-14'
  setActivePinia(createPinia())
  for (const f of [getAgenda, push, ...Object.values(richieste)]) f.mockReset()
  Object.assign(auth, {
    emittenteAttivo: { emittente_fiscale_id: 1 }, emittenteScritturaId: 1,
    perimetroMultiEmittente: false,
  })
})

describe('AgendaPanel', () => {
  it('1) avvisi dai conteggi, scadute in testa, sotto le voci di oggi', async () => {
    const oggi = attivita({ fascia: 'OGGI', data_scadenza: '2026-01-14', flusso_id: 71, flusso_descrizione: 'Firma' })
    finge(
      risposta([attivita(), oggi], { numeri: { SCADUTA: 30, SOSPESA: 2 }, count: 33 }),
      risposta([oggi]),
    )
    const w = await montaPannello()
    expect(w.find('.agenda-avvisi').text()).toContain('SCADUTA: 30')
    expect(w.find('.agenda-avvisi').text()).toContain('SOSPESA: 2')
    expect(w.find('.agenda-avvisi').text()).not.toContain('PRESTO')
    const sezioni = w.findAll('.agenda-sezione')
    expect(sezioni).toHaveLength(2)
    expect(sezioni[0].text()).toContain('Verifica dati')
    expect(sezioni[0].text()).toContain('core.agenda.in_ritardo')
    expect(sezioni[1].text()).toContain('Firma')
    expect(settimane().at(-1)).toMatchObject({ dal: '2026-01-12', al: '2026-01-18' })
  })

  it('2) il click apre la pratica, sul passo se c’e’', async () => {
    finge(risposta([
      attivita(), attivita({ tipo: 'PRATICA', pratica_id: 8, flusso_id: null, flusso_descrizione: null }),
    ]))
    const w = await montaPannello()
    for (const voce of w.findAllComponents(AgendaVoce)) await voce.find('button').trigger('click')
    expect(push.mock.calls).toEqual([
      [{ name: 'pratiche-gestione', query: { pratica_id: 7, flusso_id: 70 } }],
      [{ name: 'pratiche-gestione', query: { pratica_id: 8 } }],
    ])
  })

  it('3) la vista del reparto', async () => {
    finge(risposta([attivita()]))
    expect((await montaPannello()).findComponent(SelectButton).exists()).toBe(false)

    finge(risposta([attivita()], { vista_reparto_disponibile: true }))
    const w = await montaPannello()
    expect(w.text()).not.toContain('core.agenda.non_assegnata')
    finge(risposta([attivita()], { vista: 'REPARTO', vista_reparto_disponibile: true }))
    w.findComponent(SelectButton).vm.$emit('update:modelValue', 'REPARTO')
    await flushPromises()
    expect(letture().at(-1)).toEqual({ vista: 'REPARTO', limit: 25, offset: 0 })
    expect(w.text()).toContain('core.agenda.non_assegnata')
    expect(w.text()).toContain('Attivazioni')
  })

  it('4) una lettura fallita non e’ «niente da fare»', async () => {
    getAgenda.mockRejectedValue(new Error('rete'))
    const vuoto = await montaPannello()
    expect(vuoto.text()).toContain('core.agenda.errore_lettura')
    expect(vuoto.text()).not.toContain('core.agenda.vuota')

    finge(risposta([attivita()], { vista_reparto_disponibile: true }))
    const w = await montaPannello()
    getAgenda.mockRejectedValue(new Error('rete'))
    w.findComponent(SelectButton).vm.$emit('update:modelValue', 'REPARTO')
    await flushPromises()
    expect(w.text()).toContain('core.agenda.errore_lettura')
    expect(w.text()).toContain('Verifica dati')
    // A video ci sono ancora le voci personali: la scelta torna li'.
    expect(w.findComponent(SelectButton).props('modelValue')).toBe('PERSONALE')
  })

  it('5) agenda vuota', async () => {
    finge(risposta([]))
    expect((await montaPannello()).text()).toContain('core.agenda.vuota')
  })

  it('6) la finestra si allarga, e il cambio di vista la riporta all’inizio', async () => {
    finge(risposta([attivita()], { numeri: { SCADUTA: 60 }, count: 60, vista_reparto_disponibile: true }))
    const w = await montaPannello()
    await pulsante(w, 'core.agenda.mostra_altre').trigger('click')
    await flushPromises()
    expect(letture().at(-1)).toEqual({ vista: 'PERSONALE', limit: 50, offset: 0 })
    w.findComponent(SelectButton).vm.$emit('update:modelValue', 'REPARTO')
    await flushPromises()
    expect(letture().at(-1)).toEqual({ vista: 'REPARTO', limit: 25, offset: 0 })
  })

  it('7) le attivita’ da prendere', async () => {
    finge(risposta([], { numeri: { DA_PRENDERE: 2 } }))
    const w = await montaPannello()
    await pulsante(w, 'core.agenda.da_prendere').trigger('click')
    expect(push).toHaveBeenCalledWith({ name: 'pratiche-home' })
    // Il SUPER_ADMIN su «Tutti gli emittenti»: nessuna azienda, nessuna coda.
    auth.emittenteScritturaId = null
    const senza = await montaPannello()
    expect(pulsante(senza, 'core.agenda.da_prendere')).toBeUndefined()
    expect(senza.find('.agenda-avvisi small').text()).toBe('core.agenda.da_prendere')
  })

  it('8) chi ha chiesto ritira, o segna letta la risposta', async () => {
    finge(risposta([
      richiesta('RISPOSTA_DA_LEGGERE', { pratica_id: 8, aperta: false, ritirabile: false,
        risposta_da_leggere: true, stato_pratica: 'CHIUSA', esito: 'ESEGUITA', risposta: 'Fatto.' }),
      richiesta('RICHIESTA_INVIATA'),
    ]))
    richieste.segnaRispostaLetta.mockResolvedValue({ data: { data: {} } })
    const w = await montaPannello()
    expect(gesti(w)).toEqual([['letta']])
    expect(w.text()).toContain('Fatto.')
    w.findComponent(RowActionsMenu).props('actions')[0].command()
    await flushPromises()
    expect(richieste.segnaRispostaLetta).toHaveBeenCalledWith(8)
    expect(annunci.mock.calls).toEqual([[TAB_ENTITIES.PRATICA, 8]])
    expect(letture()).toHaveLength(2)
  })

  it('9) il SUPER_ADMIN lavora solo dentro l’azienda della richiesta', async () => {
    const voci = risposta([
      richiesta('RICHIESTA_DA_CHIUDERE', { pratica_id: 8, emittente_fiscale_id: 2 }),
      richiesta('RICHIESTA_DA_CHIUDERE'),
      richiesta('RICHIESTA_DA_CHIUDERE', { pratica_id: 9, in_carico_risorsa_umana_id: 3 }),
      richiesta('RICHIESTA_DA_CHIUDERE', { pratica_id: 10, aperta: false, stato_pratica: 'SOSPESA' }),
    ])
    finge(voci, voci)
    expect(gesti(await montaPannello())).toEqual([['passa'], ['prendi', 'rispondi'], ['rispondi'], []])
  })

  it('10) chiuso il dialog l’elenco si rilegge, anche se la risposta e’ stata rifiutata', async () => {
    const voci = risposta([richiesta('RICHIESTA_DA_CHIUDERE')])
    finge(voci, voci)
    const w = await montaPannello()
    w.findComponent(RowActionsMenu).props('actions').find(a => a.key === 'rispondi').command()
    await flushPromises()
    expect(letture()).toHaveLength(1)
    expect(w.findComponent(RispostaAmministratoreDialog).props('visible')).toBe(true)
    // Il backend ha rifiutato, e l'amministratore esce dal dialog.
    w.findComponent(RispostaAmministratoreDialog).vm.$emit('update:visible', false)
    await flushPromises()
    expect(annunci.mock.calls).toEqual([[TAB_ENTITIES.PRATICA, 7]])
    expect(letture()).toHaveLength(2)
  })

  it('11) con piu’ aziende a video ogni voce dice la sua', async () => {
    finge(risposta([attivita()]))
    expect((await montaPannello()).text()).not.toContain('Alfa')
    // «Tutti gli emittenti»: `/me/` manda comunque il blocco, senza un id.
    auth.emittenteAttivo = { emittente_fiscale_id: null, modalita_globale: true }
    auth.perimetroMultiEmittente = true
    expect((await montaPannello()).text()).toContain('Alfa')
  })

  it('12) «mostra altre» fallito si puo’ riprovare', async () => {
    finge(risposta([attivita()], { numeri: { SCADUTA: 300 }, count: 300 }))
    const w = await montaPannello()
    getAgenda.mockRejectedValue(new Error('rete'))
    for (let i = 0; i < 2; i++) {
      await pulsante(w, 'core.agenda.mostra_altre').trigger('click')
      await flushPromises()
      expect(letture().at(-1)).toEqual({ vista: 'PERSONALE', limit: 50, offset: 0 })
    }
  })

  it('13) una richiesta col passo sospeso si dice sospesa', async () => {
    finge(risposta([
      { ...richiesta('RICHIESTA_DA_CHIUDERE', { stato_flusso: 'SOSPESO' }), fascia: 'SOSPESA' },
    ]))
    const w = await montaPannello()
    await w.find('.agenda-avviso').trigger('click')
    await flushPromises()
    const testo = w.find('.agenda-sezione').text()
    expect(testo).toContain('core.richiesta_amministratore.sospesa')
    expect(testo).not.toContain('core.richiesta_amministratore.in_attesa')
  })

  it('14) un avviso apre la sua fascia, un secondo clic torna al giorno', async () => {
    finge(risposta([attivita()], { numeri: { SCADUTA: 1, IN_ATTESA: 1 } }))
    const w = await montaPannello()
    const avviso = () => w.findAll('.agenda-avviso').find(b => b.text().includes('IN_ATTESA'))
    finge(risposta([richiesta('RICHIESTA_INVIATA')], { numeri: { SCADUTA: 1, IN_ATTESA: 1 } }))
    await avviso().trigger('click')
    await flushPromises()
    expect(letture().at(-1)).toEqual({ vista: 'PERSONALE', fascia: 'IN_ATTESA', limit: 25, offset: 0 })
    expect(gesti(w)).toEqual([['ritira']])
    expect(w.find('[data-giorno]').exists()).toBe(false)
    await avviso().trigger('click')
    await flushPromises()
    expect(letture().at(-1)).toEqual({ vista: 'PERSONALE', limit: 25, offset: 0 })
    expect(w.find('[data-giorno]').exists()).toBe(true)
  })

  it('15) il clic su un giorno ne mostra le voci, senza rileggere', async () => {
    const venerdi = attivita({ fascia: 'PRESTO', data_scadenza: '2026-01-16', flusso_descrizione: 'Consegna' })
    finge(risposta([venerdi]), risposta([venerdi]))
    const w = await montaPannello()
    expect(w.find('[data-giorno]').text()).toContain('core.agenda.giorno_vuoto')
    await w.findAll('.agenda-settimana-giorno')[4].trigger('click')
    expect(w.find('[data-giorno]').text()).toContain('Consegna')
    expect(letture()).toHaveLength(1)
  })

  it('16) la settimana dopo si legge, e si guarda dal suo lunedi’', async () => {
    finge(risposta([attivita()]))
    const w = await montaPannello()
    await w.find('[aria-label="core.agenda.settimana_successiva"]').trigger('click')
    await flushPromises()
    expect(settimane().at(-1)).toMatchObject({ dal: '2026-01-19', al: '2026-01-25' })
    expect(useAgendaStore().giorno).toBe('2026-01-19')
    // Fallita la lettura, si torna alla settimana che e' a video.
    getAgenda.mockRejectedValue(new Error('rete'))
    await w.find('[aria-label="core.agenda.settimana_successiva"]').trigger('click')
    await flushPromises()
    expect(useAgendaStore().giorni[0]).toBe('2026-01-19')
  })

  it('17) una fascia di cui non si e’ letta nessuna voce conta fra le altre', async () => {
    finge(risposta([richiesta('RISPOSTA_DA_LEGGERE')], { numeri: { RISPOSTA: 1, SCADUTA: 3 }, count: 4 }))
    expect(pulsante(await montaPannello(), 'core.agenda.mostra_altre')).toBeDefined()
  })

  it('18) il calendario si apre sul giorno che si guarda', async () => {
    finge(risposta([attivita()]))
    const w = await montaPannello()
    await w.findAll('.agenda-settimana-giorno')[4].trigger('click')
    await pulsante(w, 'core.agenda.calendario.apri').trigger('click')
    expect(push).toHaveBeenCalledWith({ name: 'agenda' })
    expect(useAgendaStore().calendario.giorno).toBe('2026-01-16')
  })

  it('19) un giorno scelto durante una lettura resta, anche se poi una fallisce', async () => {
    finge(risposta([attivita()]))
    await montaPannello()
    const store = useAgendaStore()
    // La lettura di sfondo riesce, quella dopo no.
    const riuscita = store.carica()
    store.scegliGiorno('2026-01-16')
    await riuscita
    getAgenda.mockRejectedValue(new Error('rete'))
    await store.carica()
    expect(store.giorno).toBe('2026-01-16')
    // La lettura di sfondo in corso fallisce lei.
    const fallita = store.carica()
    store.scegliGiorno('2026-01-15')
    await fallita
    expect(store.giorno).toBe('2026-01-15')
  })

  it('20) passata la settimana, si guarda un giorno di quella a video', async () => {
    finge(risposta([attivita()]))
    await montaPannello()
    const store = useAgendaStore()
    store.scegliGiorno('2026-01-16')
    orologio.oggi = '2026-01-19'
    await store.carica()
    expect(store.giorni[0]).toBe('2026-01-19')
    expect(store.giorno).toBe('2026-01-19')
    // La settimana scelta e' diventata quella corrente: torna a seguire la data.
    await store.spostaSettimana(1)
    orologio.oggi = '2026-01-26'
    await store.carica()
    orologio.oggi = '2026-02-02'
    await store.carica()
    expect(store.giorni[0]).toBe('2026-02-02')
    expect(store.giorno).toBe('2026-02-02')
  })

  it('21) gli eventi del giorno', async () => {
    finge(risposta([]))
    const evento = {
      evento_uid: 'u1', giorno: '2026-01-13', titolo: 'Fiera', giornata_intera: true,
      giorno_dal: '2026-01-13', giorno_al: '2026-01-14', mio: true, visibilita: 'PERSONALE',
    }
    getEventiAgenda.mockResolvedValue({ data: { data: { count: 1, results: [evento] } } })
    const w = await montaPannello()
    expect(getEventiAgenda).toHaveBeenCalledWith({ vista: 'PERSONALE', dal: '2026-01-12', al: '2026-01-18' })
    // Cominciato ieri, tocca anche oggi.
    expect(w.text()).toContain('Fiera')
    expect(w.text()).not.toContain('core.agenda.vuota')
    expect(w.findAll('.agenda-avviso')).toHaveLength(0)
    expect(w.findAll('.con-evento')).toHaveLength(2)
    useAgendaStore().scegliGiorno('2026-01-15')
    await flushPromises()
    expect(w.text()).not.toContain('Fiera')
    expect(w.text()).toContain('core.agenda.vuota')
  })

  it('22) «Nuovo evento» carica il dialog e lo apre sul giorno scelto', async () => {
    auth.isObjectBlocked = () => false
    finge(risposta([]))
    const w = await montaPannello()
    expect(w.findComponent(EventoAgendaDialog).exists()).toBe(false)
    await w.findAll('button').find(b => b.text() === 'core.agenda.evento.nuovo').trigger('click')
    await vi.waitFor(() => expect(w.findComponent(EventoAgendaDialog).props('visible')).toBe(true))
    expect(w.findComponent(EventoAgendaDialog).props()).toMatchObject({ giorno: orologio.oggi, evento: null })
  })
})
