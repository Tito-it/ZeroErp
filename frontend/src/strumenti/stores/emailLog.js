// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Pinia store delle email dell'operatore (sola lettura), dominio Strumenti.
// ------------------------------------------------------------

// ⭐ Stessa lista del log dell'admin (`config.email_log`), un'altra porta:
//    `/core/email/log/`, aperta a ogni operatore — chi vede quale riga lo
//    decide la RLS per ambito (piano-be-fe-endpoint-senza-porta §2.3).
// ⛔ `createListaStore` e non `createCrudStore`: l'operatore non crea ne'
//    modifica un log, e un create/update che nessuno chiama e' un contratto che
//    non descrive niente. La lista e' OFFSET-based, come il BB la manda.
// ⚠️ `userScoped` di default (factory): sono le mail di QUESTO operatore, e al
//    logout non devono restare in memoria.

import { createListaStore } from '../../core/stores/createListaStore'
import { defaultFiltroDataDaString } from '../../core/utils/date'
import { listEmailLog } from '../../core/api/email'
import { storeDellaScheda } from '../../core/stores/storeDellaScheda'

// ⭐ UNO STORE PER SCHEDA (2026-12-08, giro 5 di
//    brief-fe-content-tab-piu-schede-stessa-pagina, gruppo 3): due schede
//    della pagina hanno due liste coi loro filtri. La vista lo chiama
//    `{ diCasa: true }` (gli ultimi filtri della pagina, D8). ⛔ Fuori da un
//    setup da' errore: v. `storeDellaScheda`.
export const useEmailLogOperatoreStore = storeDellaScheda('strumenti-email-log', (id) => createListaStore(id, {
  fetchPage: listEmailLog,
  // Parte piena: e' un registro, non una ricerca.
  startsEmpty: false,
  filterDefaults: {
    stato: null,
    // Floor temporale standard delle liste (oggi-60gg al 1° del mese).
    data_da: defaultFiltroDataDaString(),
    data_a: null,
    // «Solo le mie» (l'autore, 2026-12-20): `null` = tutte quelle del mio
    // perimetro; acceso manda `solo_mie=true`.
    solo_mie: null,
  },
  // ⭐ Nessun ordinamento di partenza qui (residuo di BE25 (2) di
  //    brief-db-revisione-ui): lo dichiara il preset della lista, il backend
  //    lo applica e lo dice in `meta.ordinamento`, da cui la tabella accende
  //    l'intestazione.
  // Il ripiego del verso, quando l'operatore sceglie la colonna e non il
  // verso: il piu' recente in cima.
  orderDirDefault: 'desc',
}))
