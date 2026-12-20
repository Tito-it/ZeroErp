<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: la PAGINA di una specializzazione semplice di ruolo — vettori, PSP,
//        reseller:
//        la lista, il drawer di creazione e modifica, i sotto-drawer del ruolo
//        e il deep-link della ricerca universale (`?open=<id>` sulla rotta
//        della lista apre il drawer della riga, `useIngressoDaQuery`).
// Note: ⭐ Regola del 2 (D-BE-T13-1 (a), ok Tid 2026-11-30). La vista del
//       dominio la monta dopo `useReadonlyMode(area, modello)`: l'area e il
//       modello dei permessi sono suoi, la pagina li eredita dalla catena.
import { ref } from 'vue'
import { useDrawerState } from '../../core/composables/useDrawerState'
import { useIngressoDaQuery } from '../../core/composables/useIngressoDaQuery'
import { FORME_ID, idNellaForma } from '../../core/utils/idNellaForma'
import { useDrawerSavedListRefresh } from '../../core/composables/useDrawerSavedListRefresh'
import SpecializzazioniSearchTable from './SpecializzazioniSearchTable.vue'
import SpecializzazioneDrawer from './SpecializzazioneDrawer.vue'
import SottoDrawerRuolo from './SottoDrawerRuolo.vue'

const props = defineProps({
  store: { type: Object, required: true },
  // Il nome della rotta della lista: il deep-link apre il drawer solo li'.
  rotta: { type: String, required: true },
  codice: { type: String, required: true },
  exportFn: { type: Function, required: true },
  tabEntity: { type: String, required: true },
  prefisso: { type: String, required: true },
  tipoRuolo: { type: String, required: true },
  tabellaCodice: { type: String, required: true },
  icona: { type: String, required: true },
  // Nasce per l'azienda di lavoro (il reseller): v. `SpecializzazioneDrawer`.
  perAzienda: { type: Boolean, default: false },
})

const drawer = useDrawerState()
const { onDrawerSaved } = useDrawerSavedListRefresh(props.store, drawer)

// La scheda della specializzazione (`id`) dal deep-link, sulla sua rotta.
// ⭐ Deep-link `?open=<id>` (D-BE-T13-3, 2026-11-30): la ricerca universale e
//    il salto da una veste arrivano qui con la scheda da aprire
//    (`ingressoListaTipoRuolo`). Fino a quel giorno la si leggeva dal contesto
//    con un watcher su `route.fullPath`: restando sulla lista non si apriva.
useIngressoDaQuery({
  nomeRotta: props.rotta,
  gestori: {
    open: (grezzo) => {
      const id = idNellaForma(grezzo, FORME_ID.INTERO)
      if (id !== null) drawer.editRow({ id }, 'id')
    },
  },
})

const sottoDrawer = ref(null)
</script>

<template>
  <div class="app-page">
    <SpecializzazioniSearchTable
      :store="props.store"
      :codice="props.codice"
      :export-fn="props.exportFn"
      :tab-entity="props.tabEntity"
      :prefisso="props.prefisso"
      @new="drawer.openCreate"
      @row-click="(data) => drawer.editRow(data, 'id')"
      @soggetto="(data) => sottoDrawer.apri('soggetto', data)"
      @contatti="(data) => sottoDrawer.apri('contatti', data)"
      @indirizzi="(data) => sottoDrawer.apri('indirizzi', data)"
      @conti-bancari="(data) => sottoDrawer.apri('conti-bancari', data)"
    />

    <SpecializzazioneDrawer
      :visible="drawer.state.visible"
      @update:visible="v => drawer.state.visible = v"
      :mode="drawer.state.mode"
      :item-id="drawer.state.itemId"
      :store="props.store"
      :tipo-ruolo="props.tipoRuolo"
      :tabella-codice="props.tabellaCodice"
      :prefisso="props.prefisso"
      :icona="props.icona"
      :per-azienda="props.perAzienda"
      @saved="onDrawerSaved"
      @cancelled="drawer.close"
    />

    <SottoDrawerRuolo ref="sottoDrawer" />
  </div>
</template>
