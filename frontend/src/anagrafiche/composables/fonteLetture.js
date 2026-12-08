// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Scopo: La FONTE delle letture dei form anagrafici (soggetto, indirizzo,
//        dati societari): i comuni, i CAP, lo stradario, gli stati, le
//        province, le nature, i tipi di indirizzo, le forme giuridiche, e i
//        tre aiuti dell'operatore (genera CF, valida CF/P.IVA, indirizzo
//        duplicato). I form la chiedono con `useFonteLetture()`; chi li
//        ospita la sceglie con `fornisciFonteLetture(fonte)`.
//        - `FONTE_OPERATORE` (il default): le API autenticate di sempre.
//        - `fonteIscrizione(modulo)` (`fonteIscrizione.js`, a parte perche' la
//          vuole solo la pagina pubblica): la pagina ANONIMA dell'iscrizione
//          da se' (brief-db-accessi-area-clienti §5.15.16 A, Tid 2026-12-08).
// Note: ⭐ Ogni lettura rende la STESSA forma della API dell'operatore
//       (`res.data.data.results`, o `{count, results}` per comuni e CAP): i
//       form non sanno quale fonte hanno.
//       ⛔ Una funzione `null` vuol dire «non disponibile», e il form spegne
//       il suo aiuto. La pagina anonima non ha genera CF, valida CF/P.IVA ne'
//       indirizzo duplicato: i due ultimi avvisano dei duplicati, e direbbero
//       a un anonimo chi e' gia' cliente (Tid, 2026-12-08). Gli errori dei
//       dati arrivano dal DB all'invio, col campo.
//       ⚠️ Le funzioni dell'operatore sono INVOLUCRI (`(...a) => f(...a)`),
//       non i riferimenti: un test che finge `../api/anagrafiche` con meta'
//       delle funzioni non cade al caricamento di questo modulo.
// ------------------------------------------------------------
import { hasInjectionContext, inject, provide } from 'vue'
import {
  lookupFormeGiuridiche, lookupTipiIndirizzoNatura, lookupTipiIndirizzoTipoRuolo,
  lookupTipiSoggettoDettaglio, searchComuni, searchStradario, searchStradarioGenerale,
} from '../../core/apiCore'
import {
  checkIndirizzoDuplicato, generaCF, lookupCodiciPostaliByComune, lookupProvince,
  lookupStati, validaCFPIVA,
} from '../api/anagrafiche'

// La chiave dell'inject: esportata per i test, che forniscono una fonte finta.
export const CHIAVE_FONTE_LETTURE = Symbol('fonteLetture')

export const FONTE_OPERATORE = Object.freeze({
  searchComuni: (...a) => searchComuni(...a),
  lookupCodiciPostaliByComune: (...a) => lookupCodiciPostaliByComune(...a),
  searchStradario: (...a) => searchStradario(...a),
  searchStradarioGenerale: (...a) => searchStradarioGenerale(...a),
  lookupStati: (...a) => lookupStati(...a),
  lookupProvince: (...a) => lookupProvince(...a),
  lookupTipiSoggettoDettaglio: (...a) => lookupTipiSoggettoDettaglio(...a),
  lookupTipiIndirizzoNatura: (...a) => lookupTipiIndirizzoNatura(...a),
  lookupTipiIndirizzoTipoRuolo: (...a) => lookupTipiIndirizzoTipoRuolo(...a),
  lookupFormeGiuridiche: (...a) => lookupFormeGiuridiche(...a),
  generaCF: (...a) => generaCF(...a),
  validaCFPIVA: (...a) => validaCFPIVA(...a),
  checkIndirizzoDuplicato: (...a) => checkIndirizzoDuplicato(...a),
})

export function fornisciFonteLetture(fonte) {
  provide(CHIAVE_FONTE_LETTURE, fonte)
}

// Fuori da un setup (un composable provato da solo) vale la fonte dell'operatore.
export function useFonteLetture() {
  return hasInjectionContext() ? inject(CHIAVE_FONTE_LETTURE, FONTE_OPERATORE) : FONTE_OPERATORE
}
