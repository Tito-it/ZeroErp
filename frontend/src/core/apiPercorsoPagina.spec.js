// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio di `applicaPercorsoPagina`, il BB che manda al backend il
//        percorso della PAGINA da cui la persona entra (`X-Pagina-Percorso`):
//        la porta dell'azienda puo' avere un percorso (`portale.it/rossi`), e
//        il backend la ricompone con l'host della richiesta (P-PERCORSO di
//        brief-db-accessi-area-clienti, 2026-12-04). Senza, il backend vedeva
//        il percorso dell'API e una porta con un percorso non combaciava mai.
// ------------------------------------------------------------

/*
Indice test eseguiti:
1) il percorso della pagina va nell'header (headers oggetto e AxiosHeaders)
2) senza una pagina (nessuna location) niente header
3) l'interceptor e' collegato all'istanza: la chiamata arriva all'adapter con l'header
*/

import { AxiosHeaders } from 'axios'
import { describe, expect, it, vi } from 'vitest'

vi.mock('./routerApp', () => ({ routerApp: { currentRoute: { value: {} }, push: vi.fn() } }))

const { default: api, applicaPercorsoPagina } = await import('./api')

const HEADER = 'X-Pagina-Percorso'

describe('applicaPercorsoPagina', () => {
  it('mette il percorso della pagina nell\'header', () => {
    const pagina = { pathname: '/rossi/portale/profile' }
    expect(applicaPercorsoPagina({ headers: {} }, pagina).headers[HEADER]).toBe('/rossi/portale/profile')
    const axiosHeaders = applicaPercorsoPagina({ headers: new AxiosHeaders() }, pagina).headers
    expect(axiosHeaders.get(HEADER)).toBe('/rossi/portale/profile')
  })

  it('senza una pagina non mette niente', () => {
    expect(applicaPercorsoPagina({ headers: {} }, null).headers[HEADER]).toBeUndefined()
  })

  it('l\'istanza lo manda sulla chiamata vera', async () => {
    window.history.pushState({}, '', '/rossi/login')
    let ricevuta
    await api.get('/x/', {
      adapter: async (config) => {
        ricevuta = config
        return { data: {}, status: 200, statusText: 'OK', headers: {}, config }
      },
    })
    expect(ricevuta.headers.get(HEADER)).toBe('/rossi/login')
  })
})
