// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: `usePostaSenzaAzienda`: l'avviso «scegli un'azienda» vale per il
//        solo super admin che non ne ha una (D-15, D-31).
// ------------------------------------------------------------
import { describe, expect, it, vi } from 'vitest'

const auth = vi.hoisted(() => ({ isSuperAdmin: false, emittenteScritturaId: null }))
vi.mock('../../stores/auth', () => ({ useAuthStore: () => auth }))

const { usePostaSenzaAzienda } = await import('./usePostaSenzaAzienda')

describe('usePostaSenzaAzienda', () => {
  it.each([
    [true, null, true],
    [true, 32, false],
    // Chi non e' super admin ha una sola azienda: niente da scegliere.
    [false, null, false],
    [false, 32, false],
  ])('super admin %s, azienda %s → %s', (isSuperAdmin, emittenteScritturaId, atteso) => {
    Object.assign(auth, { isSuperAdmin, emittenteScritturaId })
    expect(usePostaSenzaAzienda().value).toBe(atteso)
  })
})
