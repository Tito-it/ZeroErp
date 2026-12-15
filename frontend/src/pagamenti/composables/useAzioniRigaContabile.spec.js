// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Il presidio delle azioni di riga di una riga contabile — una sede
//        per il drawer e per la coda (FE-4, D20): quale voce, da dove, spenta
//        con quale motivo, e quali voci sotto una distinta registrata.
// Note: ⛔ Le chiavi di `VERBO_TRANSIZIONE_RIGA` sono valori di una mappa, non
//       `t('…')`: `check_i18n_keys` non le vede. Qui si leggono i locales
//       VERI (it e en) con un `useI18n` finto, come in `etichette.spec.js`:
//       un refuso in una chiave mostrerebbe «Porta a …» al posto del verbo
//       senza nessun rosso.
//       I collaboratori sono mockati: conferma, handler API e client — qui si
//       prova la COSTRUZIONE delle voci, non il giro HTTP.
// ------------------------------------------------------------

import { describe, it, expect, vi } from 'vitest'

import it_ from '../../locales/it.json'
import en from '../../locales/en.json'

const LOCALES = { it: it_, en }
let lingua = 'it'

// Scopo: risolve `a.b.c` nel JSON della lingua corrente; `undefined` se manca.
function risolvi(chiave) {
  return chiave.split('.').reduce(
    (o, k) => (o != null && typeof o === 'object' ? o[k] : undefined),
    LOCALES[lingua],
  )
}

vi.mock('vue-i18n', () => ({
  useI18n: () => ({
    te: (chiave) => typeof risolvi(chiave) === 'string',
    t: (chiave, params = {}) => {
      const testo = risolvi(chiave)
      if (typeof testo !== 'string') return chiave
      return testo.replace(/\{(\w+)\}/g, (m, k) => (k in params ? String(params[k]) : m))
    },
  }),
}))
vi.mock('../../core/composables/useApiHandler', () => ({
  useApiHandler: () => ({ execute: vi.fn(async (fn) => fn()) }),
}))
vi.mock('../../core/composables/useConfirmAction', () => ({
  useConfirmAction: () => ({ confirmAction: vi.fn() }),
}))
// ⭐ Il registro delle azioni di riga, finto: il motivo viene dalle colonne
//    che il registro nomina, e qui la riga porta le stesse colonne della vista
//    `vw_vendite_contabili_righe_azioni`.
const COLONNE_REGISTRO = {
  ABBINA_RIGA_CONTABILE: ['lavorazione_blocco_reason', 'lavorazione_blocco_reason_key'],
  CAMBIA_STATO_RIGA_CONTABILE: ['lavorazione_blocco_reason', 'lavorazione_blocco_reason_key'],
  MODIFICA_RIGA_CONTABILE: ['modifica_blocco_reason', 'modifica_blocco_reason_key'],
  RIPENSA_RIGA_CONTABILE: ['ripensamento_blocco_reason', 'ripensamento_blocco_reason_key'],
  CHIUDI_SCARTO_RIGA_CONTABILE: ['chiusura_scarto_blocco_reason', 'chiusura_scarto_blocco_reason_key'],
}
vi.mock('../../core/composables/useAzioneRiga', () => ({
  useAzioneRiga: (codice) => {
    const [col, chiave] = COLONNE_REGISTRO[codice]
    const motivo = (r) => (r?.[col] ? (risolvi(r[chiave]) ?? r[col]) : undefined)
    return { motivo, bloccata: (r) => Boolean(motivo(r)), pronta: { value: true } }
  },
}))
vi.mock('../api/pagamenti', () => ({
  cambiaStatoRiga: vi.fn(),
  eliminaRiga: vi.fn(),
}))

const {
  VERBO_TRANSIZIONE_RIGA, useAzioniRigaContabile, useAzioniRigaRegistrata,
} = await import('./useAzioniRigaContabile')

