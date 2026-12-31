// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: come il negozio scrive prezzi e forniture. ⛔ Nessun calcolo: prezzi,
//        IVA e totali arrivano dal backend, qui si sceglie quale mostrare.
// ------------------------------------------------------------
import { formatCurrency, formatQuantita, QTA_MAX_DECIMALI } from '../../core/utils/format'

// Un prezzo unitario puo' avere piu' di due decimali (una vite da € 0,0125):
// arrotondato a due direbbe un prezzo che non e' quello dell'ordine.
const DECIMALI_PREZZO = 6

export function formatPrezzo(valore) {
  return formatCurrency(valore, { maximumFractionDigits: DECIMALI_PREZZO })
}

// Scopo: il prezzo di una voce per questo cliente. Al privato con l'IVA,
//        all'azienda senza (D-FE-4): i due numeri ci sono sempre entrambi.
export function prezzoDellaVoce(voce, ivaInclusa) {
  return ivaInclusa ? voce.prezzo_con_iva : voce.imponibile
}

// I separatori con cui `formatQuantita` scrive un numero.
const [, DECIMALE] = formatQuantita(1.5)
const MIGLIAIA = DECIMALE === ',' ? '.' : ','
const CON_MIGLIAIA = new RegExp(`^[1-9]\\d{0,2}(\\${MIGLIAIA}\\d{3})+(\\${DECIMALE}\\d*)?$`)

// Scopo: la quantita' scritta a mano, o NaN. Virgola e punto valgono tutti e due
//        da decimale, tranne il separatore delle migliaia messo al suo posto:
//        «1.500» e' millecinquecento, «0.125» un ottavo.
// Scopo: una quantita' dopo un conto, coi decimali che una quantita' puo' avere.
// ⚠️ 0,1 + 0,2 non fa 0,3: senza arrotondare arriverebbe al backend una
//    quantita' con troppi decimali.
export function quantitaPulita(n) {
  return Number(Number(n).toFixed(QTA_MAX_DECIMALI))
}

export function leggiQuantita(testo) {
  const grezzo = testo.trim()
  if (!grezzo) return NaN
  const senzaMigliaia = CON_MIGLIAIA.test(grezzo) ? grezzo.replaceAll(MIGLIAIA, '') : grezzo
  return Number(senzaMigliaia.replace(',', '.'))
}

// Scopo: il nome di una fornitura: «Commercio, Via Roma 1». L'indirizzo puo'
//        mancare.
export function nomeFornitura(voce) {
  return [voce?.utility_descrizione, voce?.fornitura_indirizzo].filter(Boolean).join(', ')
}
