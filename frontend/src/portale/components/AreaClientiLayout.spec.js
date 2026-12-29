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
//   4) la classe dell'area sta su <html> finche' il layout e' montato
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'
import { routeLocationKey, routerKey } from 'vue-router'

const listVestiDiSessione = vi.fn()
vi.mock('../../core/api/veste', () => ({
  listVestiDiSessione: (...a) => listVestiDiSessione(...a),
}))

const { monta } = await import('../../../test/montaggio')
const { creaRouter } = await import('../../router')
const { useAuthStore } = await import('../../stores/auth')
const { useUiStore } = await import('../../stores/ui')
const { vociDellArea } = await import('../navigazione')
const { default: AreaClientiLayout } = await import('./AreaClientiLayout.vue')
const { default: AreaClientiNav } = await import('./AreaClientiNav.vue')

const router = creaRouter('/')

async function montaArea(ruolo, larghezza) {
  useAuthStore().user = { ruolo_applicativo: ruolo, soggetto: { ragione_sociale: 'Alfa Srl' } }
  useUiStore().windowWidth = larghezza
  const w = monta(AreaClientiLayout, {}, {
    provide: { [routerKey]: router, [routeLocationKey]: router.currentRoute.value },
    global: { stubs: { RouterView: true, RouterLink: true, InformazioniDialog: true } },
  })
  await flushPromises()
  return w
}

const chiavi = (ruolo) => vociDellArea(router, ruolo).map((v) => v.key)

describe('area clienti: il layout', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    listVestiDiSessione.mockReset().mockResolvedValue([])
  })

  it('1) le voci sono quelle della veste', async () => {
    expect(chiavi('CLIENTE')).toEqual(['catalogo', 'ordini', 'carrello', 'profile'])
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

  it('4) la classe dell\'area sta su <html> finche\' il layout e\' montato', async () => {
    const w = await montaArea('CLIENTE', 390)
    expect(document.documentElement.classList.contains('app-area-clienti')).toBe(true)
    w.unmount()
    expect(document.documentElement.classList.contains('app-area-clienti')).toBe(false)
  })
})
