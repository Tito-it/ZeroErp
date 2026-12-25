// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// ------------------------------------------------------------
// Scopo: Client API della LISTA DEI RECUPERI DI NUMERI FATTI — la traccia di
//        chi ha liberato quali numeri, quando e perche'
//        (brief-db-fattura-numerata-non-inviata §13.2 K-20, §13.6).
//        Contratto BE: apps/vendite/api/views_recupero_numeri.py
//        (vista `vendite.vw_recuperi_numeri`).
//
// ⚠️ Sola lettura: il GESTO del recupero vive sotto il registro di
//    numerazione (`amministrazione/api/recuperoNumeri.js`), e il pulsante della
//    lista lo apre da un punto di estensione. Qui c'e' cio' che
//    quel gesto lascia scritto.

import api from '../../core/api'

// GET /vendite/registri/recuperi-numeri/?search=&order_by=&order_dir=&limit=&offset=
// Elenco paginato. Nessun filtro oltre la ricerca: le colonne cercate le
// dichiara il catalogo della lista (`ricerca_full`).
export function listRecuperiNumeri(params) {
  return api.get('/vendite/registri/recuperi-numeri/', { params })
}

// GET /vendite/registri/recuperi-numeri/export/?formato=csv|xlsx&<stessi parametri>
// Export della STESSA lista (`vendite.recuperi_numeri`): colonne, ordine e
// visibilita' dalla configurazione dell'operatore.
// ⚠️ `formato`, non `format`: quest'ultimo e' magic per DRF.
export function exportRecuperiNumeri(params = {}) {
  return api.get('/vendite/registri/recuperi-numeri/export/', {
    params,
    responseType: 'blob',
  })
}
