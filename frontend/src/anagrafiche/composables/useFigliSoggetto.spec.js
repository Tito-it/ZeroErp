// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: I permessi sui figli del soggetto letti da fuori del loro drawer
//        (`useFigliSoggetto`): il blocco, la scrittura, la nascita.
//
// Indice test:
//  1. BLOCCATO: la frase, e solo sul figlio bloccato; LETTURA si legge
//  2. la nascita chiede la scrittura su contatto E indirizzo, e nomina i mancanti
//  3. il conto bancario non c'entra con la nascita
//  4. senza override vale l'area
//  5. `aggiornaPermessi` rilegge i livelli dallo store (D-SO-17)
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { createPinia, setActivePinia } from 'pinia'
import { utenteConPermessi } from '../../../test/permessi'

vi.mock('vue-i18n', async (originale) => ({
  ...(await originale()),
  useI18n: () => ({ t: (k, p) => (p ? `${k}|${Object.values(p).join()}` : k) }),
}))

const { useFigliSoggetto } = await import('./useFigliSoggetto')

const conOggetti = (oggetti, anagrafiche = 'TUTTO') => {
  utenteConPermessi({ aree: { anagrafiche }, oggetti })
  return useFigliSoggetto()
}

describe('useFigliSoggetto', () => {
  beforeEach(() => setActivePinia(createPinia()))

  it('BLOCCATO: la frase, e solo su quel figlio', () => {
    const f = conOggetti({ 'anagrafiche.contatto': 'BLOCCATO', 'anagrafiche.indirizzo': 'LETTURA' })
    expect(f.bloccato('contatto')).toBe(true)
    expect(f.motivoBlocco('contatto'))
      .toBe('anagrafiche.permessi_figli.bloccato|anagrafiche.soggetti.section_contatto')
    expect(f.bloccato('indirizzo')).toBe(false)
    expect(f.motivoBlocco('indirizzo')).toBeUndefined()
  })

  it('la nascita chiede la scrittura su tutti e due i recapiti, e nomina i mancanti', () => {
    expect(conOggetti({}).motivoNascita.value).toBeUndefined()
    expect(conOggetti({ 'anagrafiche.indirizzo': 'LETTURA' }).motivoNascita.value)
      .toBe('anagrafiche.permessi_figli.scrittura_mancante|anagrafiche.soggetti.section_indirizzo')
    expect(conOggetti({ 'anagrafiche.indirizzo': 'LETTURA', 'anagrafiche.contatto': 'BLOCCATO' }).motivoNascita.value)
      .toContain('anagrafiche.soggetti.section_contatto, anagrafiche.soggetti.section_indirizzo')
  })

  it('il conto bancario non c\'entra con la nascita', () => {
    expect(conOggetti({ 'anagrafiche.conto_bancario': 'BLOCCATO' }).motivoNascita.value).toBeUndefined()
  })

  it('senza override vale l\'area', () => {
    const f = conOggetti({}, 'LETTURA')
    expect(f.bloccato('indirizzo')).toBe(false)
    expect(f.motivoNascita.value).toBeTruthy()
  })
})

describe('useFigliSoggetto — la rilettura dei livelli', () => {
  beforeEach(() => setActivePinia(createPinia()))

  it('aggiornaPermessi chiede allo store di rileggere il profilo', async () => {
    const { useAuthStore } = await import('../../stores/auth')
    const f = conOggetti({})
    const spia = vi.spyOn(useAuthStore(), 'aggiornaPermessi').mockResolvedValue(undefined)
    await f.aggiornaPermessi()
    expect(spia).toHaveBeenCalledTimes(1)
  })
})
