// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: le chiamate delle fatture dell'area clienti, lato cliente
//        (docs/it/backend/portale/manual/api_fatture.md).
// Note: ⭐ Nessuna prende il cliente: le fatture sono di tutte le forniture
//       della persona, e il backend la legge dalla sessione.
// ------------------------------------------------------------
import api from '../../core/api'

const BASE = '/portale/fatture'

// Quanto resta da pagare e quanto e' scaduto, per valuta, col giorno a cui
// valgono: `{ alla_data, valute: [{ valuta_codice, da_pagare, scaduto, a_credito }] }`.
export function getFattureTotali() {
  return api.get(`${BASE}/totali/`)
}

// params: filtro (TUTTE, DA_PAGARE, SCADUTE), data_da, data_a (la data della
// fattura, estremi compresi), limit, offset.
export function listFatture(params) {
  return api.get(`${BASE}/`, { params })
}

export function getFattura(fatturaId) {
  return api.get(`${BASE}/${fatturaId}/`)
}

// Il PDF di una fattura, quando c'e' (`pdf_disponibile`). La rotta non lo
// produce: senza stampa risponde `E_SHOP_PDF_NON_DISPONIBILE`.
export function scaricaFatturaPdf(fatturaId) {
  return api.get(`${BASE}/${fatturaId}/pdf/`, { responseType: 'blob' })
}

// «Mandami la fattura per mail». Rende `fattura_id` e i quattro campi `mail_*`
// gia' aggiornati: la mail la prepara un processo, al giro dopo.
export function chiediFatturaPerMail(fatturaId) {
  return api.post(`${BASE}/${fatturaId}/chiedi-mail/`, {})
}
