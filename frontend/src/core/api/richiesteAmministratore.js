// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: API della richiesta all'amministratore
//        (docs/it/backend/pratiche/manual/api_richieste_amministratore.md).
//        Sta in `core`: la usano il toast degli errori e la home, che le
//        richieste le legge dall'agenda (`./agenda`).
// ------------------------------------------------------------
import api from '../api'

const BASE = '/pratiche/richieste-amministratore'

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
