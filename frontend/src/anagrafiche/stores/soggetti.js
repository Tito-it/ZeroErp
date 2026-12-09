// Pinia store per la gestione soggetti (lista, CRUD, dettaglio).
// Pattern lista+CRUD via createCrudStore (regola del 2).

import { listSoggetti, getSoggetto, createSoggetto, updateSoggetto } from '../api/anagrafiche'
import { createCrudStore } from '../../core/stores/createCrudStore'
import { storeDellaScheda } from '../../core/stores/storeDellaScheda'
import { TAB_ENTITIES } from '../../core/constants'

// ⭐ UNO STORE PER SCHEDA (2026-12-08, giro 5 di
//    brief-fe-content-tab-piu-schede-stessa-pagina, gruppo 1): due schede della
//    pagina hanno due liste coi loro filtri. La vista lo chiama `{ diCasa: true }`
//    (gli ultimi filtri della pagina, D8). ⛔ Fuori da un setup da' errore:
//    v. `storeDellaScheda`.
export const useSoggettiStore = storeDellaScheda('anagrafiche-soggetti', (id) => createCrudStore(id, {
  api: { list: listSoggetti, detail: getSoggetto, create: createSoggetto, update: updateSoggetto },
  tabEntity: TAB_ENTITIES.SOGGETTO,
  // `da_verificare`: l'interruttore «solo da verificare» (R-B7-1): acceso =
  // `true`, spento = nessun filtro. E' una ricerca come le altre: apre la lista.
  filterDefaults: { tipo_soggetto_dettaglio_id: null, da_verificare: null },
  gateKeys: ['tipo_soggetto_dettaglio_id', 'da_verificare'],
}))
