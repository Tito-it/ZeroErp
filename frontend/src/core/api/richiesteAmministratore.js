// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: API della richiesta all'amministratore
//        (docs/it/backend/pratiche/manual/api_richieste_amministratore.md).
//        Sta in `core`: la usano il toast degli errori e la home.
// ------------------------------------------------------------
import api from '../api'

const BASE = '/pratiche/richieste-amministratore'

// Scopo: le richieste di chi chiama, `{ count, results }`.
export function listMieRichieste(params = {}) {
  return api.get(`${BASE}/`, { params })
}

// Scopo: le richieste di ogni azienda (solo `SUPER_ADMIN`).
export function listRichiesteTutteLeAziende(params = {}) {
  return api.get(`${BASE}/tutte-le-aziende/`, { params })
}

export function inviaRichiesta(payload) {
  return api.post(`${BASE}/`, payload)
}

export function ritiraRichiesta(praticaId) {
  return api.post(`${BASE}/${praticaId}/ritira/`, {})
}

export function segnaRispostaLetta(praticaId) {
  return api.post(`${BASE}/${praticaId}/letta/`, {})
}

export function chiudiRichiesta(praticaId, payload) {
  return api.post(`${BASE}/${praticaId}/chiudi/`, payload)
}
