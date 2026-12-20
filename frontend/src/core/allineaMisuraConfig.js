// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: ⭐ QUANDO UNA LISTA RIPRENDE LE RIGHE PER PAGINA DALLA SUA
//        CONFIGURAZIONE (`pagina_dimensione` di `fn_resolve_lista_config`).
//        Si riallinea quando la misura della configurazione CAMBIA rispetto
//        all'ultima applicata: al primo caricamento, e dopo che l'utente l'ha
//        cambiata nel drawer di personalizzazione (preferenza per chiave,
//        2026-11-01). Una ricarica con la stessa misura non tocca niente: la
//        scelta fatta dal paginatore durante la sessione resta.
// ⛔ Fino al 2026-11-01 la regola era «una volta sola», in quattro copie
//    (`useListaConfigurabilePage`, `useListaDrawerPaginata`, Situazione aperta,
//    Backlog): la misura scelta nel drawer non arrivava alla lista fino al
//    ricaricamento della pagina.
// ⭐ Regola del 2 (ok Tid 2026-11-01). ⚠️ Una FACTORY, non un oggetto
//    condiviso: ogni lista ha la sua memoria dell'ultima misura.
// ⭐ LO SCHERMO PICCOLO (2026-12-17): la misura dello STANDARD (preset o
//    catalogo) passa da `misuraPerViewport`, cioe' sotto il tablet non supera
//    la compatta; quella SCELTA dall'utente (`origine` = preferenza) vale
//    com'e' su ogni schermo. ⛔ Prima la config rimetteva i 25 sopra i 10 che
//    `useSearchTable` aveva appena messo: sul telefono la regola c'era e non
//    si vedeva mai.
// ------------------------------------------------------------

import { misuraPerViewport } from './misurePagina'
import { ORIGINE_PREFERENZA } from './preferenzaPerChiave'

// Scopo: un allineatore per una lista. `daApplicare(config)` da' la misura
//        da applicare, o `null` se non c'e' niente da fare; `reset()` lo
//        riporta a «mai allineato» (riapertura su un altro padre);
//        `corrente()` e' la misura dell'ultima config per lo schermo di ADESSO
//        (`null` se non c'e'), per chi ascolta il cambio di larghezza.
// ⚠️ La memoria tiene misura e origine della CONFIG, non la misura adattata:
//    con quella, una config riletta dopo una rotazione sembrerebbe cambiata e
//    annullerebbe la scelta fatta dal paginatore.
export function allineaMisuraConfig() {
  let ultima = null
  const perSchermo = ({ misura, scelta }) => (scelta ? misura : misuraPerViewport(misura))
  return {
    daApplicare(config) {
      const misura = config?.pagina_dimensione
      if (!misura) return null
      const scelta = config.origine?.pagina_dimensione === ORIGINE_PREFERENZA
      if (ultima?.misura === misura && ultima.scelta === scelta) return null
      ultima = { misura, scelta }
      return perSchermo(ultima)
    },
    corrente() {
      return ultima && perSchermo(ultima)
    },
    reset() {
      ultima = null
    },
  }
}
