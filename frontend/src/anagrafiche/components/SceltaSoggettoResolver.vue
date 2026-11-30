<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: la RICERCA DEL SOGGETTO di un drawer di creazione che parte dal
//        soggetto: il `SoggettoResolver` legato allo stato di
//        `useSceltaSoggetto` (aperto/chiuso, scelta, soggetto creato,
//        annullo). Va bene anche lo stato di `useNascitaRuolo`, che espone la
//        stessa scelta.
// Note: ⚠️ Si monta ACCANTO all'`AppDrawer` del drawer, non dentro
//       (D-BE-T13-5, Tid 2026-11-30): in creazione il drawer resta chiuso
//       finche' non c'e' il soggetto (`scelta.inAttesa`), e PrimeVue non
//       disegna il contenuto di un drawer chiuso — dentro, la ricerca non si
//       aprirebbe. Il pulsante che la riapre dopo «Cambia» sta nel drawer.
import SoggettoResolver from './SoggettoResolver.vue'

const props = defineProps({
  // Lo stato della scelta (`useSceltaSoggetto`, o `useNascitaRuolo`).
  scelta: { type: Object, required: true },
})
</script>

<template>
  <SoggettoResolver
    :visible="props.scelta.resolverVisible.value"
    :tipo-ruolo-codice="props.scelta.tipoRuolo"
    @update:visible="props.scelta.mostraResolver"
    @soggetto-selezionato="props.scelta.seleziona"
    @soggetto-creato="props.scelta.seleziona"
    @annullato="props.scelta.mostraResolver(false)"
  />
</template>
