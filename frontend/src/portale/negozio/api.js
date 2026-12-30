// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: le chiamate del negozio dell'area clienti, lato cliente
//        (docs/it/backend/portale/manual/api_negozio.md).
// ------------------------------------------------------------
import api from '../../core/api'

const BASE = '/portale/negozio'
const cliente = (id) => `${BASE}/clienti/${id}`

export function listClientiNegozio() {
  return api.get(`${BASE}/clienti/`)
}

export function listCategorie(clienteId) {
  return api.get(`${cliente(clienteId)}/categorie/`)
}

// params: search, categoria_id, limit, offset.
export function listArticoli(clienteId, params) {
  return api.get(`${cliente(clienteId)}/articoli/`, { params })
}

export function getArticolo(clienteId, articoloId) {
  return api.get(`${cliente(clienteId)}/articoli/${articoloId}/`)
}

export function listIndirizziConsegna(clienteId) {
  return api.get(`${cliente(clienteId)}/indirizzi-consegna/`)
}

export function getCarrello(clienteId) {
  return api.get(`${cliente(clienteId)}/carrello/`)
}

// ⭐ `quantita` e' quella FINALE, non un'aggiunta; zero toglie la riga. Senza
//    `uom_id` vale l'unita' predefinita dell'articolo.
export function mettiNelCarrello(clienteId, articoloId, payload) {
  return api.put(`${cliente(clienteId)}/carrello/articoli/${articoloId}/`, payload)
}

// payload: { origine, indirizzo_id }, da `listIndirizziConsegna`.
export function scegliConsegna(clienteId, payload) {
  return api.put(`${cliente(clienteId)}/carrello/consegna/`, payload)
}

export function chiediPrezzo(clienteId, rigaId) {
  return api.post(`${cliente(clienteId)}/carrello/righe/${rigaId}/chiedi-prezzo/`, {})
}

// payload: { carrello_id, versione, totale_visto }, come l'ultima lettura a video.
export function confermaCarrello(clienteId, payload) {
  return api.post(`${cliente(clienteId)}/carrello/conferma/`, payload)
}

export function listOrdini(params) {
  return api.get(`${BASE}/ordini/`, { params })
}

export function getOrdine(ordineId) {
  return api.get(`${BASE}/ordini/${ordineId}/`)
}
