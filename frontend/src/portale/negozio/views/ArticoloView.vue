<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: la scheda di un articolo, dentro la cornice del negozio.
import { useRoute } from 'vue-router'
import NegozioCornice from '../components/NegozioCornice.vue'
import ArticoloScheda from '../components/ArticoloScheda.vue'

const route = useRoute()
</script>

<template>
  <NegozioCornice>
    <ArticoloScheda :key="route.params.articoloId" :articolo-id="route.params.articoloId" />
  </NegozioCornice>
</template>
