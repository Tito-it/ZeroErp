// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Lo store della lista delle PORTE di un'azienda
//        (`anagrafiche.emittenti_fiscali_porte`, lista 116), consumato da
//        `EmittenteFiscalePorteDrawer` attraverso `ListaConFormInline`
//        (brief-db-accessi-area-clienti §5.14.6 punto 2, 2026-12-04: prima una
//        `DataTable` grezza sulla collezione intera).
// Note: ⭐ Il padre (`padreId`) e' l'azienda (PK dell'emittente), nel path.
//       ⭐ Padre COMPOSTO (`emittenteParam`): la lista ha
//       `perimetro_emittente = t`, e il SUPER_ADMIN su «tutti gli emittenti»
//       la vedrebbe sbarrata. L'emittente del padre la scioglie nella
//       configurazione (`emittente_esplicito`); in query la view lo ignora,
//       perche' l'azienda e' gia' nel path.
//       ⭐ Uno store PER ISTANZA del drawer (`storePerIstanza`).
// ------------------------------------------------------------

import { defineStore } from 'pinia'
import { useListaStoreCore } from '../../core/composables/useListaStoreCore'
import { storePerIstanza } from '../../core/stores/storePerIstanza'
import { listEmittentePorte } from '../api/emittentiFiscali'

export const useEmittentiFiscaliPorteStore = storePerIstanza(
  'amministrazione-emittenti-fiscali-porte',
  (id) => defineStore(id, () => useListaStoreCore({
    fetchPage: listEmittentePorte,
    parentField: 'padreId',
    emittenteParam: 'emittente_fiscale_id',
    // L'azienda e' gia' scelta quando il drawer si apre.
    startsEmpty: false,
  }), { userScoped: true }),
)
