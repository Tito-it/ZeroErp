// Store Pinia per la gestione articoli catalogo.
// Pattern lista+CRUD via createCrudStore (regola del 2) + azioni disattiva/riattiva.

import {
  listArticoli, getArticolo, createArticolo, updateArticolo,
  disattivaArticolo, riattivaArticolo,
} from '../api/catalogo'
import { createCrudStore } from '../../core/stores/createCrudStore'
import { storeDellaScheda } from '../../core/stores/storeDellaScheda'
import { invalidateLookup } from '../../core/composables/useGlobalLookup'
import { chiaveLookupCodici } from '../../core/composables/useLookupCodici'
import { TAB_ENTITIES } from '../../core/constants'
import { CATALOGO_LOOKUP_RELS } from '../constants'

// ⭐ UNO STORE PER SCHEDA (2026-12-08, giro 5 di
//    brief-fe-content-tab-piu-schede-stessa-pagina, gruppo 1): due schede della
//    pagina hanno due liste coi loro filtri. La vista lo chiama `{ diCasa: true }`
//    (gli ultimi filtri della pagina, D8). ⛔ Fuori da un setup da' errore:
//    v. `storeDellaScheda`.
export const useArticoliStore = storeDellaScheda('catalogo-articoli', (id) => createCrudStore(id, {
  api: { list: listArticoli, detail: getArticolo, create: createArticolo, update: updateArticolo },
  tabEntity: TAB_ENTITIES.ARTICOLO,
  // attivo: default true, inviato sempre ma NON conta per il gate lista-vuota
  // (non e' in gateKeys) — comportamento preservato esatto.
  filterDefaults: { attivo: true, is_composito: null, tipo_voce_id: null, gruppo_voce_id: null },
  gateKeys: ['is_composito', 'tipo_voce_id', 'gruppo_voce_id'],
  // `codice`: e' il preset default del seed della lista `catalogo.articoli`
  // (identificatore, colonna fissata). Prima era `descrizione` e le due
  // dichiarazioni divergevano — invisibile finche' il FE non consuma
  // `ordinamento_default`, poi sarebbe cambiato l'ordine da solo.
  extraActions: {
    disattiva: disattivaArticolo,
    riattiva: riattivaArticolo,
  },
  // Un articolo che prende, cambia o lascia una causale onere cambia l'elenco
  // delle causali LIBERE (§9.10): la cache del lookup condiviso si invalida a
  // ogni scrittura, e la tendina la rilegge alla prossima apertura del drawer.
  afterWrite: () => invalidateLookup(chiaveLookupCodici(CATALOGO_LOOKUP_RELS.CAUSALI_ONERE_ASSEGNABILI)),
}))
