// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Store Pinia dell'elenco ECCEDENZE DA SISTEMARE (lista
//        `pagamenti.eccedenze`, vista `vw_eccedenze_da_sistemare`).
// Note: ⭐ Ordinato per CLIENTE di default (D15-b), non per documento: la
//        decisione — rimborsare, compensare, riportare — si prende guardando il
//        cliente, perche' compensare significa mettere insieme due documenti
//        SUOI. Un elenco per documento la nasconde.
//        ⭐ L'elenco PRESENTA, non sana: nessuna riga ha un gemello automatico
//        che la corregge, perche' sanarla vorrebbe dire muovere denaro senza
//        che nessuno l'abbia deciso.
//        ⚠️ `chi_e_in_credito` non e' un dettaglio: sbagliare il verso significa
//        rimborsare cio' che si deve incassare.
// ------------------------------------------------------------

import { defineStore } from 'pinia'
import { storeDellaScheda } from '../../core/stores/storeDellaScheda'
import { ref } from 'vue'

import { useListaEmptyStateFetch } from '../../core/composables/useListaEmptyStateFetch'
import { paramsFinestra, paramsRicerca } from '../../core/utils/listParams'
import { listEccedenze } from '../api/pagamenti'
import { useContrattoFiltriLista } from '../../core/composables/useContrattoFiltriLista'
import { USO_MISURA, misuraDefault } from '../../core/misurePagina'

function buildParams(f, _termine, ricerca) {
  const p = paramsFinestra(f)
  // La ricerca libera con la regola comune (`paramsRicerca`: trim, soglia della
  // lista — `ricerca` = `{ minCaratteri }`, passato dal BB di stato).
  Object.assign(p, paramsRicerca(f, ricerca))
  if (f.chi_e_in_credito) p.chi_e_in_credito = f.chi_e_in_credito
  if (f.billing_account_id != null) p.billing_account_id = f.billing_account_id
  return p
}

// ⭐ UNO STORE PER SCHEDA (2026-12-08, giro 5 di
//    brief-fe-content-tab-piu-schede-stessa-pagina, gruppo 2): due schede
//    della pagina hanno due liste coi loro filtri. La vista lo chiama
//    `{ diCasa: true }` (gli ultimi filtri della pagina, D8). ⛔ Fuori da un
//    setup da' errore: v. `storeDellaScheda`.
export const useEccedenzeStore = storeDellaScheda('pagamenti-eccedenze', (id) => defineStore(
  id,
  () => {
    // ⭐ I FILTRI DI DOMINIO IN UNA SEDE SOLA (2026-09-23): da qui nascono i valori
    //    di partenza della lista E il contratto che `FiltriLista` legge per il segno
    //    dei filtri attivi (`useContrattoFiltriLista`). ⛔ Due letterali divergono
    //    al primo filtro aggiunto da una parte sola, e il segno si spegnerebbe su
    //    una lista che filtra — senza nessun errore.
    const FILTRI_DEFAULT = {
      chi_e_in_credito: null,
      billing_account_id: null,
    }

    const filters = ref({
      ...FILTRI_DEFAULT,
      // La ricerca libera: la scrive `useSearchTable` (casella nel `#sempre`
      // di `FiltriLista`, ricerca universale, deep-link `?search=`), la
      // inoltra `buildParams` (`paramsRicerca`). Le colonne le decide il
      // catalogo (brief-be-ricerca-full-liste-residue §5.3).
      search: '',
      limit: misuraDefault(USO_MISURA.PAGINA),
      offset: 0,
      // ⭐ Nessun ordinamento di partenza qui (residuo di BE25 (2) di
      //    brief-db-revisione-ui): lo dichiara il preset della lista, il backend
      //    lo applica e lo dice in `meta.ordinamento`, da cui la tabella accende
      //    l'intestazione.
      order_by: null,
      order_dir: null,
    })

    // `lista`: lo stato del BB, esposto INTERO nel `return` (`...lista`).
    // ⛔ Non si elencano i suoi ref a mano: un ref nuovo del BB (com'e'
    //    successo con `ricercaFull`, `ricercaMinCaratteri`,
    //    `ricercaCambiaLaRichiesta`) arriverebbe solo agli store che lo
    //    ricordano — e senza errore sugli altri.
    const lista = useListaEmptyStateFetch({
      filters,
      buildParams,
      fetchPage: listEccedenze,
      alwaysFetch: true,
    })
    const { fetchList } = lista

    // Il contratto che `FiltriLista` legge: chi sono i filtri, com'erano alla
    // nascita, e come si riportano li' («Pulisci filtri»).
    const { chiaviFiltro, filtriDefault, azzeraFiltri } = useContrattoFiltriLista({
      filters, filterDefaults: FILTRI_DEFAULT, fetchList,
    })

    return {
      ...lista,
      filters,
      chiaviFiltro, filtriDefault, azzeraFiltri,
    }
  },
  { userScoped: true },
))
