<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: l'agenda a destra, in ogni pagina. Aperta e' una colonna accanto al
//        contenuto; chiusa, una striscia coi numeri che contano (scadute, oggi).
//        Dove lo spazio non basta (`agenda.affiancata`) e' un drawer, che si
//        apre dalla topbar.
// Note: ⭐ Home, calendario e altre pagine hanno ricordi distinti (`agenda.apertura`): lasciando
//       la home si ritira, e chi la vuole aperta mentre lavora la apre una volta.
//       ⚠️ Sta nel layout, fuori dal KeepAlive: non ha un «ritorno in pagina» che
//       la rilegga. Lo fanno il giro periodico, il ritorno in home e ogni
//       modifica a una pratica o a un evento.
import { computed, onMounted, watch } from 'vue'
import { useRoute } from 'vue-router'
import { useI18n } from 'vue-i18n'
import Button from 'primevue/button'
import AgendaPanel from './AgendaPanel.vue'
import AgendaPulsante from './AgendaPulsante.vue'
import AppDrawer from './AppDrawer.vue'
import { useRefreshPeriodico } from '../composables/useRefreshPeriodico'
import { useTabFreshness } from '../composables/useTabFreshness'
import { DRAWER_WIDTH, MANAGE_ICONS, TAB_ENTITIES, VISTA_AGENDA } from '../constants'
import { INTERVALLO_AGENDA_MS, useAgendaStore } from '../stores/agenda'

const { t } = useI18n()
const route = useRoute()
const agenda = useAgendaStore()

const inHome = computed(() => route.name === 'home')
const dove = computed(() => ({ home: 'home', agenda: 'calendario' })[route.name] ?? 'altrove')
const aperta = computed(() => agenda.apertura[dove.value])
const titolo = computed(() => t(
  agenda.agenda?.vista === VISTA_AGENDA.REPARTO ? 'core.agenda.titolo_reparto' : 'core.agenda.titolo'))

onMounted(agenda.leggiApertura)
useRefreshPeriodico(agenda.carica, { intervalMs: INTERVALLO_AGENDA_MS, subitoAlMount: true })
useTabFreshness({ fetchList: agenda.carica }, TAB_ENTITIES.PRATICA)
useTabFreshness({ fetchList: agenda.carica }, TAB_ENTITIES.EVENTO_AGENDA)
watch(inHome, (ora) => { if (ora) agenda.carica() })
// Il drawer copre la pagina: aperta una voce, si toglie di mezzo.
watch(() => route.fullPath, () => { agenda.drawerVisibile = false })
watch(() => agenda.affiancata, (ora) => { if (ora) agenda.drawerVisibile = false })
</script>

<template>
  <aside
    v-if="agenda.affiancata"
    class="agenda-laterale"
    :class="{ chiusa: !aperta }"
    :aria-label="titolo"
  >
    <template v-if="aperta">
      <div class="agenda-laterale-testata">
        <Button
          :icon="MANAGE_ICONS.SIDEBAR_ESPANDI"
          text
          rounded
          size="small"
          :aria-label="t('core.agenda.chiudi')"
          v-tooltip.left="t('core.agenda.chiudi')"
          @click="agenda.apri(dove, false)"
        />
        <h3>{{ titolo }}</h3>
      </div>
      <AgendaPanel class="agenda-laterale-corpo" />
    </template>
    <div v-else class="agenda-laterale-striscia">
      <AgendaPulsante @click="agenda.apri(dove, true)" />
    </div>
  </aside>

  <AppDrawer
    v-else
    :visible="agenda.drawerVisibile"
    :title="titolo"
    :icon="MANAGE_ICONS.AGENDA"
    :width="DRAWER_WIDTH.SIMPLE"
    :proteggi-corpo="false"
    footer="nessuno"
    @update:visible="v => { agenda.drawerVisibile = v }"
  >
    <AgendaPanel />
  </AppDrawer>
</template>

<style scoped>
.agenda-laterale {
  flex: 0 0 var(--app-agenda-width);
  min-width: 0;
  min-height: 0;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  border-left: 1px solid var(--app-border-color);
  background: var(--app-surface-bg);
  transition: flex-basis var(--app-transition-normal);
}

.agenda-laterale.chiusa {
  flex-basis: var(--app-agenda-width-collapsed);
}

.agenda-laterale-testata {
  display: flex;
  align-items: center;
  gap: 0.25rem;
  padding: 0.5rem 0.75rem 0.25rem 0.25rem;
}

.agenda-laterale-testata h3 {
  margin: 0;
  font-size: var(--app-font-size-base);
  font-weight: 600;
  color: var(--app-text-color);
}

.agenda-laterale-corpo {
  flex: 1;
  min-height: 0;
  overflow-y: auto;
  padding: 0.25rem 0.75rem 0.75rem;
}

.agenda-laterale-striscia {
  display: flex;
  justify-content: center;
  padding-top: 0.75rem;
}

@media (prefers-reduced-motion: reduce) {
  .agenda-laterale {
    transition: none;
  }
}
</style>
