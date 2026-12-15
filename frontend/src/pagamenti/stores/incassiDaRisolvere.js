// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Store dell'elenco degli INCASSI DA RISOLVERE (lista
//        `pagamenti.incassi_da_risolvere`, vista `vw_incassi_da_risolvere`):
//        il denaro registrato senza fattura e le scartate ancora aperte.
// Note: ⭐ Sola lista: la riga e' della distinta, e i gesti che la risolvono
//       («Ripensa», «Chiudi lo scarto») stanno nei loro dialoghi.
//       ⛔ Nessun floor di data: e' una coda di lavoro, e un incasso vecchio
//       ancora aperto e' proprio quello che si deve vedere.
//       L'ordinamento di partenza lo dichiara il preset della lista.
// ------------------------------------------------------------

import { createListaStore } from '../../core/stores/createListaStore'
import { storeDellaScheda } from '../../core/stores/storeDellaScheda'
import { listIncassiDaRisolvere } from '../api/pagamenti'

export const useIncassiDaRisolvereStore = storeDellaScheda('pagamenti-incassi-da-risolvere', (id) => createListaStore(id, {
  fetchPage: listIncassiDaRisolvere,
  startsEmpty: false,
  filterDefaults: { situazione: null },
  // Il ripiego del verso, quando `order_by` arriva senza verso.
  orderDirDefault: 'desc',
}))
