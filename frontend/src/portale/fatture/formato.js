// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: come le pagine delle fatture scrivono importi e giorni. ⛔ Nessun
//        calcolo: residui, scaduto e stato del pagamento arrivano dal backend,
//        qui si sceglie come mostrarli.
// ------------------------------------------------------------
import { displayGiornoEsteso } from '../../core/utils/date'
import { formatCurrency } from '../../core/utils/format'

// I filtri dell'elenco, come li legge il backend (`filtro`).
export const FILTRO = Object.freeze({ TUTTE: 'TUTTE', DA_PAGARE: 'DA_PAGARE', SCADUTE: 'SCADUTE' })
export const FILTRI = Object.freeze([FILTRO.TUTTE, FILTRO.DA_PAGARE, FILTRO.SCADUTE])

// Lo stato del pagamento (`stato_pagamento`, anche di una rata): lo decide il
// database.
export const STATO_PAGAMENTO = Object.freeze({
  DA_PAGARE: 'DA_PAGARE', SCADUTA: 'SCADUTA', PAGATA: 'PAGATA', A_CREDITO: 'A_CREDITO',
})

// Scopo: un importo nella valuta della sua fattura (o della sua riga di
//        totale): la valuta sta sul dato, non si presume.
export function importo(valore, voce) {
  return formatCurrency(valore, { currency: voce.valuta_codice })
}

// Scopo: un credito del cliente come cifra. Il `residuo` di un documento a
//        credito arriva negativo: sotto «A tuo credito» il segno direbbe un
//        debito. Nei totali il backend lo da' gia' in positivo (`a_credito`).
export function credito(valore, voce) {
  return importo(Math.abs(Number(valore)), voce)
}

// Scopo: un giorno per esteso («15 dicembre 2026») o breve («14 gen 2027»).
export function giorno(data, locale, { breve = false } = {}) {
  return displayGiornoEsteso(data, locale, { day: 'numeric', month: breve ? 'short' : 'long', year: 'numeric' })
}

// Scopo: c'e' ancora qualcosa da pagare su questa fattura o rata? Lo dice lo
//        stato, non un confronto fra importi.
export function daPagare(stato) {
  return stato === STATO_PAGAMENTO.DA_PAGARE || stato === STATO_PAGAMENTO.SCADUTA
}
