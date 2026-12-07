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
//          senza query (indietro del browser, un widget) resta la scheda
//          della pagina, come oggi. ⛔ Ma la navigazione che la scheda attiva
//          fa su se stessa (la query ripulita con `replace`, il clic sulla
//          sua linguetta) resta sempre li'.
export function sceltaDellaScheda(tabs, to, intenzione) {
  if (intenzione === INTENZIONE.NUOVA) return { nuova: true }
  if (intenzione === INTENZIONE.MENU) {
    if (tabs.serveFarePosto(to.path, { nuova: true })) return { nuova: true }
    return tabs.chiediSceltaScheda(to.path)
  }
  if (tabs.activeTab?.path === to.path) return { resta: true }
  if (Object.keys(to.query ?? {}).length > 0) return { nuova: true }
  return { resta: true }
}

// Scopo: apre (o ritrova) la scheda della rotta `to`; `false` se l'operatore
//        ha annullato una delle domande o se non c'e' posto. `label` e `icon`
//        li risolve il guard (traduzioni e menu).
export async function apriSchedaDellaRotta(tabs, to, { label, icon }) {
  const intenzione = tabs.prendiIntenzione(to.path)
  let nuova = false
  let pagina = null
  // ⭐ PIU' SCHEDE DELLA STESSA PAGINA: solo le rotte col flag `meta.piuSchede`
  //    (D2), e solo se la pagina e' gia' aperta.
  if (to.meta?.piuSchede === true && tabs.schedeDelPercorso(to.path).length > 0) {
    const scelta = await sceltaDellaScheda(tabs, to, intenzione)
    if (!scelta) return false
    if (scelta.vai) tabs.activateTab(scelta.vai)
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
      tabs.activateTab(risposta.vai)
      nuova = false
    } else {
      for (const id of risposta) tabs.removeTab(id)
    }
  }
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