// Il catalogo e la matrice come li consegna il backend dopo D20-e (strada b).
const STATI = [
  { codice_interno: 'DA_ABBINARE', descrizione: 'Da abbinare', is_final: false },
  { codice_interno: 'ABBINATA', descrizione: 'Abbinata', is_final: false },
  { codice_interno: 'SOSPESA', descrizione: 'Sospesa', is_final: false },
  { codice_interno: 'SCARTATA', descrizione: 'Scartata', is_final: false },
  { codice_interno: 'POSTATA', descrizione: 'Registrata', is_final: true },
]
const MATRICE = {
  DA_ABBINARE: ['ABBINATA', 'SOSPESA', 'SCARTATA'],
  ABBINATA: ['SOSPESA'],
  SOSPESA: ['DA_ABBINARE', 'ABBINATA', 'SCARTATA'],
  SCARTATA: ['SOSPESA'],
  POSTATA: [],
}

// Scopo: una fabbrica con i default del caso «distinta aperta, non readonly».
function fabbrica(over = {}) {
  const onAbbina = vi.fn()
  const ricarica = vi.fn()
  const azioni = useAzioniRigaContabile({
    statiRiga: () => STATI,
    transizioniRiga: () => MATRICE,
    testataDi: () => ({ registrata: false }),
    readonly: () => false,
    onAbbina,
    ricarica,
    ...over,
  })
  return { ...azioni, onAbbina, ricarica }
}

const riga = (stato, extra = {}) => ({ id: 1, stato_codice: stato, importo: 10, ...extra })
// Le colonne con cui la vista delle azioni spegne la lavorazione e la modifica.
const spenta = (motivo) => ({
  lavorazione_blocco_reason: motivo,
  lavorazione_blocco_reason_key: `pagamenti.righe.lavora_reason.${motivo.toLowerCase()}`,
})
const nonModificabile = (motivo, chiave) => ({
  modifica_blocco_reason: motivo, modifica_blocco_reason_key: chiave,
})
const chiavi = (voci) => voci.map((v) => v.key)
const voce = (voci, key) => voci.find((v) => v.key === key)

describe('useAzioniRigaContabile — le voci vengono dalla matrice', () => {
  it('su una DA_ABBINARE: Abbina, Sospendi, Scarta — e ABBINATA non e\' un «porta a»', () => {
    lingua = 'it'
    const { buildRowActions } = fabbrica()
    const voci = buildRowActions(riga('DA_ABBINARE'))
    expect(chiavi(voci)).toEqual(['abbina', 'stato-SOSPESA', 'stato-SCARTATA'])
    expect(voce(voci, 'abbina').disabled).toBe(false)
    expect(voce(voci, 'stato-SOSPESA').label).toBe('Sospendi')
    expect(voce(voci, 'stato-SCARTATA').label).toBe('Scarta')
  })

  it('su una SOSPESA: Riporta da abbinare e Scarta, con Abbina acceso', () => {
    lingua = 'it'
    const { buildRowActions } = fabbrica()
    const voci = buildRowActions(riga('SOSPESA'))
    expect(chiavi(voci)).toEqual(['abbina', 'stato-DA_ABBINARE', 'stato-SCARTATA'])
    expect(voce(voci, 'stato-DA_ABBINARE').label).toBe('Riporta da abbinare')
  })

  it('da SCARTATA il verbo e\' «Riprendi» (la coppia vince sullo stato di arrivo) e Abbina e\' spento col motivo', () => {
    lingua = 'it'
    const { buildRowActions } = fabbrica()
    const voci = buildRowActions(riga('SCARTATA'))
    expect(voce(voci, 'stato-SOSPESA').label).toBe('Riprendi')
    const abbina = voce(voci, 'abbina')
    expect(abbina.disabled).toBe(true)
    expect(abbina.tooltip).toBe(risolvi('pagamenti.abbina.non_da_questo_stato'))
  })

  it('su una ABBINATA si RI-abbina (D20-e): Abbina acceso, resta solo la sospensione', () => {
    const { buildRowActions } = fabbrica()
    const voci = buildRowActions(riga('ABBINATA'))
    expect(chiavi(voci)).toEqual(['abbina', 'stato-SOSPESA'])
    expect(voce(voci, 'abbina').disabled).toBe(false)
  })

  it('«Elimina» c\'e\' solo dove il contenuto si lavora, spento dal database', () => {
    const { buildRowActions } = fabbrica({ conElimina: true })
    const bloccata = riga('ABBINATA', {
      can_eliminare: false,
      elimina_blocco_reason: 'DISTINTA_VALIDATA',
      elimina_blocco_reason_key: 'pagamenti.righe.elimina_reason.distinta_validata',
    })
    const elimina = voce(buildRowActions(bloccata), 'elimina')
    expect(elimina.disabled).toBe(true)
    expect(elimina.tooltip).toBe(risolvi('pagamenti.righe.elimina_reason.distinta_validata'))
    expect(voce(buildRowActions(riga('ABBINATA', { can_eliminare: true })), 'elimina').disabled).toBe(false)
  })
})

