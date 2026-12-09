// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: ⭐ LA SCHEDA DI UNA NAVIGAZIONE — la parte del guard del router che
//        apre (o ritrova) la scheda della rotta d'arrivo. Il guard resta
//        L'UNICO PUNTO che apre le schede (frontend-standards §Content Tabs):
//        sta qui, in un modulo suo, perche' lo spec la provi per intero senza
//        caricare il router con tutte le sue viste. Giro 3 di
//        brief-fe-content-tab-piu-schede-stessa-pagina (§5.2, 2026-12-07).
//
// Le due domande che puo' porre all'operatore, una sola per clic (D10):
//   * con la pagina gia' aperta, dal menu: quale sua scheda, o una nuova
//     (`SceltaSchedaDialog`);
//   * al limite di schede: quali chiudere (`ChiudiSchedeDialog`), con
//     «vai a questa scheda» sulle schede della pagina gia' aperta.
// ------------------------------------------------------------
import { INTENZIONE } from '../stores/tabs'
import { SCHEDA_NUOVA } from './navigazioneDrawer'

// ⭐ I parametri della query che NON sostituiscono i filtri: scelgono come si
//    presenta la pagina (la sua scheda interna, `?tab=`), non che cosa mostra.
//    Un link fatto solo di questi non e' un link diretto per D6/D13: atterra
//    sulla scheda della pagina gia' aperta, come senza query (giro 5, gruppo 3
//    di brief-fe-content-tab-piu-schede-stessa-pagina, 2026-12-08, Tid). Il
//    caso: il badge delle code e il pallino dei presidi in topbar, che
//    aprivano una scheda nuova a ogni clic. ⚠️ Un parametro nuovo entra qui
//    solo se non tocca i filtri della scheda d'arrivo: il motivo di D6 e'
//    proprio non sovrascriverli.
export const PARAMETRI_DI_PRESENTAZIONE = Object.freeze(['tab'])

function sostituisceFiltri(query) {
  return Object.keys(query ?? {}).some(k => !PARAMETRI_DI_PRESENTAZIONE.includes(k))
}

// Scopo: dove porta una navigazione verso una pagina col flag gia' aperta.
//        Risponde `{ vai: id }` (una scheda esistente), `{ nuova: true }`,
//        `{ resta: true }` (la scheda della pagina che `openTab` trova da se')
//        o `null` (l'operatore ha annullato: si resta dove si era).
//        * Ctrl+clic (`INTENZIONE.NUOVA`): una scheda nuova, senza dialog (D3).
//        * Dal menu (`INTENZIONE.MENU`): la dialog di scelta (D3). Al limite
//          di schede no: si chiede una scheda nuova, e si mostra solo
//          `ChiudiSchedeDialog`, che sa anche «vai a questa scheda» (D10).
//        * Senza intenzione e' un link. Con la query, che sostituirebbe i
//          filtri della scheda d'arrivo, apre una scheda nuova (D6, D13);
//          senza query (indietro del browser, un widget), o con i soli
//          parametri di presentazione (`?tab=`), resta la scheda della
//          pagina, come oggi. ⛔ Ma la navigazione che la scheda attiva
//          fa su se stessa (la query ripulita con `replace`, il clic sulla
//          sua linguetta) resta sempre li'.
export function sceltaDellaScheda(tabs, to, intenzione) {
  if (intenzione === INTENZIONE.NUOVA) return { nuova: true }
  if (intenzione === INTENZIONE.MENU) {
    if (tabs.serveFarePosto(to.path, { nuova: true })) return { nuova: true }
    return tabs.chiediSceltaScheda(to.path)
  }
  if (tabs.activeTab?.path === to.path) return { resta: true }
  if (sostituisceFiltri(to.query)) return { nuova: true }
  return { resta: true }
}

// Scopo: apre (o ritrova) la scheda della rotta `to`; `false` se l'operatore
//        ha annullato una delle domande o se non c'e' posto. `label` e `icon`
//        li risolve il guard (traduzioni e menu).
//        `primaDiLasciare(arrivo)` (opzionale) e' l'ultima domanda: la
//        conferma delle modifiche non salvate della scheda che si lascia
//        (`navigazioneDrawer.js`). `arrivo` e' l'id della scheda d'arrivo, o
//        `SCHEDA_NUOVA`.
// ⭐ PRIMA LE DOMANDE, POI I CAMBI (2026-12-08). Le schede si attivano, si
//    chiudono e si aprono solo dopo l'ultima risposta: un «Annulla» lascia
//    tutto com'era. Fino ad allora «vai a questa scheda» attivava subito.
export async function apriSchedaDellaRotta(tabs, to, { label, icon, primaDiLasciare = null }) {
  const intenzione = tabs.prendiIntenzione(to.path)
  let nuova = false
  let pagina = null
  let vai = null
  let daChiudere = []
  // ⭐ PIU' SCHEDE DELLA STESSA PAGINA: solo le rotte col flag `meta.piuSchede`
  //    (D2), e solo se la pagina e' gia' aperta.
  if (to.meta?.piuSchede === true && tabs.schedeDelPercorso(to.path).length > 0) {
    const scelta = await sceltaDellaScheda(tabs, to, intenzione)
    if (!scelta) return false
    vai = scelta.vai ?? null
    nuova = scelta.nuova === true
    pagina = to.path
  }
  // Al limite: quali chiudere (proposta la piu' vecchia; «Annulla» non chiude
  // niente e lo lascia dov'era). Con la pagina gia' aperta la dialog sa anche
  // «vai a questa scheda» (D10), per il menu come per il link (D6).
  if (tabs.serveFarePosto(to.path, { nuova })) {
    const risposta = await tabs.chiediSchedeDaChiudere({ pagina })
    if (!risposta) return false
    if (risposta.vai) {
      vai = risposta.vai
      nuova = false
    } else {
      daChiudere = risposta
    }
  }
  if (primaDiLasciare) {
    const esistente = nuova ? null : tabs.schedaDellaRotta(to.path)
    const arrivo = vai ?? esistente?.id ?? SCHEDA_NUOVA
    if (!(await primaDiLasciare(arrivo))) return false
  }
  if (vai) tabs.activateTab(vai)
  for (const id of daChiudere) tabs.removeTab(id)
  const aperta = tabs.openTab({
    nuova,
    path: to.path,
    rotta: to.name || null,
    label,
    domain: to.meta?.domain,
    menuKey: to.meta?.menuKey || null,
    icon,
  })
  return Boolean(aperta)
}
