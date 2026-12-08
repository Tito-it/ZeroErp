// Pinia store per la gestione clienti (lista, creazione, dettaglio).
// Pattern lista+CRUD via createCrudStore (regola del 2).

import { listClienti, getCliente, createCliente, updateCliente } from '../api/anagrafiche'
import { createCrudStore } from '../../core/stores/createCrudStore'
import { storeDellaScheda } from '../../core/stores/storeDellaScheda'
import { TAB_ENTITIES } from '../../core/constants'

// ⭐ UNO STORE PER SCHEDA (2026-12-08, giro 5 di
//    brief-fe-content-tab-piu-schede-stessa-pagina, gruppo 1): due schede della
//    pagina hanno due liste coi loro filtri. La vista lo chiama `{ diCasa: true }`
//    (gli ultimi filtri della pagina, D8). ⛔ Fuori da un setup da' errore:
//    v. `storeDellaScheda`.
export const useClientiStore = storeDellaScheda('anagrafiche-clienti', (id) => createCrudStore(id, {
  api: { list: listClienti, detail: getCliente, create: createCliente, update: updateCliente },
  tabEntity: TAB_ENTITIES.CLIENTE,
  filterDefaults: { utility_id: null, stato_cliente_id: null },
  gateKeys: ['utility_id', 'stato_cliente_id'],
}))