describe('useAzioniRigaContabile — i fatti della testata cambiano le voci', () => {
  // ⭐ Giro 2b (Q20 (a)): sotto una distinta registrata le righe NON si
  //    modificano, si ripensano. Abbina e transizioni restano a video spenti
  //    col motivo; «Ripensa» e «Chiudi lo scarto» arrivano dal registro.
  it('sotto una distinta REGISTRATA abbina e transizioni sono spenti, e compaiono Ripensa e Chiudi lo scarto', () => {
    lingua = 'it'
    const onRipensa = vi.fn()
    const onChiudiScarto = vi.fn()
    const { buildRowActions } = fabbrica({
      testataDi: () => ({ registrata: true }),
      onRipensa,
      onChiudiScarto,
    })
    const voci = buildRowActions(riga('SCARTATA', spenta('DISTINTA_REGISTRATA')))
    expect(chiavi(voci)).toEqual(['abbina', 'stato-SOSPESA', 'ripensa', 'chiudi-scarto'])
    for (const v of voci.filter((x) => x.key.startsWith('stato-') || x.key === 'abbina')) {
      expect(v.disabled).toBe(true)
      expect(v.tooltip).toBe(risolvi('pagamenti.righe.lavora_reason.distinta_registrata'))
    }
    const ripensa = voce(voci, 'ripensa')
    expect(ripensa.disabled).toBe(false)
    expect(ripensa.action).toBe('registra_distinta')
    ripensa.command()
    expect(onRipensa).toHaveBeenCalledWith(expect.objectContaining({ id: 1 }))
    const chiudi = voce(voci, 'chiudi-scarto')
    expect(chiudi.action).toBe('registra_distinta')
    chiudi.command()
    expect(onChiudiScarto).toHaveBeenCalledWith(expect.objectContaining({ id: 1 }))
  })

  it('Ripensa e Chiudi lo scarto si spengono col motivo del registro', () => {
    lingua = 'it'
    const { buildRowActions } = fabbrica({
      testataDi: () => ({ registrata: true }),
      onRipensa: vi.fn(),
      onChiudiScarto: vi.fn(),
    })
    const voci = buildRowActions(riga('POSTATA', {
      ripensamento_blocco_reason: 'GIA_RIPENSATA',
      ripensamento_blocco_reason_key: 'pagamenti.righe.ripensa_reason.gia_ripensata',
      chiusura_scarto_blocco_reason: 'NON_SCARTATA',
      chiusura_scarto_blocco_reason_key: 'pagamenti.righe.chiudi_scarto_reason.non_scartata',
    }))
    expect(voce(voci, 'ripensa').disabled).toBe(true)
    expect(voce(voci, 'ripensa').tooltip).toBe(risolvi('pagamenti.righe.ripensa_reason.gia_ripensata'))
    expect(voce(voci, 'chiudi-scarto').disabled).toBe(true)
    expect(voce(voci, 'chiudi-scarto').tooltip).toBe(risolvi('pagamenti.righe.chiudi_scarto_reason.non_scartata'))
  })

  it('senza i callback (la coda) Ripensa e Chiudi lo scarto non ci sono', () => {
    const { buildRowActions } = fabbrica({
      testataDi: () => ({ registrata: true }),
    })
    const voci = buildRowActions(riga('SCARTATA'))
    expect(voce(voci, 'ripensa')).toBeUndefined()
    expect(voce(voci, 'chiudi-scarto')).toBeUndefined()
  })

  // ⭐ Giro 3: annullata, validata, registrata le distingue il REGISTRO, e qui
  //    nessuna bandiera della testata spegne piu' niente.
  it('sotto una distinta annullata tutto e\' spento col motivo del registro', () => {
    lingua = 'it'
    const { buildRowActions } = fabbrica({ onModifica: vi.fn(), conElimina: true })
    const chiave = 'pagamenti.righe.lavora_reason.distinta_annullata'
    const voci = buildRowActions(riga('SOSPESA', { ...spenta('DISTINTA_ANNULLATA'), ...nonModificabile('DISTINTA_ANNULLATA', chiave) }))
    for (const v of voci.filter((x) => x.key !== 'elimina')) {
      expect(v.disabled, v.key).toBe(true)
      expect(v.tooltip).toBe(risolvi(chiave))
    }
    expect(voce(voci, 'ripensa')).toBeUndefined()
  })

  it('sotto una distinta validata si abbina ancora, ma non si corregge', () => {
    lingua = 'it'
    const { buildRowActions } = fabbrica({ onModifica: vi.fn() })
    const chiave = 'pagamenti.righe.modifica_reason.distinta_validata'
    const voci = buildRowActions(riga('SOSPESA', nonModificabile('DISTINTA_VALIDATA', chiave)))
    expect(voce(voci, 'modifica').disabled).toBe(true)
    expect(voce(voci, 'modifica').tooltip).toBe(risolvi(chiave))
    expect(voce(voci, 'abbina').disabled).toBe(false)
    expect(voce(voci, 'stato-SCARTATA').disabled).toBe(false)
  })

  it('in bozza «Modifica» e\' accesa e apre la riga; senza il callback (la coda) non c\'e\'', () => {
    const onModifica = vi.fn()
    const r = riga('DA_ABBINARE')
    const modifica = voce(fabbrica({ onModifica }).buildRowActions(r), 'modifica')
    expect(modifica.disabled).toBe(false)
    modifica.command()
    expect(onModifica).toHaveBeenCalledWith(r)
    expect(voce(fabbrica().buildRowActions(r), 'modifica')).toBeUndefined()
  })

  it('il motivo del registro vince su quello della matrice: «Riprendi» non e\' un rimedio', () => {
    lingua = 'it'
    const voci = fabbrica().buildRowActions(riga('SCARTATA', spenta('DISTINTA_GENERATA')))
    expect(voce(voci, 'abbina').tooltip).toBe(risolvi('pagamenti.righe.lavora_reason.distinta_generata'))
  })

  it('il cestino dell\'annullata dice il motivo della check del database', () => {
    lingua = 'it'
    const { buildRowActions } = fabbrica({
      testataDi: () => ({ registrata: false }),
      conElimina: true,
    })
    const elimina = voce(buildRowActions(riga('DA_ABBINARE', {
      can_eliminare: false,
      elimina_blocco_reason: 'DISTINTA_ANNULLATA',
      elimina_blocco_reason_key: 'pagamenti.righe.elimina_reason.distinta_annullata',
    })), 'elimina')
    expect(elimina.disabled).toBe(true)
    expect(elimina.tooltip).toBe(risolvi('pagamenti.righe.elimina_reason.distinta_annullata'))
  })

  it('in sola lettura non c\'e\' nessuna voce: e\' un permesso, si nasconde', () => {
    const { buildRowActions } = fabbrica({ readonly: () => true })
    expect(buildRowActions(riga('DA_ABBINARE'))).toEqual([])
  })
})

