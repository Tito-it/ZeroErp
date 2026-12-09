// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Il BB dei vocabolari a codice fisso dell'anagrafica: i codici delle
//        colonne del DB, e la parola di un codice in lettura.
//
// Indice test:
//   1) le terne portano i codici delle colonne del DB, ciascuno con la sua chiave
//   2) `etichettaCodice`: la parola; vuoto → null; codice sconosciuto → grezzo
// ------------------------------------------------------------
import { describe, expect, it } from 'vitest'
import {
  destinatarioFeOptions,
  etichettaCodice,
  liquidazioneOptions,
  sessoOptions,
  socioUnicoOptions,
} from './vocabolariAnagrafici'

const t = (k) => `«${k}»`

describe('vocabolariAnagrafici', () => {
  it('1) i codici delle colonne del DB, con la loro chiave', () => {
    expect(sessoOptions(t)).toEqual([
      { label: '«common.sesso_m»', value: 'M' },
      { label: '«common.sesso_f»', value: 'F' },
      { label: '«common.sesso_x»', value: 'X' },
    ])
    expect(socioUnicoOptions(t).map(o => o.value)).toEqual(['SU', 'SM'])
    expect(liquidazioneOptions(t).map(o => o.value)).toEqual(['LN', 'LS'])
    expect(destinatarioFeOptions(t).map(o => o.value)).toEqual(['P', 'C'])
  })

  it('2) la parola di un codice, il vuoto, lo sconosciuto', () => {
    expect(etichettaCodice(liquidazioneOptions(t), 'LS')).toBe('«dati_societari.liq_si»')
    for (const vuoto of [null, undefined, '']) {
      expect(etichettaCodice(sessoOptions(t), vuoto)).toBeNull()
    }
    expect(etichettaCodice(socioUnicoOptions(t), 'ZZ')).toBe('ZZ')
  })
})
