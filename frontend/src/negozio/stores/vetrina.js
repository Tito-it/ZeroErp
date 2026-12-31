// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: le due liste della vetrina del negozio: gli articoli in vendita
//        (lista 131 `shop.articoli_vendibili`) e le categorie (lista 132
//        `shop.categorie`). Le scrivono i verbi del DB: qui si leggono.
// ⭐ Partono piene, senza filtri: sono elenchi da curare, non code di lavoro.
// ------------------------------------------------------------
import { createListaStore } from '../../core/stores/createListaStore'
import { storeDellaScheda } from '../../core/stores/storeDellaScheda'
import { listCategorie, listVetrina, modificaCategoria } from '../api'

export const useVetrinaStore = storeDellaScheda('negozio-vetrina', (id) => createListaStore(
  id,
  { fetchPage: listVetrina, filterDefaults: { vendibile: null }, startsEmpty: false },
))

export const useCategorieNegozioStore = storeDellaScheda('negozio-categorie', (id) => createListaStore(
  id,
  {
    fetchPage: listCategorie,
    filterDefaults: { attivo: null },
    startsEmpty: false,
    extend: (base) => ({
      // Scopo: cambia alcuni campi di una categoria a video. ⚠️ Il verbo del
      //        DB vuole i quattro campi insieme: gli altri restano quelli
      //        della riga.
      async update(id, cambi) {
        const riga = base.items.value.find((r) => r.id === id)
        const res = await modificaCategoria(id, {
          codice: riga.codice, descrizione: riga.descrizione, ordine: riga.ordine, attivo: riga.attivo,
          ...cambi,
        })
        return res.data.data
      },
    }),
  },
))
