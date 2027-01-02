// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il layout dell'area clienti: chi vede quali voci, dove sta la barra,
//        quando il soggetto si puo' cambiare, e la classe del tema su <html>.
// Note: router vero (`creaRouter`), perche' le voci le decide la rotta. Le
//       soglie di larghezza passano dallo store `ui`, non dal CSS.
//
// Indice test:
//   1) il cliente vede le quattro voci, il fornitore il solo profilo (e nessuna
//      barra in basso: non c'e' niente fra cui navigare)
//   2) telefono → barra in basso; schermo largo → barra in alto, mai due
//   3) una veste sola → il nome non e' un pulsante; piu' vesti → lo e'
//   3-bis) una fornitura → il solo benvenuto; piu' forniture → anche quella scelta
//   3-ter) l'immagine del soggetto al posto delle iniziali, intera se e' un logo
//   3-quater) in alto l'azienda da cui si entra: il logo, il nome senza logo, il
//      marchio del programma se non si legge
//   3-quinquies) il marchio in alto porta al catalogo, ma non il fornitore
//   3-sexies) telefono: l'azienda sta in una riga sua, fuori dalla barra del
//      benvenuto; schermo largo: dentro la barra. Mai due
//   4) la classe dell'area sta su <html> finche' il layout e' montato
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { flushPromises, RouterLinkStub } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'
import { routeLocationKey, routerKey } from 'vue-router'

const listVestiDiSessione = vi.fn()
vi.mock('../../core/api/veste', () => ({
  listVestiDiSessione: (...a) => listVestiDiSessione(...a),
}))

// Lo store del negozio qui nasce dal test, fuori da un componente: i toast non ci sono.
vi.mock('../../core/composables/useNotify', () => ({ useNotify: () => ({}) }))

const getAziendaDellArea = vi.fn()
vi.mock('../api/area', () => ({ getAziendaDellArea: () => getAziendaDellArea() }))
const leggiImmagine = vi.fn()
vi.mock('../../core/api/immagini', async (vero) => ({
  ...(await vero()), leggiImmagine: (...a) => leggiImmagine(...a),
}))

const { monta } = await import('../../../test/montaggio')
const { creaRouter } = await import('../../router')
const { useAuthStore } = await import('../../stores/auth')
const { useUiStore } = await import('../../stores/ui')
const { useNegozioStore } = await import('../negozio/store')
const { vociDellArea } = await import('../navigazione')
const { default: AreaClientiLayout } = await import('./AreaClientiLayout.vue')
const { default: AreaClientiNav } = await import('./AreaClientiNav.vue')

const router = creaRouter('/')

async function montaArea(ruolo, larghezza) {
  useAuthStore().user = { ruolo_applicativo: ruolo, soggetto: { ragione_sociale: 'Alfa Srl' } }
  useUiStore().windowWidth = larghezza
  const w = monta(AreaClientiLayout, {}, {
    provide: { [routerKey]: router, [routeLocationKey]: router.currentRoute.value },
    global: { stubs: { RouterView: true, RouterLink: RouterLinkStub, InformazioniDialog: true } },
  })
  await flushPromises()
  return w
}

const chiavi = (ruolo) => vociDellArea(router, ruolo).map((v) => v.key)

