// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Il presidio delle FAMIGLIE del documento interno (`FAMIGLIE`):
//        ogni famiglia dichiara TUTTO cio' che i componenti unici (lista,
//        dialog, drawer, form di riga) leggono — e le chiavi i18n costruite
//        dalla radice della famiglia esistono nei locales VERI, in it e en.
// Note: ⭐ E' il presidio di Q-1 (una implementazione, una configurazione per
//       famiglia): il giorno in cui nasce una famiglia, o una proprieta'
//       nuova, il rosso arriva da qui e non da un `undefined` nel render.
//       ⛔ Le chiavi `${f.i18n}.<foglia>` sono un punto cieco di
//       `check_i18n_keys` (costruite dinamicamente): senza questo spec, una
//       famiglia senza la sua riga nei locales mostrerebbe la CHIAVE a video.
// ------------------------------------------------------------

import { describe, it, expect } from 'vitest'

import it_ from '../locales/it.json'
import en from '../locales/en.json'
import { TAB_ENTITIES } from '../core/constants'
import { NAV_ICONS } from '../core/navigation'
import {
  FAMIGLIA, FAMIGLIE, SORGENTI_MOVIMENTO, STATI_DOCUMENTO_INTERNO, latiUbicazioneAttivi,
} from './vocabolari'

const LOCALES = { it: it_, en }

// Le proprieta' che i componenti LEGGONO da una famiglia. Aggiungerne una qui
// vuol dire che un componente ha cominciato a leggerla.
const PROPRIETA = [
  'codice', 'singolare', 'rotta', 'listaCodice', 'listaRigheCodice', 'i18n',
  'campoQta', 'qtaZeroAmmessa', 'qtaMin', 'conMotivo', 'conDescrizione',
  'haPiano', 'tabEntity', 'filtroMovimenti', 'sorgente', 'icona', 'magazzini',
  'ubicazioni', 'haCosto',
]

// Le foglie i18n costruite da `${f.i18n}.` nei componenti (lista, dialog,
// drawer). Una foglia nuova nel codice si aggiunge qui.
const FOGLIE_I18N = [
  'titolo_singolare', 'nuovo', 'search_placeholder', 'aperto', 'eliminato',
  'conferma_elimina', 'nessuna_riga', 'data_aiuto', 'magazzino_aiuto',
]

function risolvi(locale, chiave) {
  return chiave.split('.').reduce(
    (o, k) => (o != null && typeof o === 'object' ? o[k] : undefined),
    locale,
  )
}

