// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: LA SCELTA DEL SOGGETTO in un drawer di creazione che parte dal
//        soggetto (una specializzazione di ruolo, un emittente fiscale, un
//        operatore): il soggetto scelto col `SoggettoResolver`, la ricerca
//        aperta all'avvio, il drawer che resta chiuso finche' il soggetto
//        manca (`inAttesa`) e si chiude se la ricerca e' annullata senza
//        scelta (`onAbbandono`).
// Note: ⭐ Regola del 2 (ok Tid 2026-11-30): estratto da `useNascitaRuolo`
//       quando emittente fiscale e operatore hanno preso lo stesso flusso
//       (D-BE-T13-5). La ricerca si monta con `SceltaSoggettoResolver`,
//       ⚠️ ACCANTO all'`AppDrawer` e non dentro: a drawer chiuso PrimeVue non
//       ne disegna il contenuto, e la ricerca non si aprirebbe.
//       Nessuna regola del dominio qui: che soggetti il tipo di ruolo ammetta
//       lo dice il resolver, il resto il DB al salvataggio.
//
// Uso:
//   const scelta = useSceltaSoggetto(TIPO_RUOLO.X, {
//     onAbbandono: () => emit('update:visible', false),
//     onScelta: (s) => { ... },            // facoltativo
//   })
//   // apertura in creazione: scelta.avvia(); in modifica: scelta.reset()
//   <AppDrawer :visible="props.visible && !scelta.inAttesa.value"> ... </AppDrawer>
//   <SceltaSoggettoResolver v-if="!isEdit" :scelta="scelta" />
// ------------------------------------------------------------

import { ref } from 'vue'

// Scopo: lo stato e i gesti della scelta del soggetto per un ruolo di tipo
//        `tipoRuolo` (`TIPO_RUOLO.*`, lo usa il resolver).
// @param {string} tipoRuolo
// @param {object} [opts]
// @param {Function} [opts.onAbbandono] - la ricerca aperta da `avvia()` e'
//        stata chiusa senza un soggetto: chi monta chiude il suo drawer.
// @param {Function} [opts.onScelta] - chiamata col soggetto a ogni scelta
//        (selezionato o creato dal resolver).
// @returns {{ tipoRuolo, soggetto, resolverVisible, inAttesa, avvia,
//            seleziona, cambia, mostraResolver, reset }}
export function useSceltaSoggetto(tipoRuolo, { onAbbandono = null, onScelta = null } = {}) {
  const soggetto = ref(null)
  const resolverVisible = ref(false)
  // Vero da `avvia()` alla scelta o all'abbandono: il drawer resta chiuso e
  // si vede la sola ricerca.
  const inAttesa = ref(false)

  function seleziona(dato) {
    soggetto.value = dato
    inAttesa.value = false
    resolverVisible.value = false
    if (typeof onScelta === 'function') onScelta(dato)
  }

  // «Cambia»: il drawer e' gia' aperto e resta aperto; la ricerca si riapre
  // dal pulsante, e chiuderla non e' un abbandono.
  function cambia() { soggetto.value = null }

  // Scopo: apre e chiude la ricerca (la chiama il resolver, e il pulsante).
  //        ⚠️ Chiusa senza un soggetto dopo `avvia()`: `onAbbandono`, una
  //        volta sola (il resolver emette sia `annullato` sia
  //        `update:visible`). La scelta arriva prima della chiusura, quindi una
  //        scelta non e' mai un abbandono.
  function mostraResolver(visibile = true) {
    resolverVisible.value = visibile
    if (visibile || !inAttesa.value) return
    inAttesa.value = false
    if (!soggetto.value && typeof onAbbandono === 'function') onAbbandono()
  }

  // Scopo: l'apertura del drawer in creazione: nessun soggetto e la ricerca
  //        aperta, col drawer in attesa.
  function avvia() {
    reset()
    inAttesa.value = true
    resolverVisible.value = true
  }

  function reset() {
    inAttesa.value = false
    resolverVisible.value = false
    soggetto.value = null
  }

  return { tipoRuolo, soggetto, resolverVisible, inAttesa, avvia, seleziona, cambia, mostraResolver, reset }
}
