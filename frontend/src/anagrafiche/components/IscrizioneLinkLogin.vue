<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: Il link «Iscriviti» sotto il form di login di una PORTA (punto
// `LOGIN_PORTA_LINK`, contribuito da `anagrafiche/iscrizioni.js`): porta alla
// pagina `/iscrizione` della stessa porta.
// ⭐ Compare solo se la porta tiene aperta l'iscrizione (`iscrizioneAperta`,
//    la stessa regola della pagina): un link verso «questa azienda non accetta
//    iscrizioni» sarebbe un invito a vuoto.
// ⛔ Un modulo che non si legge (porta non trovata, freno, rete) non e' un
//    errore da mostrare sul login: il link semplicemente non c'e'. Chi entra
//    deve poter entrare anche se l'iscrizione non risponde.
import { ref, onMounted } from 'vue'
import { useI18n } from 'vue-i18n'
import { getModuloIscrizione, iscrizioneAperta } from '../api/iscrizione'

const { t } = useI18n()
const aperta = ref(false)

onMounted(async () => {
  try {
    const res = await getModuloIscrizione()
    aperta.value = iscrizioneAperta(res?.data?.data)
  } catch {
    aperta.value = false
  }
})
</script>

<template>
  <router-link v-if="aperta" :to="{ name: 'iscrizione' }" class="forgot-link">
    {{ t('iscrizione.link_login') }}
  </router-link>
</template>
