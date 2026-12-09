// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: ⭐ LO STORE DI PAGINA, UNO PER SCHEDA — due schede della stessa
//        pagina hanno due liste, coi loro filtri. Brief
//        brief-fe-content-tab-piu-schede-stessa-pagina, §5.3, giro 2
//        (2026-12-07, ok Tid).
//
// ⭐ LA FORMA e' quella di `storePerIstanza`: il file dello store dichiara
//    COME si costruisce lo store dato un id, e riceve un `useXxxStore()` con
//    lo stesso nome di prima. Convertire una pagina e' una riga:
//
//        export const usePreventiviStore = storeDellaScheda('vendite-preventivi',
//          (id) => defineStore(id, () => { ... }, { userScoped: true }))
//
//    Cambia la DURATA: `storePerIstanza` vive quanto il componente, questo
//    quanto la SCHEDA.
//
// ⭐ QUALE STORE RICEVE CHI CHIAMA — lo decide l'id della scheda fornito dal
//    contenitore (`core/scheda.js`), che segue l'albero dei componenti:
//    * dentro una scheda, drawer teleportati compresi: `<idBase>@<id scheda>`.
//      Tutti i componenti della scheda ricevono lo stesso; nello split, quello
//      della scheda pinnata;
//    * in un componente SENZA scheda (il drawer del bersaglio in `App.vue`,
//      la topbar, uno spec che monta un componente): lo store unico
//      `<idBase>`, come prima della conversione. E' una scelta (Tid,
//      2026-12-07), non un ripiego: quei componenti non sono di una scheda, e
//      dargli lo store della scheda a video li farebbe scrivere nella sua
//      lista;
//    * ⛔ FUORI DA UN SETUP (un'azione di un altro store, una callback
//      asincrona): ERRORE. Li' la scheda non si puo' sapere, e uno store
//      scelto a caso scriverebbe nella lista sbagliata senza dirlo. Gli spec
//      che chiamano lo store direttamente passano da `nellaScheda`.
//
// ⭐ MUORE CON LA SCHEDA, non con il componente: il rimontaggio della vista e
//    il pannello dello split ritrovano lo stesso store. Il building block
//    segue le schede aperte (`useTabsStore().tabs`): coglie ogni modo di
//    chiuderle (la X, «chiudi le altre», il limite, il logout).
//    ⚠️ La distruzione avviene DOPO lo smontaggio della vista (la potatura
//    del KeepAlive e' un effetto `post`): una vista ancora a video non legge
//    mai uno store distrutto.
//
// ⭐ GLI ULTIMI FILTRI DELLA PAGINA (D8). Alla chiusura della scheda lo store
//    «di casa» salva i suoi filtri sotto il NOME della rotta della scheda;
//    lo store di casa di una scheda nuova li riprende se la pagina non e'
//    aperta in nessun'altra scheda, altrimenti parte dai filtri iniziali.
//    * «Di casa» lo dichiara la VISTA della pagina:
//      `usePreventiviStore({ diCasa: true })`. Un drawer che prende in
//      prestito lo store (il soggetto aperto da Preventivi) lo chiama senza
//      opzioni: non salva e non riprende, se no scriverebbe nei ricordi della
//      pagina Soggetti lo stato di un drawer (§11.4 del brief).
//    * Si ricordano i FILTRI, non le righe: di default `filters` della lista
//      (`useListaStoreCore`), riportato alla prima pagina. Uno store senza
//      `filters` non ricorda niente, a meno che dichiari `ricorda`.
//    * Solo in memoria: dopo un ricaricamento si riparte dai filtri iniziali
//      (D9). Al logout si cancellano.
// ------------------------------------------------------------

import { createApp, effectScope, hasInjectionContext, inject, nextTick, ref, watch } from 'vue'
import { getActivePinia } from 'pinia'
import { SCHEDA_KEY } from '../scheda'
import { useTabsStore } from '../../stores/tabs'
import { registerUserScopedResetter } from '../pinia-plugins/auto-reset'
import { clonaFiltri } from '../utils/clonaFiltri'
import { distruggiStore } from './storePerIstanza'

