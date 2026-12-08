// Pinia store per la gestione fornitori (lista, creazione, dettaglio, aggiornamento).
// Pattern lista+CRUD via createCrudStore (regola del 2).

import { listFornitori, getFornitore, createFornitore, updateFornitore } from '../api/anagrafiche'
import { createCrudStore } from '../../core/stores/createCrudStore'
import { storeDellaScheda } from '../../core/stores/storeDellaScheda'
import { TAB_ENTITIES } from '../../core/constants'

// ⭐ UNO STORE PER SCHEDA (2026-12-08, giro 5 di
//    brief-fe-content-tab-piu-schede-stessa-pagina, gruppo 1): due schede della
//    pagina hanno due liste coi loro filtri. La vista lo chiama `{ diCasa: true }`
//    (gli ultimi filtri della pagina, D8). ⛔ Fuori da un setup da' errore:
//    v. `storeDellaScheda`.
export const useFornitoriStore = storeDellaScheda('anagrafiche-fornitori', (id) => createCrudStore(id, {
  api: { list: listFornitori, detail: getFornitore, create: createFornitore, update: updateFornitore },
  tabEntity: TAB_ENTITIES.FORNITORE,
  filterDefaults: { stato_fornitore_id: null, attivo: null },
  gateKeys: ['stato_fornitore_id', 'attivo'],
}))