describe('FAMIGLIE — ogni famiglia dichiara tutto cio\' che i componenti leggono', () => {
  it('le famiglie sono quelle di FAMIGLIA, e il codice e\' la chiave', () => {
    expect(Object.keys(FAMIGLIE).sort()).toEqual(Object.values(FAMIGLIA).sort())
    for (const [codice, f] of Object.entries(FAMIGLIE)) expect(f.codice).toBe(codice)
  })

  it.each(Object.values(FAMIGLIE))('$codice: tutte le proprieta\', nessuna undefined', (f) => {
    for (const p of PROPRIETA) {
      expect(f[p], `FAMIGLIE.${f.codice}.${p}`).not.toBeUndefined()
    }
    expect(Object.isFrozen(f)).toBe(true)
  })

  it.each(Object.values(FAMIGLIE))('$codice: i valori che il backend pretende', (f) => {
    // La quantita' ha il nome FISICO della colonna (types.py del backend).
    expect(['qta_contata', 'qta_delta', 'qta']).toContain(f.campoQta)
    // Il segmento di URL e il codice di lista sono coerenti con la famiglia.
    expect(f.listaCodice).toBe(`magazzino.${f.codice}`)
    expect(f.rotta).toBe(`magazzino-${f.codice}`)
    expect(f.i18n).toBe(`magazzino.${f.codice}`)
    // La chiave cross-tab viene dall'enum, mai un literal.
    expect(Object.values(TAB_ENTITIES)).toContain(f.tabEntity)
    // La sorgente dei movimenti e' una di quelle dichiarate.
    expect(SORGENTI_MOVIMENTO).toContain(f.sorgente)
    // Il filtro del registro ha la forma `<singolare>_id`.
    expect(f.filtroMovimenti).toBe(`${f.singolare}_id`)
    // L'icona e' una voce di NAV_ICONS (quella della voce di menu).
    expect(NAV_ICONS[f.icona], `NAV_ICONS.${f.icona}`).toMatch(/^pi pi-/)
  })

  it.each(Object.values(FAMIGLIE))('$codice: i lati, come `Lato` di famiglie.py del backend', (f) => {
    expect(f.magazzini.length).toBeGreaterThan(0)
    expect(f.ubicazioni.length).toBe(f.magazzini.length)
    // Ogni lato di ubicazione e' di un lato di magazzino della famiglia, e
    // nello stesso ordine: il primo e' la PARTENZA.
    f.ubicazioni.forEach((l, i) => expect(l.magazzino).toBe(f.magazzini[i]))
    for (const l of [...f.magazzini, ...f.ubicazioni]) {
      expect(Object.isFrozen(l)).toBe(true)
      expect(l.colonna).toMatch(/^(magazzino|ubicazione)_id(_[a-z]+)?$/)
    }
  })

  it('le famiglie differiscono dove il DB le distingue, e SOLO li\'', () => {
    const inv = FAMIGLIE[FAMIGLIA.INVENTARI]
    const rett = FAMIGLIE[FAMIGLIA.RETTIFICHE]
    const trasf = FAMIGLIE[FAMIGLIA.TRASFERIMENTI]
    expect(inv.haPiano).toBe(true)
    expect(rett.haPiano).toBe(false)
    expect(inv.conMotivo).toBe(false)
    expect(rett.conMotivo).toBe(true)
    expect(inv.conDescrizione).toBe(true)
    expect(rett.conDescrizione).toBe(false)
    expect(inv.campoQta).not.toBe(rett.campoQta)
    // La regola della quantita' segue il CHECK: contata >= 0, delta <> 0.
    expect(inv.qtaZeroAmmessa).toBe(true)
    expect(inv.qtaMin).toBe(0)
    expect(rett.qtaZeroAmmessa).toBe(false)
    expect(rett.qtaMin).toBeNull()
    // Il trasferimento: quantita' positiva, niente costo ne' piano, due lati
    // con i nomi delle colonne del DB.
    expect(trasf.qtaZeroAmmessa).toBe(false)
    expect(trasf.qtaMin).toBe(0)
    expect([inv.haCosto, rett.haCosto, trasf.haCosto]).toEqual([true, true, false])
    expect(trasf.haPiano || trasf.conMotivo || trasf.conDescrizione).toBe(false)
    expect(trasf.magazzini.map((l) => l.colonna)).toEqual(['magazzino_id_from', 'magazzino_id_to'])
    expect(trasf.ubicazioni.map((l) => l.colonna)).toEqual(['ubicazione_id_da', 'ubicazione_id_a'])
    expect(inv.magazzini.map((l) => l.colonna)).toEqual(['magazzino_id'])
    expect(rett.ubicazioni.map((l) => l.colonna)).toEqual(['ubicazione_id'])
  })

  it('la riga chiede l\'ubicazione di un lato solo se il SUO magazzino usa ubicazioni', () => {
    const trasf = FAMIGLIE[FAMIGLIA.TRASFERIMENTI]
    const soloArrivo = { magazzino_from_usa_ubicazioni: false, magazzino_to_usa_ubicazioni: true }
    expect(latiUbicazioneAttivi(trasf, soloArrivo).map((l) => l.colonna)).toEqual(['ubicazione_id_a'])
    expect(latiUbicazioneAttivi(FAMIGLIE[FAMIGLIA.INVENTARI], { magazzino_usa_ubicazioni: true })
      .map((l) => l.colonna)).toEqual(['ubicazione_id'])
    expect(latiUbicazioneAttivi(trasf, null)).toEqual([])
  })
})

describe('FAMIGLIE — le chiavi i18n costruite dalla radice esistono in it e en', () => {
  for (const [lang, locale] of Object.entries(LOCALES)) {
    it.each(Object.values(FAMIGLIE))(`$codice (${lang})`, (f) => {
      for (const foglia of FOGLIE_I18N) {
        const chiave = `${f.i18n}.${foglia}`
        expect(typeof risolvi(locale, chiave), `${chiave} manca in ${lang}`).toBe('string')
      }
      // Le chiavi costruite fuori dalla radice: dal nome della quantita', dai
      // lati e dal singolare (il chip del registro dei movimenti).
      const costruite = [
        ...['campo', 'aiuto'].map((p) => `magazzino.documenti_interni.riga.${p}_${f.campoQta}`),
        ...f.magazzini.map((l) => `magazzino.documenti_interni.${l.etichetta}`),
        ...f.ubicazioni.map((l) => `magazzino.documenti_interni.riga.${l.etichetta}`),
        `magazzino.movimenti.filtro_documento_${f.singolare}`,
        `nav_menu.magazzino.${f.codice}`,
      ]
      for (const chiave of costruite) {
        expect(typeof risolvi(locale, chiave), `${chiave} manca in ${lang}`).toBe('string')
      }
    })
  }
})

describe('STATI_DOCUMENTO_INTERNO — lo specchio del CHECK', () => {
  // Lo stesso vocabolario che il backend pinna su `chk_mag_inventari_stato`
  // (`STATI_DOCUMENTO_INTERNO` in magazzino_service.py): se uno dei due si
  // muove, il lettore umano trova qui l'altra meta'.
  it('sono i quattro stati della matrice, nell\'ordine del ciclo di vita', () => {
    expect([...STATI_DOCUMENTO_INTERNO]).toEqual(['DRAFT', 'CONFIRM', 'POSTED', 'CANCEL'])
  })
})
