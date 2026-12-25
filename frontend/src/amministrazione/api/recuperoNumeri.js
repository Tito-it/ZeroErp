// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// ------------------------------------------------------------
// Scopo: Client API della PROCEDURA DI RECUPERO DEI NUMERI di fattura, sotto
//        il registro di numerazione (brief-db-fattura-numerata-non-inviata
//        §13.2 K-12 … K-14). Contratto BE:
//        apps/vendite/api/views_recupero_numeri.py.
//
// ⚠️ Rotte sotto `/vendite/`, client in amministrazione: come
//    `registriNumerazione.js`, il dato e' di vendite e il posto da cui si
//    guarda e' il drawer del registro.
// ⚠️ `anno` e' quello del CONTATORE (0 = numerazione continua) e va sempre
//    mandato; `serie` vuota e' il contatore senza serie.

import api from '../../core/api'
import { listRegistri } from './registriNumerazione'

// GET /vendite/registri/?famiglia_documento=FATTURA — i registri fra cui
// scegliere, quando non si parte dalla riga di un contatore.
// ⚠️ La famiglia qui RESTRINGE L'ELENCO e non decide niente: che la procedura
//    valga per i soli registri di fatture lo stabilisce il database
//    (`vendite.fn_recupero_fatture_contatore`), che su un altro rifiuta
//    comunque. Quando esistera' il predicato sul registro
//    (brief-db-fattura-numerata-non-inviata §13.7 A) il filtro si legge da li'.
// ⚠️ Niente filtro `attivo`: un registro spento puo' avere numeri da liberare.
//    `limit` 200 e' il massimo della rotta.
export function listRegistriRecuperabili() {
  return listRegistri({ famiglia_documento: 'FATTURA', limit: 200, offset: 0 })
}

const base = (registroId) => `/vendite/registri/${registroId}/recupero-numeri`

// GET …/punti/?anno=&serie= — i punti da cui si puo' ripartire, dall'ultimo
// numero all'indietro, cosi' come li da' il database. L'elenco si ferma al
// primo punto non liberabile, che arriva coi suoi `motivi`.
export function getRecuperoPunti(registroId, { anno, serie }) {
  return api.get(`${base(registroId)}/punti/`, { params: { anno, serie: serie || '' } })
}

// GET …/insieme/?anno=&serie=&numero_da= — che cosa libera un punto: lotti,
// fatture, contatori prima e dopo, motivi, avvisi.
// ⚠️ `numero_da` nella risposta e' quello da cui si parte DAVVERO.
export function getRecuperoInsieme(registroId, { anno, serie, numero_da }) {
  return api.get(`${base(registroId)}/insieme/`, {
    params: { anno, serie: serie || '', numero_da },
  })
}

// POST …/ — il gesto. `payload`: { anno, serie, numero_da, motivo,
// fatture_attese }, dove `fatture_attese` sono i `fatture_ids` dell'insieme
// che l'operatore ha davanti.
// ⚠️ `config` porta l'`Idempotency-Key` del GESTO (`useChiaveGesto`).
export function recuperaNumeri(registroId, payload, config = {}) {
  return api.post(`${base(registroId)}/`, payload, config)
}