// Cosa si ricorda di default: i filtri della lista, dalla prima pagina.
// Esportato per chi ricorda QUALCOSA IN PIU' dei filtri e li compone con
// questo (le fatture: il collegamento d'arrivo, che il banner dichiara).
export const RICORDA_FILTRI = {
  leggi(store) {
    return store.filters ? { ...clonaFiltri(store.filters), offset: 0 } : undefined
  },
  scrivi(store, filtri) {
    if (store.filters) store.filters = { ...store.filters, ...clonaFiltri(filtri) }
  },
}

// Lo stato del building block, per istanza di Pinia: in HMR e negli spec ce
// ne sono piu' d'una, e gli store di una non devono finire nell'altra.
//   schede:  id scheda → Map(idBase → { store, diCasa, ricorda })
//   rottaDi: id scheda → nome della sua rotta
//   ricordi: nome della rotta → Map(idBase → filtri della pagina)
const stati = new WeakMap()

function statoDi(pinia) {
  let stato = stati.get(pinia)
  if (!stato) {
    stato = { schede: new Map(), rottaDi: new Map(), ricordi: new Map() }
    stati.set(pinia, stato)
    seguiLeSchede(pinia, stato)
  }
  return stato
}

// Scopo: alla chiusura di una scheda salva i ricordi dei suoi store di casa
//        e li distrugge. Uno scope staccato: il primo `useXxxStore()` nasce
//        nel setup di un componente, e lo scope del componente fermerebbe il
//        watch al suo smontaggio.
function seguiLeSchede(pinia, stato) {
  const tabs = useTabsStore(pinia)
  const daDistruggere = []
  const chiusure = ref(0)
  effectScope(true).run(() => {
    // ⚠️ `sync`: i ricordi si salvano subito, nello stesso giro della
    //    chiusura. Al logout `closeAll` gira dentro il reset degli store, e i
    //    ricordi si cancellano subito dopo: salvati piu' tardi, i filtri
    //    dell'utente uscito sopravviverebbero al logout.
    watch(() => tabs.tabs.map(t => t.id), (aperte, prima) => {
      const ancoraAperte = new Set(aperte)
      for (const schedaId of prima ?? []) {
        if (ancoraAperte.has(schedaId) || !stato.schede.has(schedaId)) continue
        salvaRicordi(stato, schedaId)
        daDistruggere.push(...stato.schede.get(schedaId).values())
        stato.schede.delete(schedaId)
        stato.rottaDi.delete(schedaId)
        chiusure.value += 1
      }
    }, { flush: 'sync' })
    // La distruzione dopo il giro di render che smonta la vista: un effetto
    // `post` gira nello stesso giro della potatura del KeepAlive, e
    // `nextTick` da li' arriva a giro finito. ⚠️ Un contatore e non il numero
    // delle schede: chiusa una e aperta un'altra nello stesso giro (il guard
    // al limite) il numero non cambia.
    watch(chiusure, () => nextTick(() => distruggi(daDistruggere)), { flush: 'post' })
  })
}

function distruggi(daDistruggere) {
  for (const voce of daDistruggere.splice(0)) distruggiDellaScheda(voce.store)
}

// Lo store e la sua definizione: l'id non torna (gli id delle schede non si
// riusano), e la definizione trattenuta crescerebbe a ogni scheda aperta.
function distruggiDellaScheda(store) {
  definizioni.delete(store.$id)
  distruggiStore(store)
}

function salvaRicordi(stato, schedaId) {
  const rotta = stato.rottaDi.get(schedaId)
  if (!rotta) return
  for (const [idBase, voce] of stato.schede.get(schedaId)) {
    if (!voce.diCasa) continue
    const valore = voce.ricorda.leggi(voce.store)
    if (valore === undefined) continue
    const ricordi = stato.ricordi.get(rotta) ?? new Map()
    ricordi.set(idBase, valore)
    stato.ricordi.set(rotta, ricordi)
  }
}

// Al logout i ricordi della pagina si cancellano: sono dell'utente uscito.
// Gli store delle schede si distruggono con le schede (`closeAll`).
registerUserScopedResetter(() => {
  const pinia = getActivePinia()
  stati.get(pinia)?.ricordi.clear()
})

