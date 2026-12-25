// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// ------------------------------------------------------------
// Scopo: Store della lista dei recuperi di numeri fatti (lista configurabile
//        `vendite.recuperi_numeri`, brief-db-fattura-numerata-non-inviata
//        §13.2 K-20). Sola lista: un recupero non si crea e non si modifica
//        da qui (`createListaStore`).
//
// ⭐ Parte PIENA (`startsEmpty: false`) e senza floor temporale: e' una
//    traccia, e un recupero di sei mesi fa e' proprio quello che si viene a
//    cercare. L'ordinamento di partenza lo applica il backend (dal piu'
//    recente).
// ⭐ Uno store per scheda (`storeDellaScheda`): la vista lo dichiara
//    `{ diCasa: true }`. ⛔ Fuori da un setup da' errore.

import { createListaStore } from '../../core/stores/createListaStore'
import { storeDellaScheda } from '../../core/stores/storeDellaScheda'
import { listRecuperiNumeri } from '../api/recuperiNumeri'

export const useRecuperiNumeriStore = storeDellaScheda('vendite-recuperi-numeri', (id) => createListaStore(id, {
  fetchPage: listRecuperiNumeri,
  startsEmpty: false,
  orderDirDefault: 'desc',
}))