describe('area clienti: il layout', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    listVestiDiSessione.mockReset().mockResolvedValue([])
    getAziendaDellArea.mockReset().mockResolvedValue({ nome: 'Gestore Spa', immagine_sha256: null })
    leggiImmagine.mockReset()
  })

  it('1) le voci sono quelle della veste', async () => {
    expect(chiavi('CLIENTE')).toEqual(['catalogo', 'ordini', 'carrello', 'fatture', 'profile'])
    expect(chiavi('FORNITORE_PORTALE')).toEqual(['profile'])
    const w = await montaArea('FORNITORE_PORTALE', 390)
    expect(w.findComponent(AreaClientiNav).exists()).toBe(false)
    expect(w.find('.area-clienti--nav-basso').exists()).toBe(false)
  })

  it.each([[390, 'basso'], [1023, 'basso'], [1024, 'alto']])('2) a %i px la barra sta in %s, una sola', async (px, forma) => {
    const w = await montaArea('CLIENTE', px)
    expect(w.findAllComponents(AreaClientiNav).map((n) => n.props('forma'))).toEqual([forma])
  })

  it('3) il soggetto e\' un pulsante solo se c\'e\' da scegliere', async () => {
    const sola = await montaArea('CLIENTE', 390)
    expect(sola.find('.area-soggetto').text()).toContain('Alfa Srl')
    expect(sola.find('button.area-soggetto').exists()).toBe(false)

    listVestiDiSessione.mockResolvedValue([{ identita_id: 8, ruolo_applicativo: 'CLIENTE', denominazione: 'Beta Spa' }])
    const piu = await montaArea('CLIENTE', 390)
    expect(piu.find('button.area-soggetto').exists()).toBe(true)
  })

  it('3-bis) la fornitura si legge in alto solo se ce n\'e\' piu\' d\'una', async () => {
    const negozio = useNegozioStore()
    const gas = { cliente_id: 1, utility_descrizione: 'Gas', fornitura_indirizzo: 'Via Roma 1' }
    negozio.clienti = [gas]
    negozio.clienteId = 1
    const una = await montaArea('CLIENTE', 390)
    expect(una.find('.area-soggetto__didascalia').text()).toBe('portale.area.benvenuto')
    expect(una.find('.area-soggetto__nome').text()).toBe('Alfa Srl')
    expect(una.find('button.area-soggetto').exists()).toBe(false)

    negozio.clienti = [gas, { cliente_id: 2, utility_descrizione: 'Commercio' }]
    const due = await montaArea('CLIENTE', 390)
    expect(due.find('.area-soggetto__didascalia').text()).toBe('portale.area.benvenuto_nome')
    expect(due.find('button.area-soggetto .area-soggetto__nome').text()).toContain('Gas')
  })

  it('3-ter) il logo al posto delle iniziali', async () => {
    const senza = await montaArea('CLIENTE', 390)
    expect(senza.find('.area-utente img').exists()).toBe(false)
    expect(senza.find('.area-utente').text()).toBe(useAuthStore().iniziali)
    expect(leggiImmagine).not.toHaveBeenCalled()

    URL.createObjectURL = vi.fn(() => 'blob:logo')
    URL.revokeObjectURL = vi.fn()
    leggiImmagine.mockResolvedValue({ data: new Blob(['x']) })
    useAuthStore().user = {
      ruolo_applicativo: 'CLIENTE', soggetto: { ragione_sociale: 'Alfa Srl', immagine_sha256: 'a1' },
    }
    await flushPromises()
    expect(leggiImmagine).toHaveBeenCalledWith('propria', null)
    expect(senza.find('.area-utente img').attributes('src')).toBe('blob:logo')
    expect(senza.find('.area-utente img').classes()).toContain('immagine-soggetto--intera')
  })

  it('3-quater) in alto c\'e\' l\'azienda da cui si entra', async () => {
    const senzaLogo = await montaArea('CLIENTE', 390)
    expect(senzaLogo.find('.area-azienda').text()).toBe('Gestore Spa')
    expect(senzaLogo.find('.logo-brand').exists()).toBe(false)

    URL.createObjectURL = vi.fn(() => 'blob:gestore')
    leggiImmagine.mockResolvedValue({ data: new Blob(['x']) })
    getAziendaDellArea.mockResolvedValue({ nome: 'Gestore Spa', immagine_sha256: 'g1' })
    const conLogo = await montaArea('CLIENTE', 390)
    expect(leggiImmagine).toHaveBeenCalledWith('azienda_dell_area', null)
    // Nella sua riga c'e' posto: il logo col nome accanto.
    expect(conLogo.find('.area-azienda img').attributes('src')).toBe('blob:gestore')
    expect(conLogo.find('.area-azienda').text()).toBe('Gestore Spa')

    getAziendaDellArea.mockRejectedValue(new Error('rete'))
    const rotta = await montaArea('CLIENTE', 390)
    expect(rotta.find('.logo-brand').exists()).toBe(true)
  })

  it('3-quinquies) il marchio porta al catalogo, per chi ce l\'ha', async () => {
    const marchio = (w) => w.findAllComponents(RouterLinkStub).filter((l) => l.classes('area-azienda'))
    const cliente = marchio(await montaArea('CLIENTE', 390))
    expect(cliente.map((l) => l.props('to'))).toEqual([{ name: 'portale-home' }])
    const fornitore = await montaArea('FORNITORE_PORTALE', 390)
    expect(marchio(fornitore)).toHaveLength(0)
    expect(fornitore.find('div.area-azienda').text()).toBe('Gestore Spa')
  })

  it.each([[390, true], [1023, true], [1024, false]])('3-sexies) a %i px l\'azienda sta fuori dalla barra: %s', async (px, fuori) => {
    const w = await montaArea('CLIENTE', px)
    expect(w.findAll('.area-azienda')).toHaveLength(1)
    expect(w.find('.area-testata .area-azienda').exists()).toBe(fuori)
    expect(w.find('.area-barra .area-azienda').exists()).toBe(!fuori)
    // Il benvenuto resta nella barra, col cerchio dell'utente.
    expect(w.find('.area-barra .area-soggetto').exists()).toBe(true)
    expect(w.find('.area-barra .area-utente').exists()).toBe(true)
  })

  it('4) la classe dell\'area sta su <html> finche\' il layout e\' montato', async () => {
    const w = await montaArea('CLIENTE', 390)
    expect(document.documentElement.classList.contains('app-area-clienti')).toBe(true)
    w.unmount()
    expect(document.documentElement.classList.contains('app-area-clienti')).toBe(false)
  })
})