// Scopo: da `(idBase, definisci)` a un `useXxxStore()` per scheda.
//        `definisci(id)` ritorna la funzione `useStore` di Pinia per quell'id.
//        `opzioni.ricorda`: `{ leggi(store), scrivi(store, valore) }`, cosa
//        lo store di casa ricorda alla chiusura; di default i `filters`.
export function storeDellaScheda(idBase, definisci, { ricorda = RICORDA_FILTRI } = {}) {
  return function useStoreDellaScheda({ diCasa = false } = {}) {
    if (!hasInjectionContext()) {
      throw new Error(`[storeDellaScheda] ${idBase}: chiamato fuori da un setup, `
        + 'la scheda non si puo\' sapere. Va chiamato nel setup di un componente '
        + '(negli spec: nellaScheda).')
    }
    const schedaId = inject(SCHEDA_KEY, null)
    if (!schedaId) return definizione(idBase, definisci, idBase)()

    const id = `${idBase}@${schedaId}`
    const useStore = definizione(idBase, definisci, id)
    const store = useStore()
    const stato = statoDi(store._p)
    let voci = stato.schede.get(schedaId)
    if (!voci) {
      voci = new Map()
      stato.schede.set(schedaId, voci)
    }
    let voce = voci.get(idBase)
    if (!voce) {
      voce = { store, diCasa: false, ricorda }
      voci.set(idBase, voce)
      const tabs = useTabsStore(store._p)
      const scheda = tabs.tabs.find(t => t.id === schedaId)
      if (scheda) {
        if (scheda.rotta) stato.rottaDi.set(schedaId, scheda.rotta)
        if (diCasa) riprendiRicordi(stato, tabs, scheda, idBase, voce)
      } else {
        // La scheda e' gia' chiusa: la sua vista sta per essere smontata e un
        // figlio nasce nell'ultimo render. Lo store va via con lei.
        voci.delete(idBase)
        if (!voci.size) stato.schede.delete(schedaId)
        nextTick(() => distruggiDellaScheda(store))
      }
    }
    if (diCasa) voce.diCasa = true
    return store
  }
}

// Una definizione Pinia per id, sempre la stessa: `defineStore` a ogni
// chiamata costruirebbe una funzione nuova per lo stesso store.
const definizioni = new Map()
function definizione(idBase, definisci, id) {
  let useStore = definizioni.get(id)
  if (!useStore) {
    useStore = definisci(id)
    definizioni.set(id, useStore)
  }
  return useStore
}

// La pagina riprende gli ultimi filtri solo se non e' aperta in un'altra
// scheda: chi apre la seconda scheda di una pagina parte dai filtri iniziali.
function riprendiRicordi(stato, tabs, scheda, idBase, voce) {
  if (!scheda.rotta) return
  const altraAperta = tabs.tabs.some(t => t.id !== scheda.id && t.rotta === scheda.rotta)
  if (altraAperta) return
  const valore = stato.ricordi.get(scheda.rotta)?.get(idBase)
  if (valore !== undefined) voce.ricorda.scrivi(voce.store, valore)
}

// Scopo: lo store di casa della scheda `schedaId` (il primo, se la vista ne
//        dichiara piu' d'uno), o `null`: scheda di una pagina non convertita,
//        o vista non ancora montata. Lo legge il riassunto dei filtri della
//        scheda (`useRiassuntoScheda`, D12).
// ⚠️ Non reattivo sulla NASCITA dello store: chi lo legge in un render lo
//    rilegge al render dopo. I filtri, una volta trovato lo store, lo sono.
export function storeDiCasa(schedaId, pinia = getActivePinia()) {
  const voci = pinia ? stati.get(pinia)?.schede.get(schedaId) : null
  if (!voci) return null
  for (const voce of voci.values()) {
    if (voce.diCasa) return voce.store
  }
  return null
}

// Scopo: negli spec, chiama `fn` come se fosse nel setup di un componente
//        della scheda `schedaId` (`null`: senza scheda).
export function nellaScheda(schedaId, fn) {
  const app = createApp({})
  app.provide(SCHEDA_KEY, schedaId)
  return app.runWithContext(fn)
}
