// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio di `useNoteDocumento`: l'apertura sulle note del documento
//        o di una riga, il pallino e la rilettura delle righe dopo un
//        salvataggio, il conteggio che torna al dettaglio nuovo.
// ------------------------------------------------------------
import { describe, expect, it, vi } from 'vitest'
import { nextTick, ref } from 'vue'

import { useNoteDocumento } from './useNoteDocumento'

describe('useNoteDocumento', () => {
  it('apri() senza riga: le note del documento', () => {
    const note = useNoteDocumento()
    note.apri()
    expect(note.visibile.value).toBe(true)
    expect(note.riga.value).toBeNull()
  })

  it('apri(riga): le note di quella riga, e la riga si azzera alla riapertura sul documento', () => {
    const note = useNoteDocumento()
    note.apri({ id: 7 })
    expect(note.riga.value).toEqual({ id: 7 })
    note.visibile.value = false
    note.apri()
    expect(note.riga.value).toBeNull()
  })

  it('onSalvate: aggiorna il pallino e ricarica le righe', () => {
    const loadRighe = vi.fn()
    const tabella = ref({ loadRighe })
    const note = useNoteDocumento({
      dettaglio: () => ({ contatori: { note: 1 } }),
      righe: () => tabella.value,
    })
    expect(note.contatore.badge.value).toBe(1)
    note.onSalvate(3)
    expect(note.contatore.badge.value).toBe(3)
    expect(loadRighe).toHaveBeenCalledTimes(1)
  })

  it('onSalvate senza tabella montata non fallisce', () => {
    const note = useNoteDocumento({ righe: () => null })
    expect(() => note.onSalvate(2)).not.toThrow()
    expect(note.contatore.conteggio.value).toBe(2)
  })

  it('un dettaglio nuovo riporta il conteggio dal server', async () => {
    const detail = ref({ contatori: { note: 2 } })
    const note = useNoteDocumento({ dettaglio: () => detail.value })
    note.onSalvate(5)
    expect(note.contatore.conteggio.value).toBe(5)
    detail.value = { contatori: { note: 4 } }
    await nextTick()
    expect(note.contatore.conteggio.value).toBe(4)
  })
})
