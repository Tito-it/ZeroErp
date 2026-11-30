// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Il BB della scelta del soggetto (`useSceltaSoggetto`): la ricerca
//        aperta all'avvio col drawer in attesa, l'abbandono che chiude la
//        creazione, la scelta che apre il drawer, «Cambia» che non abbandona.
// Note: D-BE-T13-5, Tid 2026-11-30. I casi 1-4 vengono da
//       `useNascitaRuolo.spec.js`, da cui il BB e' stato estratto.
//
// Indice test:
//  1. avvia apre la ricerca; chiusa senza scelta chiama onAbbandono, una volta
//  2. la scelta non e' un abbandono, e chiama onScelta col soggetto
//  3. dopo «Cambia» la ricerca si riapre dal pulsante: chiuderla non abbandona
//  4. inAttesa: vero da avvia alla scelta o all'abbandono; «Cambia» non lo riaccende
//  5. reset: niente soggetto, ricerca chiusa, nessuna attesa
// ------------------------------------------------------------
import { describe, it, expect, vi } from 'vitest'
import { useSceltaSoggetto } from './useSceltaSoggetto'

describe('useSceltaSoggetto', () => {
  it('avvia apre la ricerca; chiusa senza scelta chiama onAbbandono, una volta', () => {
    const onAbbandono = vi.fn()
    const scelta = useSceltaSoggetto('PSP', { onAbbandono })
    scelta.avvia()
    expect(scelta.resolverVisible.value).toBe(true)
    scelta.mostraResolver(false)
    // Il resolver emette sia `annullato` sia `update:visible`: un abbandono solo.
    scelta.mostraResolver(false)
    expect(scelta.resolverVisible.value).toBe(false)
    expect(onAbbandono).toHaveBeenCalledTimes(1)
  })

  it('la scelta non e\' un abbandono, e chiama onScelta col soggetto', () => {
    const onAbbandono = vi.fn()
    const onScelta = vi.fn()
    const scelta = useSceltaSoggetto('RU', { onAbbandono, onScelta })
    scelta.avvia()
    scelta.seleziona({ id: 'u-1', email: 'a@b.it' })
    scelta.mostraResolver(false)
    expect(onAbbandono).not.toHaveBeenCalled()
    expect(onScelta).toHaveBeenCalledWith({ id: 'u-1', email: 'a@b.it' })
    expect(scelta.soggetto.value).toEqual({ id: 'u-1', email: 'a@b.it' })
    expect(scelta.resolverVisible.value).toBe(false)
  })

  it('dopo Cambia la ricerca si riapre dal pulsante: chiuderla non abbandona', () => {
    const onAbbandono = vi.fn()
    const scelta = useSceltaSoggetto('PSP', { onAbbandono })
    scelta.avvia()
    scelta.seleziona({ id: 'u-1' })
    scelta.cambia()
    expect(scelta.soggetto.value).toBeNull()
    scelta.mostraResolver(true)
    scelta.mostraResolver(false)
    expect(onAbbandono).not.toHaveBeenCalled()
  })

  it('inAttesa: vero da avvia alla scelta o all\'abbandono; Cambia non lo riaccende', () => {
    const scelta = useSceltaSoggetto('PSP', { onAbbandono: vi.fn() })
    expect(scelta.inAttesa.value).toBe(false)
    scelta.avvia()
    expect(scelta.inAttesa.value).toBe(true)
    scelta.seleziona({ id: 'u-1' })
    expect(scelta.inAttesa.value).toBe(false)
    // «Cambia» col drawer gia' aperto: il drawer resta, si riapre la sola ricerca.
    scelta.cambia()
    scelta.mostraResolver(true)
    expect(scelta.inAttesa.value).toBe(false)
    scelta.avvia()
    scelta.mostraResolver(false)
    expect(scelta.inAttesa.value).toBe(false)
  })

  it('reset: niente soggetto, ricerca chiusa, nessuna attesa', () => {
    const scelta = useSceltaSoggetto('PSP')
    scelta.avvia()
    scelta.seleziona({ id: 'u-1' })
    scelta.avvia()
    scelta.reset()
    expect(scelta.soggetto.value).toBeNull()
    expect(scelta.resolverVisible.value).toBe(false)
    expect(scelta.inAttesa.value).toBe(false)
  })
})
