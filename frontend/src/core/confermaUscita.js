// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: ⭐ LA CONFERMA PRIMA DI LASCIARE UNA SCHEDA CON MODIFICHE NON SALVATE
//        (2026-12-08, Tid, aggiunta a D4 di brief-fe-content-tab-piu-schede-
//        stessa-pagina, durante il collaudo del giro 4). La domanda nasce nel
//        guard del router (`router/navigazioneDrawer.js`), che non ha un
//        componente in cui mostrarla: la mostra chi si registra qui
//        (`AppLayout`, con `useConfirmCloseTab().chiediUscita`).
//
// ⚠️ Sta in `core/` e non nel router: `core/` non importa il router (il
//    router nomina tutti i domini, `guard:confini`), il router importa `core/`.
// ⚠️ Nessuno registrato (fuori dal layout: login, test) = si va. Una domanda
//    che nessuno mostra fermerebbe la navigazione per sempre.
// ------------------------------------------------------------

// Chi mostra la conferma: una funzione che risponde una promessa di booleano.
let chiedi = null

// Scopo: registra chi mostra la conferma. Restituisce la funzione che lo
//        toglie (toglie solo se stesso: un layout nuovo puo' essersi gia'
//        registrato al suo posto).
export function registraConfermaUscita(fn) {
  chiedi = fn
  return () => {
    if (chiedi === fn) chiedi = null
  }
}

// Scopo: c'e' chi puo' chiedere? Senza, la domanda non si fa.
export function confermaUscitaRegistrata() {
  return chiedi !== null
}

// Scopo: chiede, e risponde vero se si puo' andare. Senza nessuno registrato,
//        vero.
export async function chiediConfermaUscita() {
  if (!chiedi) return true
  return (await chiedi()) === true
}
