// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: ⭐ IL RIASSUNTO DEI FILTRI DI UNA SCHEDA — «“rossi” · 2 filtri».
//        Distingue due schede della stessa pagina: lo mostrano la dialog di
//        scelta, `ChiudiSchedeDialog` al limite e il tooltip della linguetta
//        (§5.2 e D5 di brief-fe-content-tab-piu-schede-stessa-pagina). Un
//        pezzo solo per tre posti, giro 3, 2026-12-07.
//
// ⭐ GENERICO, per decisione (D12, Tid 2026-12-07): il testo cercato e il
//    NUMERO dei filtri attivi, non le loro etichette. Il numero e' quello del
//    segno dei filtri di `FiltriLista` (`segnoFiltri`, sulle stesse
//    dichiarazioni dello store), cosi' riassunto e lista non si contraddicono.
//    Le etichette («Cliente: Rossi») chiederebbero a ogni pagina di
//    dichiararle, e i nomi dei lookup.
// ⚠️ Lo legge sullo store DI CASA della scheda (`storeDiCasa`): una pagina non
//    convertita a `storeDellaScheda`, o una scheda la cui vista non e' ancora
//    montata (ripristinata e mai aperta), non ha riassunto: stringa vuota.
// ------------------------------------------------------------
import { useI18n } from 'vue-i18n'
import { segnoFiltri } from '../utils/segnoFiltri'
import { storeDiCasa } from '../stores/storeDellaScheda'

// Scopo: il riassunto come testo, dallo store di casa. Esportata pura per gli
//        spec e per chi non e' in un setup.
export function riassuntoDaStore(store, t) {
  const filtri = store?.filters
  if (!filtri) return ''
  const parti = []
  const ricerca = typeof filtri.search === 'string' ? filtri.search.trim() : ''
  if (ricerca) parti.push(t('tabs.riassunto.ricerca', { testo: ricerca }))
  if (Array.isArray(store.chiaviFiltro)) {
    const { conteggio } = segnoFiltri(filtri, store.chiaviFiltro, store.filtriDefault, store.filtriNeutri)
    if (conteggio > 0) parti.push(t('tabs.riassunto.filtri', { n: conteggio }, conteggio))
  }
  return parti.length ? parti.join(' · ') : t('tabs.riassunto.nessuno')
}

// Scopo: `riassunto(tab)` → il testo per la scheda, '' se non c'e'.
export function useRiassuntoScheda() {
  const { t } = useI18n()
  return function riassunto(tab) {
    return tab ? riassuntoDaStore(storeDiCasa(tab.id), t) : ''
  }
}
