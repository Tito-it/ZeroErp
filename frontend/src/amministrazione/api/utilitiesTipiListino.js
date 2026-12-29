// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: client API della matrice utility / tipi di listino
//        (config.listini_tipologie_utilities), riservata al SUPER_ADMIN.
// ------------------------------------------------------------

import api from '../../core/api'

const BASE = '/config/utilities-tipi-listino'

// Tutte le coppie utility / tipo di listino, ammesse o no.
export function listUtilitiesTipiListino() {
  return api.get(`${BASE}/`)
}

// Ammette (`attivo: true`) o spegne il tipo per l'utility; risponde la coppia.
export function impostaUtilityTipoListino(utilityId, tipologiaId, attivo) {
  return api.put(`${BASE}/${utilityId}/${tipologiaId}/`, { attivo })
}