// L'elenco degli incassi da risolvere usa la fabbrica da sola: la riga non ha
// `stato_codice` ne' le colonne del ripensamento (la vista tiene gia' le sole
// righe che si ripensano).
describe('useAzioniRigaRegistrata — i due gesti, senza la testata', () => {
  const daAttribuire = {
    contabile_riga_id: 7,
    situazione: 'DA_ATTRIBUIRE',
    chiusura_scarto_blocco_reason: 'NON_SCARTATA',
    chiusura_scarto_blocco_reason_key: 'pagamenti.righe.chiudi_scarto_reason.non_scartata',
  }

  it('sul denaro da attribuire Ripensa e\' acceso, Chiudi lo scarto spento col motivo', () => {
    lingua = 'it'
    const onRipensa = vi.fn()
    const { azioniRigaRegistrata } = useAzioniRigaRegistrata({ onRipensa, onChiudiScarto: vi.fn() })
    const voci = azioniRigaRegistrata(daAttribuire)
    expect(chiavi(voci)).toEqual(['ripensa', 'chiudi-scarto'])
    expect(voci.map((v) => v.action)).toEqual(['registra_distinta', 'registra_distinta'])
    expect(voce(voci, 'ripensa').disabled).toBe(false)
    voce(voci, 'ripensa').command()
    expect(onRipensa).toHaveBeenCalledWith(daAttribuire)
    expect(voce(voci, 'chiudi-scarto').disabled).toBe(true)
    expect(voce(voci, 'chiudi-scarto').tooltip)
      .toBe(risolvi('pagamenti.righe.chiudi_scarto_reason.non_scartata'))
  })

  it('sulla scartata aperta sono accesi tutti e due', () => {
    const { azioniRigaRegistrata } = useAzioniRigaRegistrata({ onRipensa: vi.fn(), onChiudiScarto: vi.fn() })
    const voci = azioniRigaRegistrata({
      contabile_riga_id: 8, situazione: 'NON_NOSTRO', chiusura_scarto_blocco_reason: null,
    })
    expect(voci.every((v) => v.disabled === false)).toBe(true)
  })
})

