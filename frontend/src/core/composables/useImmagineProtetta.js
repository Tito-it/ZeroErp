// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: l'indirizzo mostrabile di un'immagine che sta dietro l'autenticazione:
//        un `<img src>` diretto non la legge, quindi si scarica con `api` e se
//        ne fa un object URL (regola del 2, ok Tid 2026-12-30: soggetti e
//        articoli).
//        `useImmagineProtetta(() => ({ chiave, carica }))` →
//        `{ url, inAttesa, scarta }`. `carica()` rende la risposta axios col
//        Blob. `url` e' null senza `chiave`, mentre si scarica e se non si
//        riesce a leggere: chi mostra mette il ripiego.
//
// ⭐ La cache e' per CHIAVE, e la chiave porta l'IMPRONTA del file: la stessa
//    immagine in piu' punti si scarica una volta, e una cambiata ha un'altra
//    chiave. Comincia col nome di cio' che si mostra (`soggetto|…`,
//    `articolo|…`): due domini non si scambiano le immagini. Si svuota al
//    logout (`registerUserScopedResetter`).
// ⛔ Un'immagine che non arriva non da' toast: chi la mostra ha un ripiego.
//    Il fallimento non resta in cache, e chi la monta dopo riprova.
// ------------------------------------------------------------

import { ref, watch } from 'vue'
import { registerUserScopedResetter } from '../pinia-plugins/auto-reset'

// chiave → Promise<object URL>
const cache = new Map()

function svuota() {
  for (const promessa of cache.values()) {
    promessa.then((url) => URL.revokeObjectURL(url)).catch(() => {})
  }
  cache.clear()
}
registerUserScopedResetter(svuota)

function scarica(chiave, carica) {
  let promessa = cache.get(chiave)
  if (!promessa) {
    promessa = carica().then((res) => URL.createObjectURL(res.data))
    cache.set(chiave, promessa)
    promessa.catch(() => { if (cache.get(chiave) === promessa) cache.delete(chiave) })
  }
  return promessa
}

export function useImmagineProtetta(sorgente) {
  const url = ref(null)
  const inAttesa = ref(false)
  let giro = 0

  watch(
    () => sorgente().chiave,
    async (chiave) => {
      // Un cambio piu' recente scarta la risposta di quello di prima.
      const mio = ++giro
      url.value = null
      inAttesa.value = !!chiave
      if (!chiave) return
      let nuovo = null
      try {
        nuovo = await scarica(chiave, sorgente().carica)
      } catch { /* resta il ripiego */ }
      if (mio !== giro) return
      url.value = nuovo
      inAttesa.value = false
    },
    { immediate: true },
  )

  // Il browser non sa disegnare il file scaricato: si torna al ripiego.
  function scarta() {
    url.value = null
  }

  return { url, inAttesa, scarta }
}
