<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: il carrello della fornitura scelta, e l'ordine appena nato quando la
//        conferma riesce (D-N14: la conferma arriva per mail, niente download).
import { ref } from 'vue'
import NegozioCornice from '../components/NegozioCornice.vue'
import CarrelloContenuto from '../components/CarrelloContenuto.vue'
import OrdineConfermato from '../components/OrdineConfermato.vue'

const ordine = ref(null)

function confermato(nato) {
  ordine.value = nato
  // La pagina cambia contenuto senza cambiare indirizzo: si riparte dall'alto.
  globalThis.scrollTo?.({ top: 0 })
}
</script>

<template>
  <OrdineConfermato v-if="ordine" :ordine="ordine" />
  <NegozioCornice v-else><CarrelloContenuto @confermato="confermato" /></NegozioCornice>
</template>