// ⛔ Le compone il DATABASE (`fn_check_riga_contabile_{lavorabile,modificabile}`),
//    quindi nessun `t('…')` le nomina: senza la chiave l'operatore leggerebbe
//    il codice macchina del motivo.
const MOTIVI_DEL_DB = {
  lavora_reason: ['distinta_registrata', 'distinta_annullata', 'non_attiva', 'distinta_generata'],
  modifica_reason: ['distinta_non_manuale', 'distinta_validata'],
}

describe('useAzioniRigaContabile — le chiavi dei verbi esistono nei locales veri', () => {
  for (const l of Object.keys(LOCALES)) {
    it(`i motivi del registro risolvono in ${l}`, () => {
      lingua = l
      for (const [gruppo, motivi] of Object.entries(MOTIVI_DEL_DB)) {
        for (const m of motivi) {
          expect(typeof risolvi(`pagamenti.righe.${gruppo}.${m}`), `${gruppo}.${m}`).toBe('string')
        }
      }
    })
  }
  for (const l of Object.keys(LOCALES)) {
    it(`ogni verbo di VERBO_TRANSIZIONE_RIGA risolve in ${l}`, () => {
      lingua = l
      for (const [coppia, chiave] of Object.entries(VERBO_TRANSIZIONE_RIGA)) {
        expect(typeof risolvi(chiave), `${coppia} → ${chiave} manca in ${l}`).toBe('string')
      }
    })
  }
})
