// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il form di un evento: che cosa parte verso il backend.
//
// Indice test:
//  1) un evento nuovo: dalle 9 del giorno scelto, nell'ora dell'azienda, con ogni campo
//  2) la modifica di una serie parte da `serie_*`, non dall'occorrenza aperta
//  3) un collegamento che non si puo' leggere si rimanda com'e', o si toglie
//  4) spostato l'inizio la durata resta, anche oltre il cambio dell'ora
//  5) una ripetizione a settimane parte dal giorno d'inizio, e lo segue
//  6) a giornata intera partono i giorni e nessun istante
//  7) senza un'azienda non si condivide ne' si collega
//  8) scelto un tipo di collegamento senza una voce non si salva
//  9) un rifiuto accende il campo e lascia aperto il dialog
// 10) un evento a cavallo della notte, reso a giornata intera e spostato, tiene i suoi giorni
// ------------------------------------------------------------
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'
import DatePicker from 'primevue/datepicker'
import SelectButton from 'primevue/selectbutton'
import Select from 'primevue/select'
import ToggleSwitch from 'primevue/toggleswitch'
import { monta } from '../../../test/montaggio'
import { impostaFusoAziendale } from '../utils/date'

const api = vi.hoisted(() => ({ creaEventoAgenda: vi.fn(), riscriviEventoAgenda: vi.fn() }))
const auth = vi.hoisted(() => ({}))
vi.mock('../api/agenda', () => api)
vi.mock('../../stores/auth', () => ({ useAuthStore: () => auth }))
vi.mock('./BillingAccountLookup.vue', () => ({ default: { props: ['modelValue'], template: '<div class="finto-ba" />' } }))
vi.mock('./PraticaLookup.vue', () => ({ default: { props: ['modelValue', 'emittenteFiscaleId'], template: '<div class="finta-pratica" />' } }))
vi.mock('./AppDialog.vue', () => ({
  default: {
    props: ['visible', 'saveDisabled'], emits: ['save', 'update:visible'],
    template: '<div v-if="visible"><slot /><button class="salva" :disabled="saveDisabled" @click="$emit(\'save\')" /></div>',
  },
}))
const { default: Dialogo } = await import('./EventoAgendaDialog.vue')

const CAMPI = [
  'billing_account_id', 'fine', 'giorno_al', 'giorno_dal', 'inizio', 'note', 'pratica_id', 'ripeti_fino_al',
  'ripeti_giorni', 'ripeti_ogni', 'ripeti_unita', 'titolo', 'visibilita',
]
// La seconda occorrenza di una serie del lunedi', alle 9 di Roma.
const SERIE = {
  evento_uid: 'u1', giorno: '2027-03-08', titolo: 'Riunione', note: 'Conti', visibilita: 'REPARTO',
  giornata_intera: false, inizio: '2027-03-08T08:00:00Z', fine: '2027-03-08T09:00:00Z',
  serie_inizio: '2027-03-01T08:00:00Z', serie_fine: '2027-03-01T09:00:00Z',
  ripeti_unita: 'SETTIMANA', ripeti_ogni: 2, ripeti_giorni: [1, 3], ripeti_fino_al: '2027-06-30',
  emittente_fiscale_id: 4, collegato_tipo: null,
}

beforeEach(() => {
  impostaFusoAziendale('Europe/Rome')
  for (const f of Object.values(api)) f.mockReset().mockResolvedValue({ data: { data: { evento_uid: 'u1' } } })
  Object.assign(auth, { emittenteScritturaId: 4, isObjectBlocked: () => false })
})
afterEach(() => impostaFusoAziendale(null))

async function apri(props) {
  const w = monta(Dialogo, { visible: true, ...props })
  await flushPromises()
  return w
}
async function salva(w) {
  await w.find('.salva').trigger('click')
  await flushPromises()
  return (api.riscriviEventoAgenda.mock.calls.at(-1)?.[1]) ?? api.creaEventoAgenda.mock.calls.at(-1)?.[0]
}
const titolo = (w, testo) => w.find('#evento-titolo').setValue(testo)
const date = (w) => w.findAllComponents(DatePicker)
const scelta = (w, etichetta) => w.findAllComponents(SelectButton)
  .find(s => s.attributes('aria-label') === `core.agenda.evento.${etichetta}`)
const cambia = async (componente, valore) => {
  componente.vm.$emit('update:modelValue', valore)
  await flushPromises()
}

