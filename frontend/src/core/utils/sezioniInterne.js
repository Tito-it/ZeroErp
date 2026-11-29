// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: ⭐ LE SEZIONI DEL LIVELLO DAVANTI, DA TASTIERA (Tid, 2026-11-29).
//        Alt+Maiusc+PagGiù / PagSu (`SHORTCUTS.NEXT_SECTION`/`PREV_SECTION`,
//        in `AppLayout`) passano alla sezione successiva / precedente (le
//        `Tabs` di PrimeVue: «Dati», «Indirizzi», «Note»…) di quello che
//        l'operatore ha davanti — la regola di `useScorciatoie`. Senza Maiusc
//        (`NEXT_TAB`/`PREV_TAB`) ci si sposta FRA le schede dell'app; con
//        Maiusc DENTRO. Lo ereditano tutte le `Tabs` di pagine, drawer e
//        dialog: nessuno scrive niente.
//
// ⭐ IL LIVELLO DAVANTI: il dialog in cima (`dialogInCima`), altrimenti il
//    drawer in cima (`elementoDrawerInCima`, la radice che `AppDrawer` dichiara
//    alla pila), altrimenti la pagina (il pannello principale di `AppLayout`;
//    con lo split, quello di sinistra, dove si lavora). Coperto ma senza
//    elemento (i filtri compatti) = niente: il tasto non scivola sul livello
//    sotto.
// ⭐ LE SEZIONI SI LEGGONO DAL CONTRATTO ARIA delle `Tabs` (`role="tablist"`,
//    `role="tab"`, `aria-selected`), e si cambiano col CLIC sulla scheda: la
//    stessa strada del mouse, quindi `v-model`, `lazy` e i watch del drawer
//    vedono un cambio come gli altri. Nessun drawer scrive niente.
// ⚠️ Se il livello ha schede annidate (una sezione con le sue sotto-schede),
//    vale il PRIMO elenco visibile in ordine di pagina: quello esterno.
// ⚠️ Le schede spente (`data-p-disabled="true"`) si saltano. Il giro è
//    ciclico, come quello delle schede dell'app (`tabs.activateNextTab`).
// ------------------------------------------------------------
import { dialogInCima } from './escapeSoloInCima'
import { drawerAperti, elementoDrawerInCima } from '../composables/useDrawerInCima'

// Scopo: il contenitore del livello davanti. `coperto` dice se un dialog o
//        un drawer copre la pagina: coperto senza contenitore = un livello che
//        non si sa dove sia. Scoperto, il contenitore e' `pagina()`.
export function livelloInPrimoPiano(doc = document, { pagina = () => null, drawer = elementoDrawerInCima, aperti = drawerAperti } = {}) {
  const dialog = dialogInCima(doc)
  if (dialog) return { coperto: true, contenitore: dialog }
  if (aperti() > 0) return { coperto: true, contenitore: drawer() }
  return { coperto: false, contenitore: pagina() }
}

// Una sezione nascosta (la tab di un KeepAlive, un pannello non attivo) non
// conta. Iniettabile per i test: jsdom non calcola il layout.
const aVideo = (el) => el.offsetParent !== null || el.getClientRects().length > 0

// Scopo: passa alla sezione successiva (verso = 1) o precedente (-1) del
//        primo elenco di schede visibile in `contenitore`. Torna true se ha
//        cambiato sezione.
export function cambiaSezione(contenitore, verso, { visibile = aVideo } = {}) {
  if (!contenitore) return false
  const elenco = [...contenitore.querySelectorAll('[role="tablist"]')].find(visibile)
  if (!elenco) return false
  const schede = [...elenco.querySelectorAll('[role="tab"]')]
    .filter((s) => s.getAttribute('data-p-disabled') !== 'true')
  if (schede.length < 2) return false
  const attuale = schede.findIndex((s) => s.getAttribute('aria-selected') === 'true')
  const prossima = schede[(attuale + verso + schede.length) % schede.length]
  prossima.click()
  prossima.focus?.()
  return true
}
