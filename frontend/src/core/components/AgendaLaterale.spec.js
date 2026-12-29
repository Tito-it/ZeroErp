// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: dove e come si mostra l'agenda a destra.
//
// Indice test:
//  1) in home nasce aperta, altrove chiusa coi numeri
//  2) ogni luogo ricorda la sua scelta, dell'utente
//  3) dove manca lo spazio non sta accanto alla pagina: e' un drawer, chiuso
//  4) una pratica cambiata altrove la rilegge, un'altra entita' no
//  5) il ritorno in home la rilegge
//  6) un evento cambiato la rilegge
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { reactive } from 'vue'
import { createPinia, setActivePinia } from 'pinia'
import { flushPromises } from '@vue/test-utils'
import { monta } from '../../../test/montaggio'

const getAgenda = vi.hoisted(() => vi.fn())
const getEventiAgenda = vi.hoisted(() => vi.fn())
const contesto = vi.hoisted(() => ({}))
vi.mock('../api/agenda', () => ({ getAgenda, getEventiAgenda }))
vi.mock('../../stores/auth', () => ({ useAuthStore: () => ({}) }))
vi.mock('../../stores/ui', () => ({ useUiStore: () => contesto.ui }))
vi.mock('../../stores/tabs', () => ({ useTabsStore: () => contesto.tabs }))
vi.mock('./AgendaPanel.vue', () => ({ default: { template: '<div class="finto-pannello" />' } }))
vi.mock('vue-router', async (originale) => ({ ...await originale(), useRoute: () => contesto.route }))

const { default: AgendaLaterale } = await import('./AgendaLaterale.vue')
const { useAgendaStore } = await import('../stores/agenda')
const { useTabEvents } = await import('../composables/useTabEvents')
const { TAB_ENTITIES } = await import('../constants')

beforeEach(() => {
  setActivePinia(createPinia())
  localStorage.clear()
  Object.assign(contesto, {
    ui: reactive({ windowWidth: 1600, currentUserId: 7 }),
    tabs: reactive({ isSplit: false }),
    route: reactive({ name: 'home', fullPath: '/' }),
  })
  getEventiAgenda.mockReset().mockResolvedValue({ data: { data: { count: 0, results: [] } } })
  getAgenda.mockReset().mockResolvedValue({ data: { data: {
    vista: 'PERSONALE', count: 5, results: [],
    conteggi: [{ fascia: 'SCADUTA', numero: 3 }, { fascia: 'OGGI', numero: 2 }],
  } } })
})

async function montaLaterale() {
  const w = monta(AgendaLaterale)
  await flushPromises()
  return w
}
async function vai(name, fullPath) {
  Object.assign(contesto.route, { name, fullPath })
  await flushPromises()
}
const aperta = (w) => w.find('.finto-pannello').exists()

describe('AgendaLaterale', () => {
  it('1) in home aperta, altrove chiusa coi numeri', async () => {
    const w = await montaLaterale()
    expect(aperta(w)).toBe(true)
    await vai('clienti', '/clienti')
    expect(aperta(w)).toBe(false)
    expect(w.find('.agenda-laterale-striscia').text()).toBe('32')
  })

  it('2) ogni luogo ricorda la sua scelta', async () => {
    const w = await montaLaterale()
    await vai('clienti', '/clienti')
    await w.find('.agenda-laterale-striscia button').trigger('click')
    expect(aperta(w)).toBe(true)
    await vai('fatture', '/fatture')
    expect(aperta(w)).toBe(true)
    await vai('home', '/')
    await w.find('[aria-label="core.agenda.chiudi"]').trigger('click')
    expect(aperta(w)).toBe(false)
    expect(JSON.parse(localStorage.getItem('agenda_aperta_user_7'))).toEqual({ home: false, altrove: true, calendario: false })
    // Accanto al calendario ripeterebbe le stesse cose: ha un ricordo suo.
    await vai('agenda', '/agenda')
    expect(aperta(w)).toBe(false)
    await vai('home', '/')
    // Un nuovo accesso ritrova le due scelte.
    const dopo = await montaLaterale()
    expect(aperta(dopo)).toBe(false)
  })

  it('3) dove manca lo spazio e’ un drawer, che non si apre da solo', async () => {
    contesto.ui.windowWidth = 1000
    const w = await montaLaterale()
    const store = useAgendaStore()
    expect(w.find('aside').exists()).toBe(false)
    expect(store.drawerVisibile).toBe(false)
    store.drawerVisibile = true
    await vai('clienti', '/clienti')
    expect(store.drawerVisibile).toBe(false)
    // Lo schermo e' largo, ma ci sono due schede affiancate.
    contesto.ui.windowWidth = 1600
    contesto.tabs.isSplit = true
    await flushPromises()
    expect(w.find('aside').exists()).toBe(false)
  })

  it('4) una pratica cambiata altrove la rilegge', async () => {
    await montaLaterale()
    const prima = getAgenda.mock.calls.length
    useTabEvents().emitDataChanged(TAB_ENTITIES.FATTURA, 1)
    expect(getAgenda).toHaveBeenCalledTimes(prima)
    useTabEvents().emitDataChanged(TAB_ENTITIES.PRATICA, 1)
    expect(getAgenda.mock.calls.length).toBeGreaterThan(prima)
  })

  it('5) il ritorno in home la rilegge', async () => {
    await montaLaterale()
    await vai('clienti', '/clienti')
    const prima = getAgenda.mock.calls.length
    await vai('home', '/')
    expect(getAgenda.mock.calls.length).toBeGreaterThan(prima)
  })

  it('6) un evento cambiato la rilegge', async () => {
    await montaLaterale()
    const prima = getEventiAgenda.mock.calls.length
    useTabEvents().emitDataChanged(TAB_ENTITIES.EVENTO_AGENDA, 'u1')
    expect(getEventiAgenda.mock.calls.length).toBeGreaterThan(prima)
  })
})
