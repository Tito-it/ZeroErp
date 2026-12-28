<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: il pulsante che apre l'agenda, coi numeri di scadute e oggi. Uno solo,
//        nella topbar e nella striscia a destra: stessa icona, stesso colore.
import { computed } from 'vue'
import { useI18n } from 'vue-i18n'
import Badge from 'primevue/badge'
import { FASCIA_AGENDA, MANAGE_ICONS } from '../constants'
import { useAgendaStore } from '../stores/agenda'

defineEmits(['click'])

const { t } = useI18n()
const agenda = useAgendaStore()

const scadute = computed(() => agenda.numeroDi(FASCIA_AGENDA.SCADUTA))
const oggi = computed(() => agenda.numeroDi(FASCIA_AGENDA.OGGI))
const etichetta = computed(() => t('core.agenda.apri_coi_numeri', { scadute: scadute.value, oggi: oggi.value }))
</script>

<template>
  <button
    type="button"
    class="app-accent-icon-btn app-contatore-btn"
    :aria-label="etichetta"
    v-tooltip.bottom="etichetta"
    @click="$emit('click')"
  >
    <i :class="MANAGE_ICONS.AGENDA" aria-hidden="true"></i>
    <Badge v-if="scadute > 0" :value="scadute" severity="danger" class="app-contatore-badge app-contatore-badge-alto" />
    <Badge v-if="oggi > 0" :value="oggi" severity="warn" class="app-contatore-badge app-contatore-badge-basso" />
  </button>
</template>
