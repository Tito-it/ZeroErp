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
