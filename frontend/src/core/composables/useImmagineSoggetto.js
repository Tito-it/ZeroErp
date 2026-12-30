// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: l'immagine di un soggetto (logo o foto), da una delle sue tre porte:
//        `useImmagineSoggetto(() => ({ fonte, id, impronta }))` →
//        `{ url, inAttesa, scarta }`. Senza impronta non c'e' immagine, e non
//        si chiama niente. Cache e ripiego sono di `useImmagineProtetta`.
// ------------------------------------------------------------

import { leggiImmagine } from '../api/immagini'
import { useImmagineProtetta } from './useImmagineProtetta'

export function useImmagineSoggetto(sorgente) {
  return useImmagineProtetta(() => {
    const { fonte, id, impronta } = sorgente()
    return {
      chiave: impronta ? `soggetto|${fonte}|${id ?? ''}|${impronta}` : null,
      carica: () => leggiImmagine(fonte, id),
    }
  })
}
