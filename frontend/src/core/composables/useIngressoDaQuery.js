// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: I PARAMETRI D'INGRESSO di una vista (`?open=<id>`, `?tab=`,
//        `?competenza=`…): letti quando arrivano, applicati UNA volta, tolti
//        dalla query. `useIngressoDaQuery({ nomeRotta, gestori, alRientro })`,
//        con `gestori = { parametro: (valoreGrezzo, arrivati) => … }`.
//        Ritorna `{ arrivatiAlMontaggio }`.
// Note: estratto il 2026-11-11 (regola del 2, ok Tid). Il deep-link `?open=`
//       era scritto a mano in `LottiListView` e `ContrattiListView`, ognuno
//       sbagliato in un punto diverso (vedi sotto); il terzo lo chiedevano
//       articoli e promo, per il BERSAGLIO di un errore (brief-db-revisione-
//       dbops, S-BE-1). Lo scheletro e' quello di `useTabDaQuery`, che ora ci
//       si appoggia.
// ------------------------------------------------------------
import { nextTick, onActivated, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useSonoSchedaAttiva } from '../scheda'

// ── Le quattro cose che si dimenticano (e che le copie avevano dimenticato) ──
//
//  1. ⛔ **Il guard sulla propria rotta.** Sotto KeepAlive i watcher di una
//     vista in cache restano vivi: senza il guard, `ContrattiListView`
//     reagiva a un `?open=` diretto ai LOTTI — apriva il contratto con quel
//     numero e ripuliva una query non sua.
//  2. ⚠️ **Servono `watch` E `onActivated`.** `onActivated` prende l'arrivo da
//     un'altra rotta (la vista in cache non rimonta); il `watch` prende la
//     query che cambia restando sulla pagina. `LottiListView` aveva il solo
//     `onActivated`: dal toast di un errore sui lotti, il «Apri lotto» non
//     apriva niente.
//  3. ⚠️ **La query si pulisce dopo l'uso, in UNA `replace`.** Lasciarla
//     riaprirebbe il pannello a ogni refresh; due `replace` di fila partono
//     dalla stessa query vecchia e la seconda rimette cio' che la prima aveva
//     tolto.
//  4. ⛔ **La scheda attiva** (2026-12-07, D15 di brief-fe-content-tab-piu-
//     schede-stessa-pagina). Due schede della stessa pagina hanno la stessa
//     rotta, e il guard sul nome risponde si' per entrambe: il link lo
//     applicherebbe la vista che reagisce per prima, non per forza quella a
//     video. Lo consuma solo la scheda in cui il guard ha fatto atterrare la
//     navigazione (`useSonoSchedaAttiva`).
//
// ⭐ Idempotente: `watch` immediato e `onActivated` scattano entrambi al primo
//    ingresso sotto KeepAlive, prima che la `replace` sia arrivata. Gli stessi
//    valori si applicano una volta sola; tolti i parametri, il segno si azzera
//    e lo stesso deep-link, ripetuto, torna a funzionare.
//
// ⭐ Il secondo argomento del gestore sono TUTTI i parametri arrivati con lo
//    stesso link, grezzi (2026-12-08, Fatture al giro 5 di brief-fe-content-
//    tab-piu-schede-stessa-pagina): un parametro che dipende da un altro (il
//    conto con la sua etichetta, il soggetto che vince sul conto) lo legge
//    da li', invece di essere applicato due volte. Un parametro che serve
//    solo a un altro si dichiara col gestore vuoto: cosi' si toglie anche
//    lui dalla query.
//
// ⭐ `alRientro` (facoltativo, 2026-12-08, giro 5 gruppo 3 di brief-fe-content-
//    tab-piu-schede-stessa-pagina, ok Tid): cio' che la vista fa a OGNI
//    attivazione (primo montaggio compreso), quando con l'attivazione NON
//    arriva un link. I registri (giornale, errori tecnici) rileggono la lista
//    a ogni rientro, perche' nessuno avvisa quando cambiano; un link che
//    arriva vale come rinfresco: il suo gestore ricarica coi filtri del link.
//    Scritti a parte, `onActivated` e il gestore facevano due richieste al
//    primo arrivo, la prima senza i filtri del link. ⚠️ Un link applicato dal
//    `watch` immediato del setup e' «in arrivo» fino ai gestori (`nextTick`):
//    l'attivazione del primo montaggio cade li' in mezzo, e lo vede.
//
// ⭐ `arrivatiAlMontaggio` (ritornato, 2026-12-08, giro 5 gruppo 4 di brief-fe-
//    content-tab-piu-schede-stessa-pagina, regola del 2, ok Tid): i parametri
//    che il link porta al PRIMO ingresso, gli stessi che riceveranno i
//    gestori (grezzi, solo i presenti; `{}` senza link, o se il link non e'
//    di questa scheda). Serve al primo caricamento della lista: i gestori
//    girano dopo il montaggio (`nextTick`), e la lista figlia carica nel suo
//    `onMounted`, cioe' prima. Chi lo legge decide con la STESSA funzione del
//    gestore: Fatture salta il primo caricamento (lo fa il collegamento),
//    Pratiche applica il tipo prima che la lista carichi. ⛔ Non e' la query:
//    leggere `route.query` a mano rifarebbe il guard sulla rotta e sulla
//    scheda attiva. Un oggetto fisso, non reattivo: vale per il montaggio.
//
// ⛔ La conversione del valore NON sta qui: `?open=` porta un intero o un uuid
//    secondo la destinazione, e lo dice chi la dichiara (`idNellaForma`).
//    Il gestore riceve il valore grezzo della query.

export function useIngressoDaQuery({ nomeRotta, gestori, alRientro = null }) {
  const route = useRoute()
  const router = useRouter()
  const sonoAttiva = useSonoSchedaAttiva()
  const nomi = Object.keys(gestori)
  let applicato = null
  // Un link applicato i cui gestori non sono ancora partiti (`alRientro`).
  let inArrivo = false
  // Il link del primo ingresso: lo scrive la prima `applica`, quella del
  // `watch` immediato, nel setup.
  let alMontaggio = true
  let arrivatiAlMontaggio = Object.freeze({})

  function presente(valore) {
    return valore != null && valore !== ''
  }

  function applica() {
    if (route.name !== nomeRotta || !sonoAttiva()) return
    const presenti = nomi.filter((n) => presente(route.query[n]))
    if (presenti.length === 0) {
      applicato = null
      return
    }
    const valori = Object.fromEntries(presenti.map((n) => [n, route.query[n]]))
    const segno = JSON.stringify(valori)
    if (applicato === segno) return
    applicato = segno
    const resto = { ...route.query }
    for (const n of presenti) delete resto[n]
    router.replace({ query: resto })
    if (alMontaggio) arrivatiAlMontaggio = Object.freeze({ ...valori })
    inArrivo = true
    // Nell'ordine in cui i gestori sono dichiarati (il mese prima del lotto).
    nextTick(() => {
      inArrivo = false
      for (const n of presenti) gestori[n](valori[n], valori)
    })
  }

  watch(() => nomi.map((n) => route.query[n]).join('\u0000'), applica, { immediate: true })
  alMontaggio = false
  onActivated(() => {
    applica()
    if (alRientro && !inArrivo) alRientro()
  })
  return { arrivatiAlMontaggio }
}
