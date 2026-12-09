// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// ------------------------------------------------------------
// Scopo: Lo store della coda delle domande d'iscrizione (lista 117
//        `anagrafiche.iscrizioni`, R-B6-1 del brief-db-accessi-area-clienti).
//        La lista non possiede le domande (nascono dalla pagina anonima, le
//        decidono i verbi del DB): `createListaStore`.
// ⭐ Il filtro di partenza `RICHIESTA` e' della SCHERMATA, non del preset
//    (configurazione-liste §2.3): sta qui, nel default del filtro, e «tutte»
//    lo spegne.
// ⭐ Una coda di lavoro parte piena: il lavoro pendente si vede all'apertura.
import { createListaStore } from '../../core/stores/createListaStore'
import { storeDellaScheda } from '../../core/stores/storeDellaScheda'
import { STATO_ISCRIZIONE } from '../../core/constants'
import { listIscrizioni } from '../api/anagrafiche'

export const useIscrizioniStore = storeDellaScheda('anagrafiche-iscrizioni', (id) => createListaStore(
  id,
  {
    fetchPage: listIscrizioni,
    filterDefaults: { stato: STATO_ISCRIZIONE.RICHIESTA },
    startsEmpty: false,
  },
))
