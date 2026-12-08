// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: ⭐ NAVIGARE DAL MENU verso una pagina — la voce della sidebar, il
//        gruppo a comparsa, un preferito. Giro 3 di
//        brief-fe-content-tab-piu-schede-stessa-pagina (§5.2, D3, 2026-12-07).
//
// ⭐ PERCHE' NON BASTA `router.push(path)`. Per una pagina che ammette piu'
//    schede, il menu non e' un link: con la pagina gia' aperta chiede «quale
//    scheda, o una nuova?» (D3), e il Ctrl+clic (o il clic centrale) ne apre
//    una nuova subito. Il guard non distingue un clic dal menu da un link,
//    quindi chi clicca DICHIARA l'intenzione (`dichiaraIntenzione`) e il
//    guard la legge: resta lui l'unico che apre le schede.
// ⚠️ `force`: chi e' gia' sulla pagina e clicca la sua voce chiede una
//    navigazione verso la rotta in cui si trova. Il router la scarterebbe come
//    doppia e il guard non girerebbe: e' il caso piu' comune, e la dialog non
//    comparirebbe.
// ------------------------------------------------------------
import { INTENZIONE, useTabsStore } from '../stores/tabs'

// Scopo: il gesto chiede una scheda nuova? Ctrl (Cmd su Mac) o il tasto
//        centrale del mouse, come per «apri in una nuova scheda» del browser.
// ⚠️ La guida rapida li dice all'operatore (`TASTO.CTRL_CLIC`,
//    `TASTO.CLIC_CENTRALE` in `guidaRapida.js`): un gesto cambiato qui si
//    cambia anche li'.
export function chiedeNuovaScheda(event) {
  return Boolean(event && (event.ctrlKey || event.metaKey || event.button === 1))
}

// Scopo: naviga verso `path` come un clic dal menu. `event` e' il clic (o
//        l'`auxclick` del tasto centrale), per riconoscere il Ctrl+clic.
export function navigaDalMenu(router, path, event = null) {
  useTabsStore().dichiaraIntenzione(
    path, chiedeNuovaScheda(event) ? INTENZIONE.NUOVA : INTENZIONE.MENU,
  )
  // ⚠️ Verso la posizione in cui si e' gia', `replace`: una navigazione
  //    forzata verso la stessa posizione aggiunge comunque una voce alla
  //    cronologia, e ogni clic sulla voce della pagina a video lascerebbe un
  //    «Indietro» che non porta da nessuna parte.
  const stessa = router.currentRoute?.value?.fullPath === path
  return router.push({ path, force: true, ...(stessa && { replace: true }) })
}
