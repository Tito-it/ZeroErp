// Pinia store per la consultazione log email (sola lettura).
//
// ⭐ Dal 2026-09-18 la lista e' `createListaStore`: era uno store scritto a mano
//    su `useListaEmptyStateFetch` con la copia del `buildParams`. Qui resta
//    solo cio' che e' di dominio — il dettaglio corrente (`currentLog`), che il
//    drawer legge dallo store e non dal valore di ritorno.

import { ref } from 'vue'
import { createListaStore } from '../../core/stores/createListaStore'
import { defaultFiltroDataDaString } from '../../core/utils/date'
import { listEmailLogs, getEmailLog } from '../api/amministrazione'
import { storeDellaScheda } from '../../core/stores/storeDellaScheda'

// ⭐ UNO STORE PER SCHEDA (2026-12-08, giro 5 di
//    brief-fe-content-tab-piu-schede-stessa-pagina, gruppo 3): due schede
//    della pagina hanno due liste coi loro filtri. La vista lo chiama
//    `{ diCasa: true }` (gli ultimi filtri della pagina, D8). ⛔ Fuori da un
//    setup da' errore: v. `storeDellaScheda`.
export const useEmailLogsStore = storeDellaScheda('amm-email-logs', (id) => createListaStore(id, {
  fetchPage: listEmailLogs,
  // Parte piena: e' un registro, non una ricerca.
  startsEmpty: false,
  filterDefaults: {
    stato: null,
    // Floor temporale standard delle liste (oggi-60gg al 1° del mese,
    // `feedback_filtro_data_liste`). ⚠️ Fino al 2026-09-18 questo store si
    // calcolava a mano «30 giorni fa»: era l'unica lista con date fuori dalla
    // regola, e la regola dice che il calcolo NON si riscrive nello store.
    data_da: defaultFiltroDataDaString(),
    data_a: null,
  },
  // ⭐ Nessun ordinamento di partenza qui (residuo di BE25 (2) di
  //    brief-db-revisione-ui): lo dichiara il preset della lista, il backend
  //    lo applica e lo dice in `meta.ordinamento`, da cui la tabella accende
  //    l'intestazione.
  // Il ripiego del verso, quando `order_by` arriva senza verso.
  orderDirDefault: 'desc',
  extend: () => {
    const currentLog = ref(null)
    const loadingDetail = ref(false)

    // Scopo: carica il dettaglio nello store (il drawer legge `currentLog`).
    async function fetchDetail(id) {
      loadingDetail.value = true
      try {
        const res = await getEmailLog(id)
        currentLog.value = res.data.data
      } finally {
        loadingDetail.value = false
      }
    }

    return { currentLog, loadingDetail, fetchDetail }
  },
}))
