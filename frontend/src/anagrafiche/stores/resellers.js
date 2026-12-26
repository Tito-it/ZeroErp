// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Store Pinia dei RESELLER (`anagrafiche.resellers`): lista, dettaglio,
//        nascita, PATCH di descrizione, attivo e ritiro. Factory
//        `createCrudStore`, come i vettori.
// Note: brief-db-reseller §6.5 punto 4. Una riga per soggetto e azienda: la
//       lista mostra quelli delle aziende del perimetro (RLS del DB).
// ------------------------------------------------------------

import { createReseller, getReseller, listResellers, updateReseller } from '../api/anagrafiche'
import { createCrudStore } from '../../core/stores/createCrudStore'
import { storeDellaScheda } from '../../core/stores/storeDellaScheda'
import { TAB_ENTITIES } from '../../core/constants'

// ⭐ UNO STORE PER SCHEDA, come i vettori: la vista lo chiama `{ diCasa: true }`.
export const useResellersStore = storeDellaScheda('anagrafiche-resellers', (id) => createCrudStore(id, {
  api: { list: listResellers, detail: getReseller, create: createReseller, update: updateReseller },
  tabEntity: TAB_ENTITIES.RESELLER,
  filterDefaults: { attivo: null },
  gateKeys: ['attivo'],
}))
