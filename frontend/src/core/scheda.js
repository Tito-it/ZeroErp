// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: ⭐ LA SCHEDA DI CHI STA DENTRO — il contenitore che avvolge la vista
//        di una content tab e dice ai suoi figli (drawer compresi) di quale
//        scheda sono. Brief brief-fe-content-tab-piu-schede-stessa-pagina,
//        §5.1, giro 1 (2026-12-07).
//
// ⭐ PERCHE' UN CONTENITORE e non «la scheda attiva». La vista non puo'
//    chiedere allo store quale scheda e' attiva: nel pannello dello split la
//    sua scheda e' quella PINNATA, e sotto KeepAlive una vista resta viva
//    anche quando la sua scheda non e' davanti. La scheda la sa solo chi la
//    rende — `AppLayout` per il pannello principale, `SplitReadonlyPanel` per
//    lo split — e la consegna con provide. L'inject segue l'albero dei
//    componenti e non il DOM: un drawer teleportato sul body riceve la
//    scheda di chi l'ha aperto.
//
// ⭐ PERCHE' UN COMPONENTE PER SCHEDA, CON IL NOME DELLA SCHEDA. `KeepAlive`
//    non toglie un'istanza dalla cache per chiave: la toglie solo quando il
//    NOME del componente esce da `include`. Con la chiave per scheda
//    un'istanza chiusa non verrebbe mai riusata: resterebbe in cache coi
//    watcher vivi, occupando un posto e facendo scartare le schede vive.
//    Ogni scheda ha quindi il suo contenitore, di nome `scheda:<id>`, e
//    `AppLayout` mette in `include` i nomi delle sole schede aperte: chiusa
//    una scheda, KeepAlive smonta la sua istanza (la potatura).
// ⚠️ Le pagine senza scheda (home, pagine d'errore) hanno UN contenitore
//    dal nome fisso, sempre in `include`: restano in cache, una per NOME di
//    rotta (lo dice la chiave in `AppLayout`), cioe' un insieme chiuso. Per
//    questo il KeepAlive non ha `max`: un limite farebbe scartare, prima o
//    poi, la vista di una scheda aperta.
// ------------------------------------------------------------
import { defineComponent, h, hasInjectionContext, inject, provide } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useTabsStore } from '../stores/tabs'

export const SCHEDA_KEY = Symbol('scheda')

// Il nome del contenitore delle pagine senza scheda.
export const NOME_SENZA_SCHEDA = 'senza-scheda'

// Scopo: il nome del contenitore di una scheda, quello che va in `include`.
export function nomeContenitore(schedaId) {
  return `scheda:${schedaId}`
}

// Scopo: l'id della scheda di chi chiama, o `null` fuori da una scheda (la
//        home, un test senza contenitore, una chiamata fuori da un setup).
export function useSchedaId() {
  if (!hasInjectionContext()) return null
  return inject(SCHEDA_KEY, null)
}

// Scopo: `() => boolean`: la scheda di chi chiama e' quella attiva? Fuori da
//        una scheda (la home, un pannello senza scheda, uno spec) risponde
//        sempre si': non c'e' un'altra scheda con cui contendersi l'URL.
// ⭐ La domanda dei link diretti (§5.5 di brief-fe-content-tab-piu-schede-
//    stessa-pagina, giro 3): sotto KeepAlive i watcher di una vista restano
//    vivi anche quando la sua scheda non e' davanti, e due schede della
//    stessa pagina vedono lo stesso URL. Il link lo consuma solo la scheda
//    attiva, cioe' quella in cui il guard ha fatto atterrare la navigazione.
//    La leggono `useIngressoDaQuery` e `useSearchTable` (D7).
export function useSonoSchedaAttiva() {
  const schedaId = useSchedaId()
  if (!schedaId) return () => true
  const tabs = useTabsStore()
  return () => tabs.activeTabId === schedaId
}

// Scopo: la rotta della scheda di chi chiama, non quella a video. Fuori da
//        una scheda (la home, uno spec senza contenitore) e' `useRoute()`.
//        Va chiamata nel setup.
// ⭐ PERCHE' NON `useRoute()` (D17 di brief-fe-content-tab-piu-schede-stessa-
//    pagina, giro 5): `useRoute()` e' la rotta A VIDEO. Sotto KeepAlive una
//    vista vive anche quando la sua scheda non e' davanti, e nello split la
//    vista della scheda pinnata nasce mentre a video c'e' un'altra pagina:
//    una vista che legge da li' cio' che la sua pagina dichiara (`meta.coda`,
//    `meta.famiglia`) legge la pagina di un'altra scheda.
// ⭐ La rotta si risolve UNA volta dal percorso della scheda: il percorso e'
//    un attributo fisso della scheda (una pagina diversa e' un'altra scheda),
//    e lo split risolve il componente allo stesso modo (`SplitReadonlyPanel`).
//    Il risultato non e' reattivo, e non serve: non cambia.
// ⚠️ Serve a leggere cio' che la PAGINA dichiara (`meta`, `name`, `params`).
//    La query del link diretto non si legge da qui: la consuma la scheda
//    attiva con `useIngressoDaQuery` (D15).
export function useRottaDellaScheda() {
  const schedaId = useSchedaId()
  const scheda = schedaId ? useTabsStore().tabs.find(t => t.id === schedaId) : null
  // Senza la scheda (gia' chiusa mentre la vista nasce) non c'e' altro da
  // leggere che la rotta a video: e' quella in cui la scheda stava.
  if (!scheda) return useRoute()
  return useRouter().resolve(scheda.path)
}

// Scopo: costruisce un contenitore. Rende la vista che riceve in `vista` e
//        fornisce ai figli l'id della scheda.
function creaContenitore(nome, schedaId) {
  return defineComponent({
    name: nome,
    props: { vista: { type: [Object, Function], required: true } },
    setup(props) {
      provide(SCHEDA_KEY, schedaId)
      return () => h(props.vista)
    },
  })
}

// Un contenitore per scheda, sempre lo stesso: un componente nuovo a ogni
// render sarebbe per KeepAlive un'altra vista, e la smonterebbe.
const contenitori = new Map()
const senzaScheda = creaContenitore(NOME_SENZA_SCHEDA, null)

// Scopo: il contenitore della scheda `schedaId`; senza scheda, quello delle
//        pagine senza scheda.
export function contenitoreScheda(schedaId) {
  if (!schedaId) return senzaScheda
  let contenitore = contenitori.get(schedaId)
  if (!contenitore) {
    contenitore = creaContenitore(nomeContenitore(schedaId), schedaId)
    contenitori.set(schedaId, contenitore)
  }
  return contenitore
}

// Scopo: dimentica i contenitori delle schede non piu' aperte. Li chiama
//        chi conosce le schede (`AppLayout`) quando la fila cambia: gli id
//        non si riusano, quindi un contenitore dimenticato non serve piu'.
export function dimenticaContenitori(idAperti) {
  const aperti = new Set(idAperti)
  for (const id of contenitori.keys()) {
    if (!aperti.has(id)) contenitori.delete(id)
  }
}
