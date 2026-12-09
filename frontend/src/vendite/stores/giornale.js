// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Store Pinia del giornale TRASVERSALE degli eventi (pezzo G
//        dell'osservabilita'): `createListaStore` con i filtri della
//        whitelist del backend.
// ------------------------------------------------------------
//
// ⭐ Un registro: parte pieno e si legge dal piu' recente. `search` esiste
//    solo perche' `useSearchTable` ci scrive: il backend non ha ricerca
//    testuale.
// ⚠️ `gravita` viaggia come CSV (`ERROR` | `ERROR,WARN`): e' il valore che
//    l'interruttore «solo errori» scrive (`bindToggle`, on/off), non un
//    booleano — il backend legge la lista di gravita'.
// ⚠️ `filo` e' la porta del DEEP-LINK dal registro degli errori tecnici
//    (`?tx_id=`): la view lo legge in `onActivated` e lo scrive qui.

import { defineStore } from 'pinia'
import { ref } from 'vue'
import { useListaStoreCore } from '../../core/composables/useListaStoreCore'
import { defaultFiltroDataDaString } from '../../core/utils/date'
import { listGiornale } from '../api/giornale'
import { storeDellaScheda } from '../../core/stores/storeDellaScheda'

// I due valori dell'interruttore «solo errori»: acceso = i soli ERROR
// (col NULL, che il backend include), spento = anche gli avvisi.
export const GRAVITA_SOLO_ERRORI = 'ERROR'
export const GRAVITA_CON_AVVISI = 'ERROR,WARN'

// ⚠️ `defineStore` + `useListaStoreCore` e non `createListaStore`: il
//    contatore delle ritirate lo scrive `onPayload`, che deve chiudere su un
//    ref nato PRIMA del core — la forma di `distintaRighe`.
// ⭐ UNO STORE PER SCHEDA (2026-12-08, giro 5 di
//    brief-fe-content-tab-piu-schede-stessa-pagina, gruppo 3): due schede
//    della pagina hanno due liste coi loro filtri. La vista lo chiama
//    `{ diCasa: true }` (gli ultimi filtri della pagina, D8). ⛔ Fuori da un
//    setup da' errore: v. `storeDellaScheda`.
export const useGiornaleStore = storeDellaScheda('vendite-giornale', (id) => defineStore(
  id,
  () => {
    // Quante segnalazioni RITIRATE il perimetro sta nascondendo (dal BE):
    // senza, «nessun errore» e «tre errori, tutti superati» si leggono uguali.
    const ritirateCount = ref(0)

    const base = useListaStoreCore({
      fetchPage: listGiornale,
      startsEmpty: false,
      filterDefaults: {
        gravita: GRAVITA_SOLO_ERRORI,
        registro: null,
        entity_type: null,
        filo: null,
        // Floor temporale standard delle liste (`feedback_filtro_data_liste`):
        // e' consultazione, non coda di lavoro.
        data_da: defaultFiltroDataDaString(),
        data_a: null,
      },
      // ⭐ Nessun ordinamento di partenza qui (residuo di BE25 (2) di
      //    brief-db-revisione-ui): lo dichiara il preset della lista, il backend
      //    lo applica e lo dice in `meta.ordinamento`, da cui la tabella accende
      //    l'intestazione.
      // Il ripiego del verso, quando `order_by` arriva senza verso.
      orderDirDefault: 'desc',
      onPayload: (payload) => { ritirateCount.value = payload.ritirate_count ?? 0 },
    })

    function reset() {
      base.reset()
      ritirateCount.value = 0
    }

    return { ...base, reset, ritirateCount }
  },
  { userScoped: true },
))
