// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: quando il toast offre «Chiedi all'amministratore», e che cosa porta
//        nella richiesta.
//
// Indice test:
//  1) il rifiuto riservato con un bersaglio → un pulsante, che apre il dialog
//     con oggetto, codice e primo campo
//  2) niente pulsante: altro codice, nessun bersaglio, chi non e' operatore
// ------------------------------------------------------------
import { describe, expect, it, vi } from 'vitest'

vi.mock('./i18n', () => ({ default: { global: { t: (chiave) => chiave } } }))

const { azioniRichiestaAmministratore, richiestaOggetto, richiestaVisibile } =
  await import('./richiestaAmministratore')

const operatore = { isOperatoreInterno: true }
const rifiuto = {
  codice: 'E_MODIFICA_RISERVATA_AMMINISTRATORE',
  bersagli: [{ tipo: 'PSP', id: '12' }],
  campi: ['attivo'],
}

describe('azioniRichiestaAmministratore', () => {
  it('1) apre il dialog con i dati del rifiuto', () => {
    const azioni = azioniRichiestaAmministratore(rifiuto, operatore)
    expect(azioni).toHaveLength(1)
    azioni[0].esegui()
    expect(richiestaVisibile.value).toBe(true)
    expect(richiestaOggetto.value).toEqual({
      target_tipo: 'PSP', target_chiave: '12', codice_rifiuto: rifiuto.codice, campo: 'attivo',
    })
  })

  it('2) non si offre dove la richiesta non avrebbe senso', () => {
    expect(azioniRichiestaAmministratore({ ...rifiuto, codice: 'E_ALTRO' }, operatore)).toEqual([])
    expect(azioniRichiestaAmministratore({ ...rifiuto, bersagli: [] }, operatore)).toEqual([])
    expect(azioniRichiestaAmministratore(rifiuto, { isOperatoreInterno: false })).toEqual([])
  })
})
