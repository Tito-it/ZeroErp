// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Store Pinia dei VETTORI (`anagrafiche.vettori`): lista, dettaglio,
//        nascita, PATCH di descrizione e attivo. Factory `createCrudStore`.
// Note: T13 di brief-db-revisione-anagrafiche (§31.9). La lista parte vuota
//       come quella dei fornitori; il filtro `attivo` e' facoltativo.
// ------------------------------------------------------------

import { createVettore, getVettore, listVettori, updateVettore } from '../api/anagrafiche'
import { createCrudStore } from '../../core/stores/createCrudStore'
import { storeDellaScheda } from '../../core/stores/storeDellaScheda'
import { TAB_ENTITIES } from '../../core/constants'

// ⭐ UNO STORE PER SCHEDA (2026-12-08, giro 5 di
//    brief-fe-content-tab-piu-schede-stessa-pagina, gruppo 1): due schede della
//    pagina hanno due liste coi loro filtri. La vista lo chiama `{ diCasa: true }`
//    (gli ultimi filtri della pagina, D8). ⛔ Fuori da un setup da' errore:
//    v. `storeDellaScheda`.
export const useVettoriStore = storeDellaScheda('anagrafiche-vettori', (id) => createCrudStore(id, {
  api: { list: listVettori, detail: getVettore, create: createVettore, update: updateVettore },
  tabEntity: TAB_ENTITIES.VETTORE,
  filterDefaults: { attivo: null },
  gateKeys: ['attivo'],
}))
