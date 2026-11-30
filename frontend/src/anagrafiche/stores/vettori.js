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
import { TAB_ENTITIES } from '../../core/constants'

export const useVettoriStore = createCrudStore('anagrafiche-vettori', {
  api: { list: listVettori, detail: getVettore, create: createVettore, update: updateVettore },
  tabEntity: TAB_ENTITIES.VETTORE,
  filterDefaults: { attivo: null },
  gateKeys: ['attivo'],
})
