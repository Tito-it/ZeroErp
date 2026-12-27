// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: l'agenda in home: avvisi, sezioni, vista del reparto, e i gesti sulle
//        richieste all'amministratore che ci stanno dentro.
//
// Indice test:
//  1) gli avvisi vengono dai conteggi, le sezioni dalle voci lette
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
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, KeepAlive } from 'vue'
import { flushPromises } from '@vue/test-utils'
import SelectButton from 'primevue/selectbutton'
import { monta } from '../../../test/montaggio'
import AgendaVoce from './AgendaVoce.vue'
import RowActionsMenu from './RowActionsMenu.vue'
import RispostaAmministratoreDialog from './RispostaAmministratoreDialog.vue'

const getAgenda = vi.hoisted(() => vi.fn())
const richieste = vi.hoisted(() => ({
  ritiraRichiesta: vi.fn(), segnaRispostaLetta: vi.fn(), chiudiRichiesta: vi.fn(),
}))
const push = vi.hoisted(() => vi.fn())
const auth = vi.hoisted(() => ({}))
vi.mock('../api/agenda', () => ({ getAgenda }))
vi.mock('../api/richiesteAmministratore', () => richieste)
vi.mock('../../stores/auth', () => ({ useAuthStore: () => auth }))
vi.mock('../bersaglioGesto', () => ({ azioniDaBersagli: () => [] }))
vi.mock('vue-router', async (originale) => ({ ...await originale(), useRouter: () => ({ push }) }))

const Panel = (await import('./AgendaPanel.vue')).default

