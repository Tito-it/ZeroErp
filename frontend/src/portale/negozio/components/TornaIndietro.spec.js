// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il ritorno alla pagina di sopra, col router vero.
//
// Indice test:
//   1) dove porta e come si chiama lo dice la rotta
//   2) una pagina senza `indietro` non lo mostra
//   2-bis) dal profilo al catalogo, ma non per il fornitore, che non ce l'ha
//   3) chi arriva dal catalogo ci torna coi suoi filtri; chi arriva da un'altra
//      pagina torna al catalogo e basta
//   4) chi arriva proprio da quella pagina ci TORNA nella cronologia (la voce di
//      prima tiene righe e altezza dell'elenco); da altrove, e col clic che apre
//      un'altra scheda, naviga il link
// ------------------------------------------------------------
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { RouterLinkStub } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'
import { routeLocationKey, routerKey } from 'vue-router'
import { monta } from '../../../../test/montaggio'
import { creaRouter } from '../../../router'
import { useAuthStore } from '../../../stores/auth'
import TornaIndietro from './TornaIndietro.vue'

const router = creaRouter('/')

function montaSu(percorso, daDove = null) {
  history.replaceState({ back: daDove }, '')
  return monta(TornaIndietro, {}, {
    provide: { [routerKey]: router, [routeLocationKey]: router.resolve(percorso) },
    global: { stubs: { RouterLink: RouterLinkStub } },
  }).findComponent(RouterLinkStub)
}

describe('TornaIndietro', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    useAuthStore().user = { ruolo_applicativo: 'CLIENTE' }
  })
  afterEach(() => history.replaceState(null, ''))

  it('1) dal dettaglio di un ordine agli ordini', () => {
    const link = montaSu('/portale/ordini/12')
    expect(link.props('to')).toBe('/portale/ordini')
    expect(link.text()).toBe('nav_menu.portale.ordini')
  })

  it('2) il catalogo, che non ha una pagina sopra, non lo mostra', () => {
    expect(montaSu('/portale').exists()).toBe(false)
  })

  it('2-bis) dal profilo e dagli ordini al catalogo, solo per chi ce l\'ha', () => {
    expect(montaSu('/portale/ordini').props('to')).toBe('/portale')
    expect(montaSu('/portale/profile').props('to')).toBe('/portale')
    useAuthStore().user = { ruolo_applicativo: 'FORNITORE_PORTALE' }
    expect(montaSu('/portale/profile').exists()).toBe(false)
  })

  it('3) il catalogo ritrova i suoi filtri', () => {
    expect(montaSu('/portale/articoli/a', '/portale?search=valvola').props('to')).toBe('/portale?search=valvola')
    expect(montaSu('/portale/articoli/a', '/portale/carrello').props('to')).toBe('/portale')
  })

  it('4) da quella pagina si torna nella cronologia; da altrove naviga il link', async () => {
    const indietro = vi.spyOn(router, 'back').mockImplementation(() => {})
    const clic = async (link, opzioni) => {
      const evento = new MouseEvent('click', { bubbles: true, cancelable: true, ...opzioni })
      link.find('a').element.dispatchEvent(evento)
      return evento.defaultPrevented
    }
    // Dall'elenco delle fatture al dettaglio, e ritorno.
    expect(await clic(montaSu('/portale/fatture/9', '/portale/fatture'))).toBe(true)
    expect(indietro).toHaveBeenCalledTimes(1)
    // Aperto in un'altra scheda resta un link.
    await clic(montaSu('/portale/fatture/9', '/portale/fatture'), { ctrlKey: true })
    // Arrivato da altrove (una mail, il carrello): non c'e' una voce a cui tornare.
    await clic(montaSu('/portale/fatture/9', '/portale/carrello'))
    await clic(montaSu('/portale/fatture/9'))
    expect(indietro).toHaveBeenCalledTimes(1)
    indietro.mockRestore()
  })
})
