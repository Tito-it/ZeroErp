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
//  14) «Dichiara inviate» si propone su ogni riga, in coda, qualunque sia lo
//      stato: la voce del kebab porta il permesso che la nasconde
//  15) l'esito conta le fatture che il verbo ha reso, non quelle del lotto
//  16) al click dalla lista decide la capability fresca: spenta -> il motivo e
//      nessuna chiamata; sparita -> «non più disponibile» e la lista si ricarica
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
const warn = vi.fn()
vi.mock('../../core/composables/useNotify', () => ({ useNotify: () => ({ success, warn }) }))
const resetLottoDraft = vi.fn()
const riportaLottoADraft = vi.fn()
const dichiaraLottoInviato = vi.fn()
const getLotto = vi.fn()
vi.mock('../api/lotti', () => ({
  dichiaraLottoInviato: (...a) => dichiaraLottoInviato(...a),
  getLotto: (...a) => getLotto(...a),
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
  // «Dichiara inviate» sta su ogni riga (caso 14): qui si guardano gli altri.
  const verbiPlausibili = (row) => useLottoAzioni().verbiPlausibili(row).filter((k) => k !== 'dichiara_inviate')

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

describe('useLottoAzioni — «Dichiara inviate» sul lotto', () => {
  it('14) si propone su ogni riga, in coda, col permesso che la nasconde', () => {
    const { verbiPlausibili, azioniRiga } = useLottoAzioni()
    const righe = [
      riga({ stato_doc_fiscale_codice: 'DRAFT', azioni_permesse: ['annulla'] }),
      riga({ stato_doc_fiscale_codice: 'EMESSA', azioni_permesse: [] }),
      riga({ stato_doc_fiscale_codice: 'DEFINITIVA', stato_congela_fiscale: true, ristampabile: true }),
      // Riga vecchia, senza i campi: il permesso e il verdetto stanno altrove.
      {},
    ]
    righe.forEach((r) => expect(verbiPlausibili(r).at(-1)).toBe('dichiara_inviate'))

    const voce = azioniRiga({ id: 7, ...righe[2] }).find((a) => a.key === 'dichiara_inviate')
    expect(voce).toMatchObject({
      label: 'vendite.lotti.azione_dichiara_inviate',
      action: 'dichiara_fatture_inviate',
      severity: 'warn',
    })
    // Sola lettura: nessuna voce, nemmeno questa.
    expect(azioniRiga({ id: 7, ...righe[2] }, { readonly: true })).toEqual([])
  })

  it('15) l\'esito conta le fatture rese dal verbo', async () => {
    const { esegui } = useLottoAzioni()
    const messaggio = async (res) => {
      dichiaraLottoInviato.mockResolvedValue(res)
      esegui(7, 'dichiara_inviate')
      await conferma
      return success.mock.calls.at(-1)[0]
    }
    // Due dichiarate ora: le già inviate del lotto non ci sono.
    expect(await messaggio({ lotto_id: 7, fatture: [{ fattura_id: 1 }, { fattura_id: 2 }] }))
      .toBe('vendite.lotti.dichiara_inviate_esito {"n":2}')
    expect(dichiaraLottoInviato).toHaveBeenLastCalledWith(7, {})
    expect(await messaggio({ lotto_id: 7 })).toBe('vendite.lotti.dichiara_inviate_esito {"n":0}')
  })

  it('16) dalla lista decide la capability fresca', async () => {
    const onDone = vi.fn()
    const { eseguiVerificato } = useLottoAzioni({ onDone })
    const dettaglio = (azioni) => ({ id: 7, capabilities: { available_actions: azioni } })
    dichiaraLottoInviato.mockClear()

    // Spenta: il motivo del database, e nessuna chiamata.
    getLotto.mockResolvedValue(dettaglio([{
      key: 'dichiara_inviate',
      enabled: false,
      reasons: [{ reason: 'NIENTE_DA_DICHIARARE', reason_key: 'vendite.lotti.azione_reason.niente_da_dichiarare_inviato' }],
    }]))
    await eseguiVerificato(7, 'dichiara_inviate')
    expect(warn).toHaveBeenLastCalledWith('NIENTE_DA_DICHIARARE')
    expect(dichiaraLottoInviato).not.toHaveBeenCalled()

    // Sparita (il permesso tolto nel frattempo): si avvisa e si ricarica.
    getLotto.mockResolvedValue(dettaglio([]))
    await eseguiVerificato(7, 'dichiara_inviate')
    expect(warn).toHaveBeenLastCalledWith('vendite.lotti.azione_non_piu_disponibile')
    expect(onDone).toHaveBeenCalledTimes(1)
    expect(dichiaraLottoInviato).not.toHaveBeenCalled()

    // Accesa: si arriva alla conferma, e da lì al verbo.
    getLotto.mockResolvedValue(dettaglio([{ key: 'dichiara_inviate', enabled: true, reasons: [] }]))
    dichiaraLottoInviato.mockResolvedValue({ lotto_id: 7, fatture: [{ fattura_id: 1 }] })
    await eseguiVerificato(7, 'dichiara_inviate')
    await conferma
    expect(dichiaraLottoInviato).toHaveBeenCalledTimes(1)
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
