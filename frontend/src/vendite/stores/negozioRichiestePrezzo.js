// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la coda delle richieste di prezzo del negozio (lista 130
//        `shop.richieste_prezzo`). La lista non possiede le richieste: nascono
//        nel carrello del cliente, le decidono i verbi del DB.
// ⭐ Parte dalle richieste in attesa: e' un filtro della schermata, e «tutte»
//    lo spegne. Una coda di lavoro parte piena.
// ------------------------------------------------------------
import { createListaStore } from '../../core/stores/createListaStore'
import { storeDellaScheda } from '../../core/stores/storeDellaScheda'
import { STATO_RICHIESTA_PREZZO } from '../../core/constants'
import { listRichiestePrezzo } from '../api/negozio'

export const useNegozioRichiestePrezzoStore = storeDellaScheda('vendite-negozio-richieste-prezzo', (id) => createListaStore(
  id,
  {
    fetchPage: listRichiestePrezzo,
    filterDefaults: { stato: STATO_RICHIESTA_PREZZO.IN_ATTESA },
    startsEmpty: false,
  },
))
