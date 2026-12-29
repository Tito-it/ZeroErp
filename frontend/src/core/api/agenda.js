// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: API dell'agenda dell'operatore
//        (docs/it/backend/pratiche/manual/api_agenda.md).
//        Sta in `core`: la legge il pannello laterale.
// ------------------------------------------------------------
import api from '../api'

// Scopo: `{ vista, vista_reparto_disponibile, conteggi, count, results }`.
export function getAgenda(params = {}) {
  return api.get('/pratiche/agenda/', { params })
}

// Gli eventi: `dal` e `al` obbligatori, al massimo un anno.
const EVENTI = '/pratiche/agenda/eventi'

export function getEventiAgenda(params) {
  return api.get(`${EVENTI}/`, { params })
}

export function creaEventoAgenda(payload) {
  return api.post(`${EVENTI}/`, payload)
}

// ⚠️ Riscrive tutto: `payload` porta ogni campo, `null` per quelli vuoti.
export function riscriviEventoAgenda(uid, payload) {
  return api.put(`${EVENTI}/${uid}/`, payload)
}

// `serie_continua` falso: era l'ultima data, e l'evento non c'e' piu'.
export function saltaDataEventoAgenda(uid, giorno) {
  return api.post(`${EVENTI}/${uid}/salta/`, { giorno })
}

export function eliminaEventoAgenda(uid) {
  return api.delete(`${EVENTI}/${uid}/`)
}
