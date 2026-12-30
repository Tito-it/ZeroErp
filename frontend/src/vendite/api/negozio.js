// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il negozio dell'area clienti dal lato dell'operatore
//        (docs/it/backend/vendite/manual/api_negozio_operatore.md).
// ------------------------------------------------------------
import api from '../../core/api'

const RICHIESTE = '/vendite/negozio/richieste-prezzo'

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
