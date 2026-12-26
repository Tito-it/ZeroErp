// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Le colonne di `<ListaConfigurabile>` si allargano e si stringono col
//        mouse, dal bordo destro dell'intestazione (Tid, 2026-12-26). Il gesto
//        cambia la `larghezza` della configurazione, la stessa di «Personalizza
//        colonne»: la lista diventa «Temporanea», e la salva l'utente.
//
// ⛔ NON il `resizableColumns` di PrimeVue: scrive le larghezze per conto suo in
//    un foglio di stile, e il conto del packing (`useResponsiveColumns`) non
//    varrebbe piu'. Qui la larghezza resta una sola, quella che il packing somma.
// ⭐ Durante il gesto si muove solo una linea; la larghezza cambia al rilascio.
//    Le colonne che si ritirano a meta' trascinamento disorientano, e ogni
//    cambio ridisegna la tabella.
// ⛔ La larghezza si ferma a `larghezzaMassima(codice)`: oltre, il packing
//    ritirerebbe proprio la colonna che si sta allargando, o comparirebbe la
//    scrollbar orizzontale.
// ------------------------------------------------------------

import { onBeforeUnmount, ref } from 'vue'

// I limiti di una larghezza scelta dall'utente, col mouse o nella modale.
export const LIMITI_LARGHEZZA_COLONNA = { min: 40, max: 800, step: 20 }

// Sotto questo spostamento (px) e' un clic, non un trascinamento.
const SOGLIA_GESTO = 3

// Scopo: la larghezza da DICHIARARE perche' la colonna sia resa larga `resa`.
//        Con la colonna azioni lo spazio che avanza va a lei, e le due
//        coincidono. Senza, il browser lo divide fra le colonne in proporzione
//        alla larghezza dichiarata: `resa = w * totale / (w + altre)`.
//        `totale`: la larghezza resa della tabella; `altre`: la somma delle
//        larghezze dichiarate delle altre colonne.
export function larghezzaDaDichiarare(resa, { haAzioni, totale, altre }) {
  const resto = totale - resa
  if (haAzioni || resto <= 0 || altre >= resto) return Math.round(resa)
  return Math.round((resa * altre) / resto)
}

// Scopo: la larghezza (px) che serve a mostrare per intero intestazione e
//        celle a video di una colonna. Misura il contenuto liberato dal tetto
//        della cella, e lo rimette com'era prima che il browser disegni.
function larghezzaDelContenuto(maniglia) {
  const th = maniglia.closest('th')
  const indice = th.cellIndex
  const celle = [maniglia.parentElement]
  for (const tr of th.closest('table').querySelectorAll('tbody > tr')) {
    const td = tr.children[indice]
    // Le righe a tutta larghezza (espansione, note) non hanno questa colonna.
    const cella = td?.colSpan === 1 ? td.querySelector(':scope > .app-lista-cella') : null
    if (cella) celle.push(cella)
  }
  const presenti = celle.filter(Boolean)
  const prima = presenti.map((el) => el.style.cssText)
  presenti.forEach((el) => {
    el.style.cssText += ';width:max-content;min-width:0;max-width:none'
  })
  const larghezze = presenti.map((el) => {
    const stile = getComputedStyle(el.parentElement)
    return el.getBoundingClientRect().width
      + (parseFloat(stile.paddingLeft) || 0) + (parseFloat(stile.paddingRight) || 0)
  })
  presenti.forEach((el, i) => { el.style.cssText = prima[i] })
  // +1: gli arrotondamenti del browser non devono far tornare l'ellissi.
  return Math.ceil(Math.max(0, ...larghezze)) + 1
}

// Param:
//   - containerRef: il root della lista (la linea si posiziona su di lui);
//   - haAzioni: ref, la lista ha la colonna azioni;
//   - sommaDichiarate: () => somma delle larghezze dichiarate a video, chrome
//     compreso;
//   - larghezzaMassima: (codice) => px (`useResponsiveColumns`);
//   - applica: (codice, larghezza) => scrive la larghezza nella config.
// Ritorna: { guida, inizia, adatta }. `guida` e' `{ left, top, height }` durante
//   il gesto, altrimenti null.
export function useRidimensionaColonne({
  containerRef, haAzioni, sommaDichiarate, larghezzaMassima, applica,
}) {
  const guida = ref(null)
  let ferma = null

  // Scopo: porta la colonna alla larghezza resa chiesta, dentro i limiti.
  function porta(th, col, dichiarata, resa) {
    const { min } = LIMITI_LARGHEZZA_COLONNA
    const larghezza = Math.max(min, larghezzaDaDichiarare(resa, {
      haAzioni: haAzioni.value,
      totale: th.closest('table').getBoundingClientRect().width,
      altre: sommaDichiarate() - dichiarata,
    }))
    if (larghezza !== dichiarata) applica(col.codice, larghezza)
  }

  function massimo(col, attuale) {
    // Una colonna gia' oltre il limite (allargata su uno schermo piu' grande)
    // non si stringe da sola al primo tocco.
    return Math.max(attuale, Math.min(LIMITI_LARGHEZZA_COLONNA.max, larghezzaMassima(col.codice)))
  }

  function inizia(event, col, dichiarata) {
    if (event.button !== 0) return
    ferma?.()
    const maniglia = event.currentTarget
    const th = maniglia.closest('th')
    const rettangolo = th.getBoundingClientRect()
    const base = containerRef.value.getBoundingClientRect()
    const fondo = th.closest('table').parentElement.getBoundingClientRect().bottom
    const { min } = LIMITI_LARGHEZZA_COLONNA
    const max = massimo(col, rettangolo.width)
    const partenza = event.clientX
    let resa = rettangolo.width
    let mosso = false

    function muovi(e) {
      const delta = e.clientX - partenza
      if (!mosso && Math.abs(delta) < SOGLIA_GESTO) return
      mosso = true
      resa = Math.min(max, Math.max(min, rettangolo.width + delta))
      guida.value = {
        left: rettangolo.left - base.left + resa,
        top: rettangolo.top - base.top,
        height: fondo - rettangolo.top,
      }
    }
    function rilascia() {
      ferma()
      if (mosso) porta(th, col, dichiarata, resa)
    }
    ferma = () => {
      maniglia.removeEventListener('pointermove', muovi)
      maniglia.removeEventListener('pointerup', rilascia)
      maniglia.removeEventListener('pointercancel', ferma)
      guida.value = null
      ferma = null
    }
    // La cattura tiene il gesto sulla maniglia anche fuori dall'intestazione.
    maniglia.setPointerCapture?.(event.pointerId)
    maniglia.addEventListener('pointermove', muovi)
    maniglia.addEventListener('pointerup', rilascia)
    maniglia.addEventListener('pointercancel', ferma)
  }

  // Scopo: doppio clic — la colonna larga quanto il contenuto a video.
  function adatta(event, col, dichiarata) {
    const th = event.currentTarget.closest('th')
    const attuale = th.getBoundingClientRect().width
    const serve = larghezzaDelContenuto(event.currentTarget)
    porta(th, col, dichiarata, serve > attuale ? Math.min(serve, massimo(col, attuale)) : serve)
  }

  onBeforeUnmount(() => ferma?.())

  return { guida, inizia, adatta }
}
