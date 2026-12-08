// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: ⭐ I DRAWER E LA NAVIGAZIONE — quali drawer chiude una navigazione e
//        quali un cambio di scheda. Giro 4 di brief-fe-content-tab-piu-schede-
//        stessa-pagina (D4, 2026-12-07). Sta in un modulo suo, come
//        `aperturaScheda.js`, perche' lo spec la provi senza caricare il
//        router con tutte le sue viste.
//
// ⭐ DUE GESTI DIVERSI (D4, che rivede la decisione del 2026-08-19).
//    * CAMBIARE SCHEDA (clic sulla linguetta, Alt+PagGiu'/PagSu, scambio dello
//      split, chiusura della scheda attiva) e' lasciare il lavoro per
//      riprenderlo: i drawer della scheda lasciata restano aperti, nascosti
//      (`AppDrawer`, alla disattivazione della sua vista), e ricompaiono al
//      ritorno. Chi cambia scheda attiva la scheda PRIMA di navigare verso il
//      suo percorso: quando il guard gira, la scheda attiva e' gia' quella
//      d'arrivo.
//    * NAVIGARE verso un'altra pagina (menu, collegamenti, «apri la coda
//      filtrata», indietro del browser, la home) e' andare altrove: i drawer
//      della scheda da cui si parte si chiudono, come dal 2026-08-19. Qui la
//      scheda la cambia il guard, DURANTE la navigazione.
//    Il criterio e' quindi uno: la scheda attiva all'inizio della navigazione
//    (la PARTENZA) e' ancora quella attiva alla fine? Se no, si e' navigato
//    via da lei. Se si', si e' navigato via solo se la rotta d'arrivo non ha
//    una scheda (la home, le pagine d'errore): la vista della partenza non e'
//    piu' a video.
//    ⚠️ Anche il menu che finisce su una scheda gia' aperta («vai a questa
//    scheda» delle due dialog) e' una navigazione: il gesto da cui si parte
//    decide, non la scheda in cui si arriva.
//
// ⛔ SOLO I DRAWER DELLA PARTENZA. Quelli nascosti nelle altre schede hanno
//    il loro lavoro in corso: chiuderli lo butterebbe senza conferma
//    (`chiudiDrawerDellaScheda` chiude la scheda data e i drawer fuori da ogni
//    scheda).
// ⚠️ `afterEach` e non `beforeEach`: si chiude solo quando la navigazione e'
//    davvero avvenuta. Il guard puo' ancora rifiutarla (limite di schede,
//    area bloccata, redirect al login), e chiudere li' farebbe sparire il
//    pannello su cui l'operatore sta lavorando senza che si sia mosso nulla.
// ⚠️ La query da sola non chiude: le liste ripuliscono i link diretti con
//    `router.replace` sulla stessa pagina, e la scheda attiva non cambia.
//
// ⭐ PRIMA DI PERDERE LE MODIFICHE SI CHIEDE (2026-12-08, Tid, aggiunta a D4
//    durante il collaudo del giro 4). Se la navigazione lascia una scheda
//    col pallino (un suo drawer ha modifiche non salvate), il guard chiede la
//    solita conferma delle modifiche non salvate PRIMA di aprire o attivare
//    la scheda d'arrivo: «Annulla» ferma la navigazione senza lasciare niente
//    indietro (nessuna scheda nuova vuota), e l'operatore resta sul drawer.
//    Il cambio di scheda non chiede: non perde niente.
//    Fino ad allora la navigazione chiudeva in silenzio, dal 2026-08-19; ci si
//    arrivava solo coi tasti, finche' il velo copriva anche la topbar (D16).
//    La conferma la mostra chi si registra in `core/confermaUscita.js`
//    (`AppLayout`): senza nessuno registrato la navigazione passa.
// ------------------------------------------------------------
import { chiudiDrawerDellaScheda } from '../core/composables/useDrawerChiusuraGlobale'
import { chiediConfermaUscita, confermaUscitaRegistrata } from '../core/confermaUscita'
import { cambioScheda, rottaApreScheda } from '../stores/tabs'

// L'arrivo di una navigazione che apre una scheda nuova: non e' la partenza.
export const SCHEDA_NUOVA = Symbol('scheda nuova')

// Scopo: la regola, pura — la navigazione da `from` a `to` lascia la scheda
//        `partenza`, arrivando nella scheda `arrivo`? (vedi testata)
export function lasciaLaScheda({ partenza, arrivo, to, from }) {
  if (partenza === null) return false
  if (to.path === from.path && partenza === arrivo) return false
  return partenza !== arrivo || !rottaApreScheda(to)
}

// Scopo: i due agganci del router e l'ascolto del cambio di scheda.
//        `leggiTabs` restituisce lo store delle schede (pinia nasce dopo il
//        router: si legge a navigazione in corso, non alla creazione).
export function creaNavigazioneDrawer(leggiTabs) {
  // La scheda attiva all'inizio della navigazione in corso. Una navigazione
  // nuova annulla quella prima e ne prende il posto, quindi una basta.
  let partenza = null

  function prima() {
    partenza = leggiTabs().activeTabId ?? null
  }

  // Scopo: la domanda, dal guard, prima di aprire o attivare la scheda
  //        `arrivo` (`SCHEDA_NUOVA` per una scheda nuova, null per una rotta
  //        senza scheda). Vero = si puo' andare.
  async function primaDiLasciare(to, from, arrivo) {
    if (!confermaUscitaRegistrata() || !lasciaLaScheda({ partenza, arrivo, to, from })) return true
    const scheda = leggiTabs().tabs.find((t) => t.id === partenza)
    if (!scheda?.dirty) return true
    return chiediConfermaUscita()
  }

  function dopo(to, from, failure) {
    if (failure) return
    const arrivo = leggiTabs().activeTabId ?? null
    if (to.path === from.path && partenza === arrivo) return
    // Si e' andati altrove: i drawer fuori da ogni scheda si chiudono sempre;
    // quelli della partenza solo se la si e' lasciata.
    chiudiDrawerDellaScheda(lasciaLaScheda({ partenza, arrivo, to, from }) ? partenza : null)
  }

  // Il cambio di scheda chiude solo i drawer fuori da ogni scheda: non hanno
  // una vista dietro cui nascondersi, e resterebbero davanti alla scheda
  // nuova. Quelli delle schede si nascondono da se'.
  const smetti = cambioScheda.ascolta(() => chiudiDrawerDellaScheda(null))

  return { prima, primaDiLasciare, dopo, smetti }
}
