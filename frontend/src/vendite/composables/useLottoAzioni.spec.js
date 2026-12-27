// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Fissa la regola di proposta del kebab della lista lotti
//        (`verbiPlausibili`): i verbi di stato vengono da `azioni_permesse`
//        della riga — i passaggi che l'operatore può fare, letti dal DB
//        (brief-modello-documento-vendita §15.14) — e non dal codice dello
//        stato. Gli esempi sono quelli del pgTAP del team DB.
// Note: dipendenze finte: qui si prova la regola, non le chiamate.
//
// Indice test:
//   1) EMESSA senza concessione: `azioni_permesse` vuoto -> nessun verbo di stato
//   2) EMESSA con concessione: numera e riporta in bozza
//   3) DRAFT: annulla accanto al verbo di pipeline
//   4) campo assente (riga vecchia) -> nessun verbo di stato (fail-closed)
//   5) chiave senza verbo nel frontend, o di pipeline -> non diventa una voce
//   6) `ristampabile`: la ristampa resta, non è un passaggio di stato
//   7) senza `ristampabile` niente ristampa, qualunque sia il codice dello stato
//   8) esito di annulla e riporta in lavorazione: le fatture conservate si
//      dicono, ciascuno con la sua frase; senza, il messaggio di sempre
//   9) «togli dal giro»: bozze e conservate sommate sulle uscite, i documenti
//      riaperti contati una volta e mai se sono usciti anche loro
//  10) senza conservate la frase in più non c'è
//  11) esito parziale: il consuntivo delle uscite E il motivo del primo rifiuto
//  12) tutti rifiutati: solo il motivo, nessun consuntivo a zero
//  13) «togli la fattura»: eliminata, oppure conservata vuota con la sua frase;
//      i conti assenti valgono zero
// ------------------------------------------------------------

import { describe, it, expect, vi } from 'vitest'

vi.mock('vue-i18n', () => ({ useI18n: () => ({ t: (k, p) => (p ? `${k} ${JSON.stringify(p)}` : k), te: () => false }) }))
vi.mock('../../core/composables/useApiHandler', () => ({
  useApiHandler: () => ({ execute: (fn) => fn(), loading: false }),
}))
vi.mock('../../core/composables/useChiaveGesto', () => ({
  useChiaveGesto: () => ({ invia: (_dati, chiama) => chiama({}), azzera: vi.fn() }),
}))
vi.mock('../../stores/auth', () => ({ useAuthStore: () => ({}) }))
// La conferma accetta subito: qui si prova l'esito, non il dialog.
let conferma = null
vi.mock('../../core/composables/useConfirmAction', () => ({
  useConfirmAction: () => ({ confirmAction: ({ onAccept }) => { conferma = onAccept() } }),
}))
const success = vi.fn()
vi.mock('../../core/composables/useNotify', () => ({ useNotify: () => ({ success }) }))
const resetLottoDraft = vi.fn()
const riportaLottoADraft = vi.fn()
vi.mock('../api/lotti', () => ({
  resetLottoDraft: (...a) => resetLottoDraft(...a),
  riportaLottoADraft: (...a) => riportaLottoADraft(...a),
}))
vi.mock('../../core/bersaglioGesto', () => ({ azioniDaBersagli: vi.fn() }))

const { useLottoAzioni } = await import('./useLottoAzioni')

// Riga di lotto non congelato, ultimo giro completato: la base di ogni caso.
function riga(campi) {
  return { stato_congela_fiscale: false, stato_lotto: 'COMPLETATO', riaperto: false, ...campi }
}

describe('useLottoAzioni.verbiPlausibili', () => {
  const { verbiPlausibili } = useLottoAzioni()

  it('1) EMESSA senza concessione: nessun verbo di stato', () => {
    expect(verbiPlausibili(riga({ stato_doc_fiscale_codice: 'EMESSA', azioni_permesse: [] })))
      .toEqual([])
  })

  it('2) EMESSA con concessione: numera e riporta in bozza', () => {
    expect(verbiPlausibili(riga({
      stato_doc_fiscale_codice: 'EMESSA', azioni_permesse: ['numera', 'riporta_a_draft'],
    }))).toEqual(['numera', 'riporta_a_draft'])
  })

  it('3) DRAFT: annulla accanto al verbo di pipeline', () => {
    expect(verbiPlausibili(riga({ stato_doc_fiscale_codice: 'DRAFT', azioni_permesse: ['annulla'] })))
      .toEqual(['avanza_step', 'annulla'])
  })

  it('4) campo assente: nessun verbo di stato (fail-closed)', () => {
    expect(verbiPlausibili(riga({ stato_doc_fiscale_codice: 'EMESSA' }))).toEqual([])
    expect(verbiPlausibili(riga({ stato_doc_fiscale_codice: 'DRAFT' }))).toEqual(['avanza_step'])
  })

  it('5) chiave sconosciuta o di pipeline: non diventa una voce', () => {
    expect(verbiPlausibili(riga({
      stato_doc_fiscale_codice: 'EMESSA', azioni_permesse: ['passaggio_nuovo', 'rilancia_step', 'numera'],
    }))).toEqual(['numera'])
  })

  it('6) ristampabile: la ristampa resta', () => {
    expect(verbiPlausibili(riga({
      stato_doc_fiscale_codice: 'DEFINITIVA', stato_congela_fiscale: true, azioni_permesse: [],
      ristampabile: true,
    }))).toEqual(['ristampa'])
  })

  // ⛔ Il codice dello stato non decide più: lo dice la riga.
  it('7) senza ristampabile niente ristampa', () => {
    expect(verbiPlausibili(riga({
      stato_doc_fiscale_codice: 'DEFINITIVA', stato_congela_fiscale: true, azioni_permesse: [],
    }))).toEqual([])
  })
})

