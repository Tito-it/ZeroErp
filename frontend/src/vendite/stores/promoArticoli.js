// Store Pinia admin per vendite.promo_articoli (STADIO 0 resolver v5).
// Pattern lista+CRUD via createCrudStore (regola del 2) — lista parte piena.
import { createCrudStore } from '../../core/stores/createCrudStore'
import { storeDellaScheda } from '../../core/stores/storeDellaScheda'
import { TAB_ENTITIES } from '../../core/constants'
import {
  listPromoArticoli,
  getPromoArticolo,
  createPromoArticolo,
  updatePromoArticolo
} from '../api/promoArticoli'

// ⭐ UNO STORE PER SCHEDA (2026-12-08, giro 5 di
//    brief-fe-content-tab-piu-schede-stessa-pagina): due schede della pagina
//    hanno due liste coi loro filtri. La vista lo chiama `{ diCasa: true }`
//    (gli ultimi filtri della pagina, D8). ⛔ Fuori da un setup da' errore:
//    v. `storeDellaScheda`.
export const usePromoArticoliStore = storeDellaScheda('vendite-promo-articoli', (id) => createCrudStore(id, {
  api: {
    list: listPromoArticoli,
    detail: getPromoArticolo,
    create: createPromoArticolo,
    update: updatePromoArticolo
  },
  tabEntity: TAB_ENTITIES.PROMO_ARTICOLI,
  // Regola di dominio: dove una lista mostra le date di validita', `valido_al`
  // e' l'ordinamento di default, in DESC: scadenza piu' lontana in testa,
  // promo scadute in fondo — cio' che vale ora sopra, cio' che non vale piu'
  // sotto. (Qui `valido_al` e' NOT NULL: ogni promo ha una scadenza, quindi
  // non esiste il caso "senza scadenza" delle conversioni UoM.)
  startsEmpty: false,
  filterDefaults: {
    attivo: true,
    articolo_id: null,
    uom_id: null,
    tipo_variazione: null,
  },
}))
