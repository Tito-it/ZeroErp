// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: l'indirizzo mostrabile dell'immagine di un soggetto. Il file sta
//        dietro l'autenticazione, quindi un `<img src>` diretto non lo legge:
//        si scarica con `api` e se ne fa un object URL.
//        `useImmagineSoggetto(() => ({ fonte, id, impronta }))` →
//        `{ url, inAttesa, scarta }`. `url` e' null senza impronta, mentre
//        si scarica e se non si riesce a leggere: chi mostra mette il ripiego.
//
// ⭐ La cache e' per fonte, id e IMPRONTA: la stessa immagine nella barra, nella
//    combo e in una scheda si scarica una volta, e una cambiata ha un'altra
//    chiave. Si svuota al logout (`registerUserScopedResetter`).
// ⛔ Un'immagine che non arriva non da' toast: e' un ornamento, il nome c'e'.
//    Il fallimento non resta in cache, e chi la monta dopo riprova.
// ------------------------------------------------------------

import { ref, watch } from 'vue'
import { leggiImmagine } from '../api/immagini'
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

function scarica({ fonte, id, impronta }) {
  const chiave = `${fonte}|${id ?? ''}|${impronta}`
  let promessa = cache.get(chiave)
  if (!promessa) {
    promessa = leggiImmagine(fonte, id).then((res) => URL.createObjectURL(res.data))
    cache.set(chiave, promessa)
    promessa.catch(() => { if (cache.get(chiave) === promessa) cache.delete(chiave) })
  }
  return promessa
}

export function useImmagineSoggetto(sorgente) {
  const url = ref(null)
  const inAttesa = ref(false)
  let giro = 0

  watch(
    () => {
      const { fonte, id, impronta } = sorgente()
      return [fonte, id, impronta]
    },
    async ([fonte, id, impronta]) => {
      // Un cambio piu' recente scarta la risposta di quello di prima.
      const mio = ++giro
      url.value = null
      inAttesa.value = !!impronta
      if (!impronta) return
      let nuovo = null
      try {
        nuovo = await scarica({ fonte, id, impronta })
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
