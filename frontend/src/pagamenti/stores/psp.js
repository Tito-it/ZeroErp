// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Store Pinia dei PSP (`anagrafiche.psp`, gestiti in Pagamenti): lista,
//        dettaglio, nascita, PATCH di descrizione e attivo. Factory
//        `createCrudStore`.
// Note: T13 di brief-db-revisione-anagrafiche (§31.9). La lista parte vuota
//       come quella dei fornitori; il filtro `attivo` e' facoltativo.
// ------------------------------------------------------------

import { createPsp, getPsp, listPsp, updatePsp } from '../api/pagamenti'
import { createCrudStore } from '../../core/stores/createCrudStore'
import { TAB_ENTITIES } from '../../core/constants'

export const usePspStore = createCrudStore('pagamenti-psp', {
  api: { list: listPsp, detail: getPsp, create: createPsp, update: updatePsp },
  tabEntity: TAB_ENTITIES.PSP,
  filterDefaults: { attivo: null },
  gateKeys: ['attivo'],
})
