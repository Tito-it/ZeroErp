// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: ⭐ ESCE SOLO IL DRAWER IN CIMA (2026-10-04, ok Tid: «da pensare da
//        subito come standard»). Il gemello di `escapeSoloInCima` per i
//        drawer: lo usa `AppDrawer`, e il chiamante non scrive niente.
//
// ⚠️ IL DIFETTO. In PrimeVue 4 ogni `Drawer` aperto registra il suo listener
//    `keydown` su `document`: con due drawer impilati, ESC li chiudeva TUTTI E
//    DUE. Il padre usciva (con la SUA conferma, che del figlio non sa niente)
//    e smontava il figlio, modifiche comprese, senza chiedere. Trovato il
//    2026-10-03 portando la versione di template nel suo drawer; il difetto
//    era gia' di ogni drawer che ne apre un altro sopra di se'.
//
// ⭐ LA REGOLA. Una PILA dei drawer visibili, nell'ordine di apertura: l'uscita
//    (X, ESC, clic fuori, Annulla) e' ammessa solo al drawer in cima. Gli altri
//    la ignorano: ESC la gestisce chi sta sopra, con la sua conferma.
//    ⛔ Pila di MODULO, non `provide`/`inject`: meta' dei drawer figli e'
//    montata ACCANTO al padre, fuori dal suo slot (le note di ordini, DDT,
//    preventivi; i sotto-drawer di articolo e soggetto), e un registro
//    sull'albero dei componenti non li vedrebbe.
//
// ⚠️ ESC dello stesso evento: padre e figlio lo ricevono entrambi, ma la pila
//    cambia solo al ridisegno successivo (la prop `visible` si aggiorna dopo):
//    durante l'evento il figlio e' ancora in cima, e il padre lo ignora.
// ⚠️ Una tab in KeepAlive tiene montato il suo drawer: `AppDrawer` lo
//    SOSPENDE a tab disattivata (`sospendi`) e lo riprende alla riattivazione
//    (`riprendi`), o il drawer di un'altra tab resterebbe «sotto» per sempre.
//    ⛔ Sospeso, non tolto: resta in pila al SUO posto. Fino al 2026-12-08 la
//    disattivazione lo toglieva (`esce`) e la riattivazione lo rimetteva in
//    cima (`entra`). Con una pila (ordine -> offerta) Vue riattiva per primo
//    il drawer montato per ultimo (gli `onActivated` profondi si mettono in
//    TESTA alla lista della radice del KeepAlive): l'offerta rientrava prima
//    dell'ordine, e in cima finiva l'ordine. ESC chiudeva il padre con il
//    figlio davanti (collaudo del giro 4 di brief-fe-content-tab-piu-schede-
//    stessa-pagina, Tid).
//
// ⭐ DOVE STA IL DRAWER IN CIMA (2026-11-29, Tid). Chi passa `elemento` (la
//    radice del contenuto) lo rende trovabile con `elementoDrawerInCima()`:
//    i tasti delle SEZIONI interne (Alt+PagGiù/PagSu, `sezioniInterne.js`)
//    agiscono sul drawer davanti, e solo lui sa dove sono le sue schede.
//    Un drawer senza `elemento` (i filtri compatti di `FiltriLista`) resta in
//    pila, e in cima dà `null`: il tasto non fa niente, non agisce su quello
//    sotto.
//
// Uso (in `AppDrawer`):
//   const { inCima, sospendi, riprendi } = useDrawerInCima(() => props.visible, () => corpo.value)
//   function chiudi() { if (!inCima.value) return; ... }

import { computed, getCurrentScope, onScopeDispose, shallowRef, watch } from 'vue'

const pila = shallowRef([])
// I drawer della pila che non sono a video (la loro tab e' disattivata). Non
// contano: davanti c'e' l'ultimo dei drawer NON sospesi.
const sospesi = shallowRef(new Set())
const attivi = computed(() => pila.value.filter((x) => !sospesi.value.has(x)))
// La radice di ogni drawer che l'ha dichiarata, per id. Non reattiva: si
// legge al momento del tasto.
const elementi = new Map()

// `AppDrawer` fornisce ai suoi figli il proprio `inCima`: chi vive DENTRO un
// drawer (la barra di una lista, `useScorciatoie`) sa cosi' se il suo
// livello e' quello davanti. Assente = il livello della pagina.
export const DRAWER_IN_CIMA_KEY = Symbol('drawer-in-cima')

// Scopo: quanti drawer sono aperti. Lo legge `useScorciatoie` (la pagina e'
//        davanti solo senza drawer aperti), e i test.
export function drawerAperti() {
  return attivi.value.length
}

// Scopo: gli id dei drawer aperti e a video, dal fondo alla cima. Lo legge
//        `AppDialog`, per sapere se un drawer gli si e' aperto sopra.
export function drawerAttivi() {
  return attivi.value
}

// Scopo: la radice del contenuto del drawer in cima, o null (nessun drawer,
//        o quello in cima non l'ha dichiarata).
export function elementoDrawerInCima() {
  const id = attivi.value.at(-1)
  return (id && elementi.get(id)?.()) || null
}

export function useDrawerInCima(visibile, elemento = null) {
  const id = Symbol('drawer')
  if (elemento) elementi.set(id, elemento)

  function esce() {
    if (pila.value.includes(id)) pila.value = pila.value.filter((x) => x !== id)
    riprendi()
  }
  // Fuori da video e di nuovo a video, senza perdere il posto nella pila.
  function sospendi() {
    if (!sospesi.value.has(id)) sospesi.value = new Set([...sospesi.value, id])
  }
  function riprendi() {
    if (!sospesi.value.has(id)) return
    const resto = new Set(sospesi.value)
    resto.delete(id)
    sospesi.value = resto
  }
  // Riaprire sposta in cima: un drawer gia' in pila non si duplica.
  function entra() {
    pila.value = [...pila.value.filter((x) => x !== id), id]
  }

  watch(visibile, (v) => (v ? entra() : esce()), { immediate: true })
  if (getCurrentScope()) {
    onScopeDispose(() => {
      esce()
      elementi.delete(id)
    })
  }

  const inCima = computed(() => attivi.value.at(-1) === id)
  return { inCima, entra, esce, sospendi, riprendi }
}
