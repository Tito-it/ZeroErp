<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: cambiare fornitura dalla barra in alto. Scelta la fornitura si torna
//        al catalogo, che e' il suo. Senza una fornitura gia' scelta (pagina
//        ricaricata) la scelta la fa fare il catalogo.
import { useRouter } from 'vue-router'
import { useNegozioStore } from '../store'
import SceltaFornitura from '../components/SceltaFornitura.vue'

const router = useRouter()
const negozio = useNegozioStore()
if (!negozio.cliente) router.replace({ name: 'portale-home' })
</script>

<template>
  <SceltaFornitura v-if="negozio.clienti" @scelta="router.push({ name: 'portale-home' })" />
</template>
