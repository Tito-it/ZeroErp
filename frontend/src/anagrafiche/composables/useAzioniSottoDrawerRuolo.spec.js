// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Le voci di kebab dei sotto-drawer (`useAzioniSottoDrawerRuolo`): le
//        quattro (tre senza «Soggetto»), l'evento col nome del tipo di
//        `SottoDrawerRuolo`, la voce di un figlio spenta quando e' BLOCCATO.
//
// Indice test:
//  1. le quattro voci, in ordine, ognuna emette il suo tipo con la riga
//  2. `conSoggetto: false` (la lista dei soggetti): tre voci
//  3. ogni figlio BLOCCATO spegne la SUA voce, col motivo, e solo quella
// ------------------------------------------------------------
import { describe, expect, it, vi } from 'vitest'

const bloccato = { value: null }
vi.mock('vue-i18n', () => ({ useI18n: () => ({ t: (k) => k }) }))
vi.mock('../../stores/auth', () => ({
  useAuthStore: () => ({ isObjectBlocked: (area, oggetto) => area === 'anagrafiche' && oggetto === bloccato.value }),
}))

const { useAzioniSottoDrawerRuolo } = await import('./useAzioniSottoDrawerRuolo')

const RIGA = { id: 1, soggetto_id: 'u', soggetto_ruolo_id: 7 }

describe('useAzioniSottoDrawerRuolo', () => {
  it('le quattro voci, ognuna emette il suo tipo con la riga', () => {
    const emit = vi.fn()
    const voci = useAzioniSottoDrawerRuolo(emit).azioniSottoDrawer(RIGA)
    expect(voci.map((v) => v.key)).toEqual(['soggetto', 'contatti', 'indirizzi', 'conti-bancari'])
    expect(voci[0].label).toBe('anagrafiche.soggetti.soggetto')
    for (const v of voci) v.command()
    expect(emit.mock.calls).toEqual(voci.map((v) => [v.key, RIGA]))
  })

  it('conSoggetto false: tre voci', () => {
    const voci = useAzioniSottoDrawerRuolo(vi.fn(), { conSoggetto: false }).azioniSottoDrawer(RIGA)
    expect(voci.map((v) => v.key)).toEqual(['contatti', 'indirizzi', 'conti-bancari'])
  })

  it.each([
    ['contatto', 'contatti'], ['indirizzo', 'indirizzi'], ['conto_bancario', 'conti-bancari'],
  ])('%s BLOCCATO: la sua voce e\' spenta col motivo, le altre no', (oggetto, chiave) => {
    bloccato.value = oggetto
    const voci = useAzioniSottoDrawerRuolo(vi.fn()).azioniSottoDrawer(RIGA)
    bloccato.value = null
    expect(voci.filter((v) => v.disabled).map((v) => v.key)).toEqual([chiave])
    expect(voci.filter((v) => v.tooltip).map((v) => v.key)).toEqual([chiave])
    expect(voci.find((v) => v.key === chiave).tooltip).toBe('anagrafiche.permessi_figli.bloccato')
  })
})