const attivita = (extra) => ({
  tipo: 'ATTIVITA', fascia: 'SCADUTA', data_scadenza: '2026-01-10', giorni_mancanti: -3,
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
  return { tipo, fascia, pratica_id: riga.pratica_id, flusso_id: 70, richiesta: riga }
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

// La home vive sotto KeepAlive: senza, `onActivated` non scatta.
async function montaPannello() {
  const w = monta(defineComponent({ render: () => h(KeepAlive, null, { default: () => h(Panel) }) }))
  await flushPromises()
  return w
}
const gesti = (w) => w.findAllComponents(RowActionsMenu).map(m => m.props('actions').map(a => a.key))
const pulsante = (w, testo) => w.findAll('button').find(b => b.text().includes(testo))

beforeEach(() => {
  for (const f of [getAgenda, push, ...Object.values(richieste)]) f.mockReset()
  Object.assign(auth, {
    emittenteAttivo: { emittente_fiscale_id: 1 }, emittenteCorrente: { id: 1 },
    perimetroMultiEmittente: false,
  })
})

describe('AgendaPanel', () => {
  it('1) avvisi dai conteggi, sezioni dalle voci lette', async () => {
    getAgenda.mockResolvedValue(risposta([attivita()], { numeri: { SCADUTA: 30, SOSPESA: 2 }, count: 32 }))
    const w = await montaPannello()
    expect(w.find('.agenda-avvisi').text()).toContain('SCADUTA: 30')
    expect(w.find('.agenda-avvisi').text()).toContain('SOSPESA: 2')
    expect(w.find('.agenda-avvisi').text()).not.toContain('OGGI')
    // Le sospese ci sono, ma non in questa pagina: nessuna sezione vuota.
    expect(w.findAll('.agenda-sezione')).toHaveLength(1)
    expect(w.find('.agenda-sezione').text()).toContain('Verifica dati')
    expect(w.find('.agenda-sezione').text()).toContain('core.agenda.in_ritardo')
  })

  it('2) il click apre la pratica, sul passo se c’e’', async () => {
    getAgenda.mockResolvedValue(risposta([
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
    getAgenda.mockResolvedValue(risposta([attivita()]))
    expect((await montaPannello()).findComponent(SelectButton).exists()).toBe(false)

    getAgenda.mockResolvedValue(risposta([attivita()], { vista_reparto_disponibile: true }))
    const w = await montaPannello()
    expect(w.text()).not.toContain('core.agenda.non_assegnata')
    getAgenda.mockResolvedValue(risposta([attivita()], { vista: 'REPARTO', vista_reparto_disponibile: true }))
    w.findComponent(SelectButton).vm.$emit('update:modelValue', 'REPARTO')
    await flushPromises()
    expect(getAgenda).toHaveBeenLastCalledWith({ vista: 'REPARTO', limit: 25, offset: 0 })
    expect(w.text()).toContain('core.agenda.non_assegnata')
    expect(w.text()).toContain('Attivazioni')
  })

  it('4) una lettura fallita non e’ «niente da fare»', async () => {
    getAgenda.mockRejectedValue(new Error('rete'))
    const vuoto = await montaPannello()
    expect(vuoto.text()).toContain('core.agenda.errore_lettura')
    expect(vuoto.text()).not.toContain('core.agenda.vuota')

    getAgenda.mockResolvedValue(risposta([attivita()], { vista_reparto_disponibile: true }))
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
    getAgenda.mockResolvedValue(risposta([]))
    expect((await montaPannello()).text()).toContain('core.agenda.vuota')
  })

  it('6) la finestra si allarga, e il cambio di vista la riporta all’inizio', async () => {
    getAgenda.mockResolvedValue(risposta([attivita()], { count: 60, vista_reparto_disponibile: true }))
    const w = await montaPannello()
    await pulsante(w, 'core.agenda.mostra_altre').trigger('click')
    await flushPromises()
    expect(getAgenda).toHaveBeenLastCalledWith({ vista: 'PERSONALE', limit: 50, offset: 0 })
    w.findComponent(SelectButton).vm.$emit('update:modelValue', 'REPARTO')
    await flushPromises()
    expect(getAgenda).toHaveBeenLastCalledWith({ vista: 'REPARTO', limit: 25, offset: 0 })
  })

  it('7) le attivita’ da prendere', async () => {
    getAgenda.mockResolvedValue(risposta([], { numeri: { DA_PRENDERE: 2 } }))
    const w = await montaPannello()
    await pulsante(w, 'core.agenda.da_prendere').trigger('click')
    expect(push).toHaveBeenCalledWith({ name: 'pratiche-home' })
    // Il SUPER_ADMIN che ha scelto un'azienda: non ha comunque una coda.
    auth.emittenteCorrente = null
    const senza = await montaPannello()
    expect(pulsante(senza, 'core.agenda.da_prendere')).toBeUndefined()
    expect(senza.find('.agenda-avvisi small').text()).toBe('core.agenda.da_prendere')
  })

  it('8) chi ha chiesto ritira, o segna letta la risposta', async () => {
    getAgenda.mockResolvedValue(risposta([
      richiesta('RISPOSTA_DA_LEGGERE', { pratica_id: 8, aperta: false, ritirabile: false,
        risposta_da_leggere: true, stato_pratica: 'CHIUSA', esito: 'ESEGUITA', risposta: 'Fatto.' }),
      richiesta('RICHIESTA_INVIATA'),
    ]))
    richieste.segnaRispostaLetta.mockResolvedValue({ data: { data: {} } })
    const w = await montaPannello()
    expect(gesti(w)).toEqual([['letta'], ['ritira']])
    expect(w.text()).toContain('Fatto.')
    w.findComponent(RowActionsMenu).props('actions')[0].command()
    await flushPromises()
    expect(richieste.segnaRispostaLetta).toHaveBeenCalledWith(8)
    expect(getAgenda).toHaveBeenCalledTimes(2)
  })

  it('9) il SUPER_ADMIN lavora solo dentro l’azienda della richiesta', async () => {
    getAgenda.mockResolvedValue(risposta([
      richiesta('RICHIESTA_DA_CHIUDERE', { pratica_id: 8, emittente_fiscale_id: 2 }),
      richiesta('RICHIESTA_DA_CHIUDERE'),
      richiesta('RICHIESTA_DA_CHIUDERE', { pratica_id: 9, in_carico_risorsa_umana_id: 3 }),
      richiesta('RICHIESTA_DA_CHIUDERE', { pratica_id: 10, aperta: false, stato_pratica: 'SOSPESA' }),
    ]))
    expect(gesti(await montaPannello())).toEqual([['passa'], ['prendi', 'rispondi'], ['rispondi'], []])
  })

  it('10) chiuso il dialog l’elenco si rilegge, anche se la risposta e’ stata rifiutata', async () => {
    getAgenda.mockResolvedValue(risposta([richiesta('RICHIESTA_DA_CHIUDERE')]))
    const w = await montaPannello()
    w.findComponent(RowActionsMenu).props('actions').find(a => a.key === 'rispondi').command()
    await flushPromises()
    expect(getAgenda).toHaveBeenCalledTimes(1)
    expect(w.findComponent(RispostaAmministratoreDialog).props('visible')).toBe(true)
    // Il backend ha rifiutato, e l'amministratore esce dal dialog.
    w.findComponent(RispostaAmministratoreDialog).vm.$emit('update:visible', false)
    await flushPromises()
    expect(getAgenda).toHaveBeenCalledTimes(2)
  })

  it('11) con piu’ aziende a video ogni voce dice la sua', async () => {
    getAgenda.mockResolvedValue(risposta([attivita()]))
    expect((await montaPannello()).text()).not.toContain('Alfa')
    // «Tutti gli emittenti»: `/me/` manda comunque il blocco, senza un id.
    auth.emittenteAttivo = { emittente_fiscale_id: null, modalita_globale: true }
    auth.perimetroMultiEmittente = true
    expect((await montaPannello()).text()).toContain('Alfa')
  })

  it('12) «mostra altre» fallito si puo’ riprovare', async () => {
    getAgenda.mockResolvedValue(risposta([attivita()], { count: 300 }))
    const w = await montaPannello()
    getAgenda.mockRejectedValue(new Error('rete'))
    for (let i = 0; i < 2; i++) {
      await pulsante(w, 'core.agenda.mostra_altre').trigger('click')
      await flushPromises()
      expect(getAgenda).toHaveBeenLastCalledWith({ vista: 'PERSONALE', limit: 50, offset: 0 })
    }
  })

  it('13) una richiesta col passo sospeso si dice sospesa', async () => {
    getAgenda.mockResolvedValue(risposta([
      { ...richiesta('RICHIESTA_DA_CHIUDERE', { stato_flusso: 'SOSPESO' }), fascia: 'SOSPESA' },
    ]))
    const testo = (await montaPannello()).find('.agenda-sezione').text()
    expect(testo).toContain('core.richiesta_amministratore.sospesa')
    expect(testo).not.toContain('core.richiesta_amministratore.in_attesa')
  })
})
