// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: chi mostra UN record (drawer, sezione, pannello) sa quando quel
//        record e' cambiato altrove. Gemello di `useTabFreshness`, che fa lo
//        stesso per una LISTA con il suo store.
//
// Uso:
//   useEntitaCambiata(TAB_ENTITIES.FATTURA, () => props.fatturaId, ricarica)
//
// ⭐ Un evento SENZA id vale per ogni record: chi lo emette sa che l'entita'
//    e' cambiata ma non quale riga.
// ⚠️ L'id si passa come FUNZIONE: i drawer sono un'istanza sola riusata
//    cambiando la prop, e un valore letto al setup resterebbe al primo record.
// ⚠️ Il confronto e' stretto: emittente e chi ascolta usano l'id numerico.
// Note: va chiamato nel setup; smette di ascoltare allo smontaggio.
// ------------------------------------------------------------
import { onUnmounted } from 'vue'
import { useTabEvents } from './useTabEvents'

export function useEntitaCambiata(entityType, getId, fn) {
  const { onDataChanged } = useTabEvents()
  onUnmounted(onDataChanged((e) => {
    if (e.entityType !== entityType) return
    if (e.entityId == null || e.entityId === getId()) fn()
  }))
}
