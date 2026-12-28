<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: un elenco di voci dell'agenda, ognuna col suo componente: una richiesta
//        all'amministratore coi suoi gesti, il resto con l'apertura della pratica.
import AgendaVoce from './AgendaVoce.vue'
import RichiestaAmministratoreVoce from './RichiestaAmministratoreVoce.vue'
import { chiaveVoce } from '../utils/agenda'
import { useAuthStore } from '../../stores/auth'

defineProps({
  voci: { type: Array, required: true },
  // Vista del reparto: di ogni voce si dice di chi e'.
  diReparto: { type: Boolean, default: false },
})
defineEmits(['rispondi'])

const auth = useAuthStore()
</script>

<template>
  <template v-for="v in voci" :key="chiaveVoce(v)">
    <RichiestaAmministratoreVoce
      v-if="v.richiesta"
      :voce="v"
      @rispondi="r => $emit('rispondi', r)"
    />
    <AgendaVoce
      v-else
      :voce="v"
      :con-assegnatario="diReparto"
      :con-emittente="auth.perimetroMultiEmittente"
    />
  </template>
</template>
