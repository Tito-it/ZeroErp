// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio di chi monta `ExportDialog`: il dialogo emette `export`, e
//        un evento che non emette (`@confirm`) non da' nessun errore, solo un
//        pulsante che non fa niente. Tre schermate ci sono cadute
//        (2026-12-16): si legge il sorgente di tutte.
// ------------------------------------------------------------

/*
Indice test eseguiti:
1) ogni `<ExportDialog>` ascolta `@export`, e nessuno `@confirm`
*/

import { describe, expect, it } from 'vitest'

const sorgenti = import.meta.glob('../../**/*.vue', {
  query: '?raw', import: 'default', eager: true,
})

describe('ExportDialog: chi lo monta ascolta `export`', () => {
  it('1) su ogni schermata', () => {
    const usi = Object.entries(sorgenti).flatMap(([file, testo]) =>
      [...testo.replace(/<!--[\s\S]*?-->/g, '').matchAll(/<ExportDialog\s(?:"[^"]*"|[^">])*>/g)]
        .map(([tag]) => ({ file, tag })))
    // Senza usi trovati il test passerebbe a vuoto.
    expect(usi.length).toBeGreaterThan(0)
    const sordi = usi.filter(({ tag }) => !/\s@export=/.test(tag) || /\s@confirm=/.test(tag))
    expect(sordi.map(({ file }) => file)).toEqual([])
  })
})