describe('useLottoAzioni — le fatture che il reset non elimina', () => {
  it.each([
    ['annulla', resetLottoDraft, 'reset_esito'],
    ['riporta_a_draft', riportaLottoADraft, 'riporta_draft_esito'],
  ])('8) %s: le conservate si dicono solo se ci sono', async (verbo, api, chiave) => {
    const { esegui } = useLottoAzioni()
    const messaggio = async (res) => {
      api.mockResolvedValue(res)
      esegui(18204, verbo)
      await conferma
      return success.mock.calls.at(-1)[0]
    }
    expect(await messaggio({ deleted_fatture: 1, fatture_conservate: 2 }))
      .toContain(`vendite.lotti.${chiave}_conservate {"n":2}`)
    expect(await messaggio({ deleted_fatture: 1, fatture_conservate: 0 }))
      .not.toContain('_conservate')
  })
})

describe('useLottoAzioni.testoEsclusione — il consuntivo di «togli dal giro»', () => {
  const { testoEsclusione } = useLottoAzioni()
  const uscita = (gruppo, campi) => ({
    gruppo_escluso: gruppo, fatture_cancellate: 0, fatture_conservate: 0, gruppi_riaperti: [], ...campi,
  })
  const rifiuto = { gruppo_key: 'KO:1', codice: 'E_LOTTO_DOC_NON_IN_ERRORE', messaggio: 'Non è in errore.' }

  it('9) somma bozze e conservate; i riaperti si contano una volta', () => {
    const testo = testoEsclusione({
      ok: 2,
      totale: 2,
      falliti: [],
      usciti: [
        uscita('A', { fatture_cancellate: 1, fatture_conservate: 1, gruppi_riaperti: ['B', 'C'] }),
        uscita('B', { fatture_cancellate: 1, fatture_conservate: 1, gruppi_riaperti: ['A', 'C'] }),
      ],
    })
    expect(testo).toBe(
      'vendite.lotti.gruppo_escludi_esito {"n":2,"fatture":2,"riaperti":1}'
      + ' vendite.lotti.reset_esito_conservate {"n":2}',
    )
  })

  it('10) senza conservate resta il solo esito', () => {
    expect(testoEsclusione({ ok: 1, totale: 1, falliti: [], usciti: [uscita('A', { fatture_cancellate: 1 })] }))
      .toBe('vendite.lotti.gruppo_escludi_esito {"n":1,"fatture":1,"riaperti":0}')
  })

  it('11) parziale: il consuntivo e il motivo del primo rifiuto', () => {
    expect(testoEsclusione({
      ok: 1, totale: 2, falliti: [rifiuto], usciti: [uscita('A', { fatture_conservate: 1 })],
    })).toBe(
      'vendite.lotti.gruppo_escludi_esito {"n":1,"fatture":0,"riaperti":0}'
      + ' vendite.lotti.reset_esito_conservate {"n":1}'
      + ' vendite.lotti.gruppo_escludi_non_usciti {"ko":1,"totale":2,"motivo":"Non è in errore."}',
    )
  })

  it('12) tutti rifiutati: solo il motivo', () => {
    expect(testoEsclusione({ ok: 0, totale: 1, falliti: [rifiuto], usciti: [] }))
      .toBe('vendite.lotti.gruppo_escludi_non_usciti {"ko":1,"totale":1,"motivo":"Non è in errore."}')
  })
})

describe('useLottoAzioni.testoEliminazioneFattura — l\'esito di «togli la fattura»', () => {
  const { testoEliminazioneFattura } = useLottoAzioni()

  it.each([
    ['eliminata', { fatture_conservate: 0, updated_attivita: 3, riemesse_attivita: 2 },
      'vendite.lotti.reset_fattura_esito {"attivita":3,"riemesse":2}'],
    ['conservata', { fatture_conservate: 1, updated_attivita: 3, riemesse_attivita: 2 },
      'vendite.lotti.reset_fattura_esito_conservata {"attivita":3,"riemesse":2}'],
    ['conti assenti', {}, 'vendite.lotti.reset_fattura_esito {"attivita":0,"riemesse":0}'],
  ])('13) %s', (_caso, res, atteso) => {
    expect(testoEliminazioneFattura(res)).toBe(atteso)
  })
})
