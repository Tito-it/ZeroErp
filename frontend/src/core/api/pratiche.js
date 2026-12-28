// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la ricerca di una pratica, per chi non sta in `pratiche`: il
//        collegamento di un evento dell'agenda (`PraticaLookup`).
// ------------------------------------------------------------
import api from '../api'

export function cercaPratiche({ emittenteFiscaleId, testo, limit = 20 }) {
  return api.get('/pratiche/', {
    params: { emittente_fiscale_id: emittenteFiscaleId, search: testo, limit, offset: 0 },
  })
}
