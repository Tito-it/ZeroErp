<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: un elenco di voci dell'agenda, ognuna col suo componente: una richiesta
//        all'amministratore coi suoi gesti, il resto con l'apertura della pratica.
//        In testa gli eventi del giorno, che non sono lavoro da fare.
import AgendaVoce from './AgendaVoce.vue'
import EventoAgendaVoce from './EventoAgendaVoce.vue'
import RichiestaAmministratoreVoce from './RichiestaAmministratoreVoce.vue'
import { chiaveEvento, chiaveVoce } from '../utils/agenda'
import { useAuthStore } from '../../stores/auth'

defineProps({
  voci: { type: Array, required: true },
  // Le occorrenze di `pratiche.fn_agenda_eventi`.
  eventi: { type: Array, default: () => [] },
  // Vista del reparto: di ogni voce si dice di chi e'.
  diReparto: { type: Boolean, default: false },
})
defineEmits(['rispondi', 'modifica-evento'])

const auth = useAuthStore()
</script>

<template>
  <EventoAgendaVoce
    v-for="e in eventi"
    :key="chiaveEvento(e)"
    :evento="e"
    :con-emittente="auth.perimetroMultiEmittente"
    @modifica="$emit('modifica-evento', e)"
  />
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
