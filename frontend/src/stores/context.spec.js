// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Il chip di contesto (`useContextStore`): icona e colore dal
//        `tipo_ruolo_codice` che la ricerca universale e la veste portano, cioe'
//        il `codice_interno` (`CL`, `FO`, `BANK_B`…).
// Note: ⚠️ Fino al 2026-11-30 le due mappe erano indicizzate per `codice`
//       (`CLIENTE`, `BANK`): il chip cadeva sempre sul ripiego.
//
// Indice test:
//  1. codice interno: icona e colore del ruolo
//  2. ruolo senza voce, o nessun contesto: il ripiego
// ------------------------------------------------------------
import { beforeEach, describe, expect, it } from 'vitest'
import { createPinia, setActivePinia } from 'pinia'
import { MANAGE_ICONS, TIPO_RUOLO } from '../core/constants'
import { NAV_ICONS } from '../core/navigation'
import { useContextStore } from './context'

describe('useContextStore: il chip', () => {
  beforeEach(() => setActivePinia(createPinia()))

  it('codice interno: icona e colore del ruolo', () => {
    const ctx = useContextStore()
    for (const [codice, icona, colore] of [
      [TIPO_RUOLO.CLIENTE, NAV_ICONS.CLIENTI, 'info'],
      [TIPO_RUOLO.FORNITORE, NAV_ICONS.FORNITORI, 'warn'],
      [TIPO_RUOLO.BANCA, 'pi pi-building-columns', 'danger'],
    ]) {
      ctx.setContext({ tipo_ruolo_codice: codice, soggetto_id: 'u' })
      expect(ctx.contextIcon).toBe(icona)
      expect(ctx.contextSeverity).toBe(colore)
    }
  })

  it('ruolo senza voce, o nessun contesto: il ripiego', () => {
    const ctx = useContextStore()
    ctx.setContext({ tipo_ruolo_codice: TIPO_RUOLO.RISORSA_UMANA, soggetto_id: 'u' })
    expect(ctx.contextIcon).toBe(MANAGE_ICONS.SOGGETTO)
    expect(ctx.contextSeverity).toBe('secondary')
    ctx.clearContext()
    expect(ctx.contextIcon).toBe(MANAGE_ICONS.SOGGETTO)
  })
})
