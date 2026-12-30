<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: cio' che ogni pagina del negozio chiede prima di mostrarsi: le
//        forniture col negozio, quella scelta, il suo carrello. Il contenuto
//        (slot) si monta con una fornitura scelta, e si RIMONTA quando cambia:
//        catalogo, prezzi e carrello sono altri.
import { onMounted, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import { useAuthStore } from '../../../stores/auth'
import { NAV_ICONS } from '../../../core/navigation'
import { MANAGE_ICONS, STATUS_ICONS } from '../../../core/constants'
import { useNegozioStore } from '../store'
import SceltaFornitura from './SceltaFornitura.vue'
import StatoVuoto from './StatoVuoto.vue'

const { t } = useI18n()
const auth = useAuthStore()
const negozio = useNegozioStore()
const fallito = ref(false)

async function carica() {
  fallito.value = false
  // ⭐ Si rilegge a ogni ingresso in una pagina: il negozio puo' essersi chiuso,
  //    e un'altra persona puo' lavorare sullo stesso carrello.
  fallito.value = !(await negozio.caricaClienti())
}

onMounted(carica)
watch(() => negozio.clienteId, (id) => { if (id) negozio.caricaCarrello() }, { immediate: true })
</script>

<template>
  <StatoVuoto v-if="fallito && !negozio.clienti" :icona="STATUS_ICONS.ERRORE" :titolo="t('portale.negozio.errore_titolo')">
    <button type="button" class="negozio-btn" @click="carica">
      <i :class="MANAGE_ICONS.RELOAD" aria-hidden="true" /> {{ t('portale.negozio.riprova') }}
    </button>
  </StatoVuoto>
  <div v-else-if="!negozio.clienti" class="app-loading"><i :class="STATUS_ICONS.CARICAMENTO" /></div>
  <StatoVuoto
    v-else-if="!negozio.clienti.length"
    :icona="NAV_ICONS.NEGOZIO_CATALOGO"
    :titolo="t('portale.negozio.senza_negozio.titolo')"
    :testo="t('portale.negozio.senza_negozio.testo', { nome: auth.displayName })"
  >
    <RouterLink :to="{ name: 'portale-ordini' }" class="negozio-btn negozio-btn--pieno">
      {{ t('portale.negozio.ordini.titolo') }}
    </RouterLink>
  </StatoVuoto>
  <SceltaFornitura v-else-if="!negozio.cliente" />
  <div v-else :key="negozio.clienteId"><slot /></div>
</template>
