// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: un evento nell'agenda: che cosa dice e i suoi gesti.
//
// Indice test:
//  1) chi l'ha creato lo cambia; si salta una data solo di una serie
//  2) quello di un collega si legge: di chi e', con quale reparto, senza gesti
//  3) quando: l'orario, la giornata intera, piu' giorni; la mezzanotte non tocca il giorno dopo
//  4) saltata l'ultima data lo si dice, e si annuncia
//  5) si annuncia anche un rifiuto
//  6) il collegato si apre solo se si puo' leggere
// ------------------------------------------------------------
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'
import { monta } from '../../../test/montaggio'
import { eventiDelGiorno, quandoEvento } from '../utils/agenda'
import { impostaFusoAziendale } from '../utils/date'
import RowActionsMenu from './RowActionsMenu.vue'

const api = vi.hoisted(() => ({ saltaDataEventoAgenda: vi.fn(), eliminaEventoAgenda: vi.fn() }))
const push = vi.hoisted(() => vi.fn())
const notify = vi.hoisted(() => ({ success: vi.fn(), error: vi.fn(), warn: vi.fn() }))
vi.mock('../api/agenda', () => api)
vi.mock('../../stores/auth', () => ({ useAuthStore: () => ({}) }))
vi.mock('../composables/useNotify', () => ({ useNotify: () => notify }))
vi.mock('../composables/useConfirmAction', () => ({ useConfirmAction: () => ({
  confirmAction: ({ onAccept }) => onAccept(), confirmDelete: (_nome, onAccept) => onAccept(),
}) }))
vi.mock('../bersaglioGesto', () => ({ azioniDaBersagli: (bersagli) => bersagli.map(b => ({ label: `${b.tipo}:${b.id}`, esegui: () => {} })) }))
vi.mock('vue-router', async (originale) => ({ ...await originale(), useRouter: () => ({ push }) }))
const { default: Voce } = await import('./EventoAgendaVoce.vue')
const { useTabEvents } = await import('../composables/useTabEvents')

const evento = (extra) => ({
  evento_uid: 'u1', giorno: '2027-03-01', titolo: 'Riunione', note: null, giornata_intera: false,
  inizio: '2027-03-01T08:00:00Z', fine: '2027-03-01T09:00:00Z', mio: true, proprietario: 'Rossi',
  visibilita: 'PERSONALE', reparto: null, collegato_tipo: null, collegato_leggibile: null, ripeti_unita: null, ...extra,
})
const annunci = vi.fn()
let smetti
beforeEach(() => {
  impostaFusoAziendale('Europe/Rome')
  for (const f of [annunci, push, ...Object.values(api), ...Object.values(notify)]) f.mockReset()
  smetti = useTabEvents().onDataChanged(({ entityType, entityId }) => annunci(entityType, entityId))
})
afterEach(() => { smetti(); impostaFusoAziendale(null) })

const mostra = (extra) => monta(Voce, { evento: evento(extra) })
const azioni = (w) => (w.findComponent(RowActionsMenu).exists()
  ? w.findComponent(RowActionsMenu).props('actions').filter(a => a.visible !== false) : [])
const chiavi = (w) => azioni(w).map(a => a.key)
async function gesto(w, chiave) {
  await azioni(w).find(a => a.key === chiave).command()
  await flushPromises()
}

describe('EventoAgendaVoce', () => {
  it('1) i gesti di chi l’ha creato', () => {
    expect(chiavi(mostra())).toEqual(['modifica', 'elimina'])
    expect(chiavi(mostra({ ripeti_unita: 'GIORNO' }))).toEqual(['modifica', 'salta', 'elimina'])
  })

  it('2) l’evento di un collega', () => {
    const w = mostra({ mio: false, visibilita: 'REPARTO', reparto: 'Vendite', ripeti_unita: 'GIORNO' })
    expect(chiavi(w)).toEqual([])
    expect(w.text()).toContain('core.agenda.evento.di')
    expect(w.text()).toContain('core.agenda.evento.reparto')
  })

  it('3) quando', () => {
    const t = (k) => k
    expect(quandoEvento(evento(), t)).toBe('09:00 – 10:00')
    const intera = { giornata_intera: true, giorno_dal: '2027-03-01', giorno_al: '2027-03-01' }
    expect(quandoEvento(intera, t)).toBe('core.agenda.evento.giornata_intera')
    expect(quandoEvento({ ...intera, giorno_al: '2027-03-02' }, t)).toBe('01/03/2027 – 02/03/2027')
    // Fino a mezzanotte di Roma: solo il primo giorno.
    const serale = evento({ inizio: '2027-03-01T20:00:00Z', fine: '2027-03-01T23:00:00Z' })
    expect(quandoEvento(serale, t)).toBe('21:00 – 00:00')
    expect(eventiDelGiorno([serale], '2027-03-02')).toEqual([])
    const notturno = evento({ inizio: '2027-03-01T20:00:00Z', fine: '2027-03-02T01:00:00Z' })
    expect(eventiDelGiorno([notturno], '2027-03-02')).toEqual([notturno])
    expect(quandoEvento(notturno, t)).toBe('01/03/2027 21:00 – 02/03/2027 02:00')
  })

  it('4) saltata l’ultima data', async () => {
    api.saltaDataEventoAgenda.mockResolvedValue({ data: { data: { serie_continua: false } } })
    await gesto(mostra({ ripeti_unita: 'GIORNO' }), 'salta')
    expect(api.saltaDataEventoAgenda).toHaveBeenCalledWith('u1', '2027-03-01')
    expect(notify.success).toHaveBeenCalledWith('core.agenda.evento.saltata_ultima')
    expect(annunci).toHaveBeenCalledWith('evento_agenda', 'u1')
  })

  it('5) un rifiuto si annuncia', async () => {
    api.eliminaEventoAgenda.mockRejectedValue({ response: { status: 404, data: { error: { code: 'E_EVENTO_AGENDA_NOT_FOUND', message: 'no' } } } })
    await gesto(mostra(), 'elimina')
    expect(notify.success).not.toHaveBeenCalled()
    expect(annunci).toHaveBeenCalledWith('evento_agenda', 'u1')
  })

  it('6) il collegato', async () => {
    const pratica = { collegato_tipo: 'PRATICA', collegato_id: 7, collegato_codice: 'PRA-7', collegato_leggibile: true }
    const w = mostra(pratica)
    expect(w.text()).toContain('PRA-7')
    await gesto(w, 'apri')
    expect(push).toHaveBeenCalledWith({ name: 'pratiche-gestione', query: { pratica_id: 7 } })
    const nascosto = mostra({ ...pratica, collegato_codice: null, collegato_leggibile: false })
    expect(chiavi(nascosto)).not.toContain('apri')
    expect(nascosto.text()).toContain('core.agenda.evento.collegato_nascosto.PRATICA')
    const cliente = mostra({ collegato_tipo: 'CLIENTE', collegato_leggibile: true, collegato_soggetto_id: 'abc' })
    expect(azioni(cliente)[0].label).toBe('SOGGETTO:abc')
  })
})