describe('EventoAgendaDialog', () => {
  it('1) un evento nuovo', async () => {
    const w = await apri({ giorno: '2027-07-05' })
    expect(w.find('.salva').attributes('disabled')).toBeDefined()
    await titolo(w, ' Riunione ')
    const corpo = await salva(w)
    // A luglio le 9 di Roma sono le 7 UTC.
    expect(corpo).toMatchObject({
      titolo: 'Riunione', visibilita: 'PERSONALE', note: null, ripeti_unita: null, ripeti_ogni: null,
      inizio: '2027-07-05T07:00:00.000Z', fine: '2027-07-05T08:00:00.000Z', giorno_dal: null,
    })
    expect(Object.keys(corpo).sort()).toEqual(CAMPI)
    expect(w.emitted('update:visible').at(-1)).toEqual([false])
  })

  it('2) la serie parte dal suo inizio', async () => {
    const w = await apri({ evento: SERIE })
    const corpo = await salva(w)
    expect(api.riscriviEventoAgenda.mock.calls[0][0]).toBe('u1')
    expect(corpo).toEqual({
      titolo: 'Riunione', note: 'Conti', visibilita: 'REPARTO',
      inizio: '2027-03-01T08:00:00.000Z', fine: '2027-03-01T09:00:00.000Z', giorno_dal: null, giorno_al: null,
      ripeti_unita: 'SETTIMANA', ripeti_ogni: 2, ripeti_giorni: [1, 3], ripeti_fino_al: '2027-06-30',
      billing_account_id: null, pratica_id: null,
    })
  })

  it('3) un collegamento nascosto', async () => {
    // Il tipo resta fra le scelte anche se chi scrive non lo puo' piu' leggere.
    auth.isObjectBlocked = () => true
    const evento = { ...SERIE, collegato_tipo: 'PRATICA', collegato_id: 77, collegato_leggibile: false }
    const w = await apri({ evento })
    expect(w.text()).toContain('core.agenda.evento.collegato_nascosto.PRATICA')
    expect(w.find('.finta-pratica').exists()).toBe(false)
    expect(await salva(w)).toMatchObject({ pratica_id: 77, billing_account_id: null })
    await cambia(scelta(w, 'collegato'), 'NESSUNO')
    expect(await salva(w)).toMatchObject({ pratica_id: null, billing_account_id: null })
  })

  it('4) la durata segue l’inizio', async () => {
    const w = await apri({ evento: { ...SERIE, giornata_intera: true, serie_giorno_dal: '2027-03-26', serie_giorno_al: '2027-03-27' } })
    await cambia(date(w)[0], new Date(2027, 2, 29))
    expect(await salva(w)).toMatchObject({ giorno_dal: '2027-03-29', giorno_al: '2027-03-30' })
  })

  it('5) ogni settimana, nel giorno d’inizio', async () => {
    const w = await apri({ giorno: '2027-07-05' })
    await titolo(w, 'x')
    await cambia(w.findComponent(Select), 'SETTIMANA')
    expect(scelta(w, 'ripeti_giorni').props('modelValue')).toEqual([1])
    await cambia(date(w)[0], new Date(2027, 6, 11, 9))
    expect(await salva(w)).toMatchObject({ ripeti_unita: 'SETTIMANA', ripeti_ogni: 1, ripeti_giorni: [7] })
  })

  it('6) a giornata intera', async () => {
    const w = await apri({ giorno: '2027-07-05' })
    await titolo(w, 'x')
    await cambia(w.findComponent(ToggleSwitch), true)
    expect(await salva(w)).toMatchObject({
      giorno_dal: '2027-07-05', giorno_al: '2027-07-05', inizio: null, fine: null,
    })
  })

  it('7) senza un’azienda', async () => {
    auth.emittenteScritturaId = null
    const w = await apri({ giorno: '2027-07-05' })
    const spente = (s) => s.props('options').filter(o => o.disabled).map(o => o.value)
    expect(spente(scelta(w, 'visibilita'))).toEqual(['REPARTO'])
    expect(spente(scelta(w, 'collegato'))).toEqual(['CLIENTE', 'PRATICA'])
    expect(w.text()).toContain('core.agenda.evento.serve_azienda')
  })

  it('8) un collegamento a meta’ non si salva', async () => {
    const w = await apri({ giorno: '2027-07-05' })
    await titolo(w, 'x')
    await cambia(scelta(w, 'collegato'), 'CLIENTE')
    expect(w.find('.salva').attributes('disabled')).toBeDefined()
    w.findComponent('.finto-ba').vm.$emit('update:modelValue', { id: 9 })
    await flushPromises()
    expect(await salva(w)).toMatchObject({ billing_account_id: 9, pratica_id: null })
  })

  it('9) un rifiuto', async () => {
    api.creaEventoAgenda.mockRejectedValue({ response: { status: 400, data: { error: {
      code: 'E_EVENTO_AGENDA_SENZA_REPARTO', message: 'no', fields: ['visibilita'],
    } } } })
    const w = await apri({ giorno: '2027-07-05' })
    await titolo(w, 'x')
    await salva(w)
    expect(scelta(w, 'visibilita').props('invalid')).toBe(true)
    expect(w.emitted('update:visible')).toBeUndefined()
  })

  it('10) a cavallo della notte, poi a giornata intera', async () => {
    const w = await apri({ evento: {
      ...SERIE, ripeti_unita: null, ripeti_ogni: null, ripeti_giorni: null, ripeti_fino_al: null,
      serie_inizio: '2027-03-01T21:00:00Z', serie_fine: '2027-03-02T05:00:00Z',
    } })
    await cambia(w.findComponent(ToggleSwitch), true)
    // Il calendario senza ora consegna la mezzanotte del giorno scelto.
    await cambia(date(w)[0], new Date(2027, 2, 3))
    expect(await salva(w)).toMatchObject({ giorno_dal: '2027-03-03', giorno_al: '2027-03-04' })
  })
})
