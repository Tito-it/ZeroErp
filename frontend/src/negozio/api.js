// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il negozio dell'area clienti dal lato dell'operatore, area `shop`
//        (docs/it/backend/shop/manual/api_negozio_operatore.md).
// ------------------------------------------------------------
import api from '../core/api'

const RICHIESTE = '/negozio/richieste-prezzo'

export function listRichiestePrezzo(params = {}) {
  return api.get(`${RICHIESTE}/`, { params })
}

// payload: { prezzo, valido_fino }, il prezzo per unita' della riga, senza IVA.
export function rispondiRichiestaPrezzo(rigaId, payload) {
  return api.post(`${RICHIESTE}/${rigaId}/rispondi/`, payload)
}

export function rifiutaRichiestaPrezzo(rigaId, motivo) {
  return api.post(`${RICHIESTE}/${rigaId}/rifiuta/`, { motivo })
}

export function ripartiAvvisoPrezzo(rigaId) {
  return api.post(`${RICHIESTE}/${rigaId}/riparti-avviso/`, {})
}

// ── La vetrina: gli articoli in vendita e le categorie ─────────────────────
const VETRINA = '/negozio/vetrina'
const CATEGORIE = '/negozio/categorie'

export function listVetrina(params = {}) {
  return api.get(`${VETRINA}/`, { params })
}

// ⭐ Scrive lo stato FINALE della coppia (articolo, azienda): la riga nasce o
//    si aggiorna. payload: { articolo_id, vendibile, omaggio, categoria_ids,
//    generale, emittente_soggetto_ruolo_id }. Senza `categoria_ids` le
//    categorie restano; senza azienda vale quella su cui si sta lavorando.
export function scriviVendibile(payload) {
  return api.put(`${VETRINA}/`, payload)
}

export function listCategorie(params = {}) {
  return api.get(`${CATEGORIE}/`, { params })
}

// payload: { codice, descrizione, ordine, attivo, generale }.
export function creaCategoria(payload) {
  return api.post(`${CATEGORIE}/`, payload)
}

// payload: { codice, descrizione, ordine, attivo }. L'azienda non si cambia.
export function modificaCategoria(categoriaId, payload) {
  return api.put(`${CATEGORIE}/${categoriaId}/`, payload)
}

// Le categorie accese fra cui scegliere per una riga in vendita.
// params: { generale } per la riga comune, { emittente_soggetto_ruolo_id } per
// la riga di un'azienda che c'e' gia'; senza, l'azienda su cui si sta lavorando.
export function listCategorieSceglibili(params = {}) {
  return api.get(`${CATEGORIE}/sceglibili/`, { params })
}
