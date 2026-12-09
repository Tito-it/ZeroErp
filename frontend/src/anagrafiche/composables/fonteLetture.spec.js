// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la fonte delle letture dei form anagrafici (BB `fonteLetture`,
//        2026-12-08): l'operatore di default, la fonte pubblica
//        dell'iscrizione dal modulo della porta, e gli aiuti che la pagina
//        anonima non ha (Tid, 2026-12-08).
// Note: si fingono i client API: si prova a chi va la chiamata e cosa torna.
//
// Indice test:
//  1. fuori da un setup vale la fonte dell'operatore
//  2. dentro un componente senza fornitore vale la fonte dell'operatore
//  3. la fonte pubblica legge il modulo arrivato DOPO (getter), nella forma API
//  4. per natura: tipi di indirizzo e forme giuridiche; natura sconosciuta = vuoto
//  5. le ricerche vanno agli endpoint anonimi
//  6. la fonte pubblica non ha genera CF, valida CF/P.IVA, indirizzo duplicato
//  7. indirizzo duplicato senza la lettura: nessuna chiamata, nessun avviso
// ------------------------------------------------------------

import { describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'

vi.mock('../api/iscrizione', () => ({
  cercaComuniIscrizione: vi.fn(() => Promise.resolve('comuni')),
  codiciPostaliIscrizione: vi.fn(),
  stradarioIscrizione: vi.fn(),
  stradarioGeneraleIscrizione: vi.fn(),
}))
vi.mock('../api/anagrafiche', () => ({ checkIndirizzoDuplicato: vi.fn() }))

const { monta } = await import('../../../test/montaggio')
const { FONTE_OPERATORE, CHIAVE_FONTE_LETTURE, useFonteLetture } = await import('./fonteLetture')
const { fonteIscrizione } = await import('./fonteIscrizione')
const { useIndirizzoDuplicato } = await import('./useIndirizzoDuplicato')
const iscrizione = await import('../api/iscrizione')
const anagrafiche = await import('../api/anagrafiche')

const MODULO = {
  nature: [{ id: 12, natura_soggetto: 'PF' }],
  stati: [{ id: 1, codice_iso2: 'IT', proposto: true }],
  province: [{ id: 5, sigla: 'RM' }],
  per_natura: { 12: { tipi_indirizzo: [{ tipo_indirizzo_id: 1, obbligatorio: true }], forme_giuridiche: [{ id: 3 }] } },
}
const risultati = (res) => res.data.data.results

// Un componente che chiede la fonte nel suo setup.
function chiedeLaFonte() {
  let fonte = null
  const C = defineComponent({ setup() { fonte = useFonteLetture(); return () => h('div') } })
  return { C, letta: () => fonte }
}

describe('fonteLetture', () => {
  it('1. fuori da un setup vale la fonte dell\'operatore', () => {
    expect(useFonteLetture()).toBe(FONTE_OPERATORE)
  })

  it('2. dentro un componente senza fornitore vale la fonte dell\'operatore', () => {
    const { C, letta } = chiedeLaFonte()
    monta(C)
    expect(letta()).toBe(FONTE_OPERATORE)
  })

  it('3. la fonte pubblica legge il modulo arrivato DOPO, nella forma API', async () => {
    let modulo = null
    const fonte = fonteIscrizione(() => modulo)
    expect(risultati(await fonte.lookupStati())).toEqual([])
    modulo = MODULO
    expect(risultati(await fonte.lookupStati())).toEqual(MODULO.stati)
    expect(risultati(await fonte.lookupProvince())).toEqual(MODULO.province)
    expect(risultati(await fonte.lookupTipiSoggettoDettaglio())).toEqual(MODULO.nature)
  })

  it('4. per natura: tipi di indirizzo e forme giuridiche; natura sconosciuta = vuoto', async () => {
    const fonte = fonteIscrizione(() => MODULO)
    expect(risultati(await fonte.lookupTipiIndirizzoNatura(12))).toEqual(MODULO.per_natura[12].tipi_indirizzo)
    expect(risultati(await fonte.lookupFormeGiuridiche(12))).toEqual([{ id: 3 }])
    expect(risultati(await fonte.lookupFormeGiuridiche(99))).toEqual([])
  })

  it('5. le ricerche vanno agli endpoint anonimi', async () => {
    const fonte = fonteIscrizione(() => MODULO)
    expect(await fonte.searchComuni('rom')).toBe('comuni')
    expect(iscrizione.cercaComuniIscrizione).toHaveBeenCalledWith('rom')
  })

  it('6. la fonte pubblica non ha gli aiuti che rivelano chi esiste', () => {
    const fonte = fonteIscrizione(() => MODULO)
    expect(fonte.generaCF).toBeNull()
    expect(fonte.validaCFPIVA).toBeNull()
    expect(fonte.checkIndirizzoDuplicato).toBeNull()
    expect(fonte.lookupTipiIndirizzoTipoRuolo).toBeNull()
  })

  it('7. indirizzo duplicato senza la lettura: nessuna chiamata, nessun avviso', async () => {
    let duplicato = null
    const C = defineComponent({ setup() { duplicato = useIndirizzoDuplicato(); return () => h('div') } })
    monta(C, {}, { provide: { [CHIAVE_FONTE_LETTURE]: fonteIscrizione(() => MODULO) } })
    await duplicato.checkDuplicato({ stradario_id: 7 })
    expect(anagrafiche.checkIndirizzoDuplicato).not.toHaveBeenCalled()
    expect(duplicato.indirizzoWarnings.value).toEqual([])
  })
})
