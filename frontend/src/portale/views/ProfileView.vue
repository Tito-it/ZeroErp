<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: il profilo dell'area clienti, per il cliente e per il fornitore: chi
//        e' entrato e con quale email. Il cliente ci legge anche le sue
//        forniture, ognuna con la consegna abituale (che cambia lui) e la
//        fatturazione (che cambia un operatore).
import { computed } from 'vue'
import { useI18n } from 'vue-i18n'
import { RUOLO_APPLICATIVO } from '../../core/constants'
import { useAuthStore } from '../../stores/auth'
import FornitureProfilo from '../negozio/components/FornitureProfilo.vue'
import TornaIndietro from '../negozio/components/TornaIndietro.vue'

const { t } = useI18n()
const auth = useAuthStore()
const email = computed(() => auth.user?.utente?.email || '—')
// Il fornitore non ha forniture, e la rotta non e' della sua veste.
const eCliente = computed(() => auth.ruoloApplicativo === RUOLO_APPLICATIVO.CLIENTE)
</script>

<template>
  <section class="negozio-pagina negozio-pagina--stretta">
    <TornaIndietro />
    <header class="negozio-testata">
      <h1>{{ t('portale.profile.title') }}</h1>
    </header>
    <section class="negozio-card">
      <h2 class="negozio-nota">{{ t('portale.profile.dati_title') }}</h2>
      <dl class="negozio-voci">
        <div>
          <dt>{{ t('portale.profile.nome') }}</dt>
          <dd>{{ auth.displayName || '—' }}</dd>
        </div>
        <div>
          <dt>{{ t('portale.profile.email') }}</dt>
          <dd class="profilo-email">{{ email }}</dd>
        </div>
      </dl>
    </section>
    <FornitureProfilo v-if="eCliente" />
  </section>
</template>

<style scoped>
.profilo-email {
  min-width: 0;
  overflow-wrap: anywhere;
}
</style>
