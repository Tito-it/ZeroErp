<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: OLTRE IL LIMITE DI SCHEDE, QUALI CHIUDERE (Tid, 2026-11-29). Elenca le
//        schede aperte con le spunte; e' spuntata la piu' vecchia (la
//        `proposta` della richiesta), poi l'operatore sceglie. «Chiudi e apri»
//        chiude le spuntate e apre la nuova; «Annulla» (o ESC) non chiude
//        niente.
// ⭐ La richiesta la custodisce lo store (`richiestaChiusura`), perche' chi
//    chiede e' il guard del router, che non ha un componente: qui si legge e
//    si risponde, sempre — una richiesta senza risposta lascerebbe la
//    navigazione appesa.
// ⚠️ Una scheda spuntata con modifiche non salvate fa ROSSO il pulsante, come
//    la X di chiusura (`useConfirmCloseTab`): chiuderla le butta via.
import { computed, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import Checkbox from 'primevue/checkbox'
import AppDialog from './AppDialog.vue'
import { useTabsStore } from '../../stores/tabs'
import { resolveTabDisplayLabel } from '../navigation'

const { t, te } = useI18n()
const tabs = useTabsStore()

const visible = ref(false)
const scelte = ref([])

watch(() => tabs.richiestaChiusura, (richiesta) => {
  if (!richiesta) {
    visible.value = false
    return
  }
  scelte.value = richiesta.proposta ? [richiesta.proposta] : []
  visible.value = true
})

const conModifiche = computed(() =>
  tabs.tabs.some(tab => tab.dirty === true && scelte.value.includes(tab.id)),
)

function rispondi(ids) {
  tabs.richiestaChiusura?.rispondi(ids)
}

function onSave() {
  rispondi([...scelte.value])
}

function onCancel() {
  rispondi(null)
}
</script>

<template>
  <!-- conferma-uscita: nessuna — le spunte sono la scelta del gesto, non dati: uscire e' non chiudere niente. -->
  <AppDialog
    v-model:visible="visible"
    :header="t('tabs.chiudi_schede.titolo')"
    width="sm"
    :save-label="t('tabs.chiudi_schede.conferma')"
    :save-disabled="scelte.length === 0"
    :save-severity="conModifiche ? 'danger' : null"
    @save="onSave"
    @cancel="onCancel"
  >
    <p class="app-dialog-intro">{{ t('tabs.chiudi_schede.messaggio') }}</p>
    <ul class="chiudi-schede-elenco">
      <li v-for="tab in tabs.tabs" :key="tab.id">
        <label class="chiudi-schede-voce">
          <Checkbox v-model="scelte" :value="tab.id" :input-id="`chiudi-${tab.id}`" />
          <i v-if="tab.icon" :class="tab.icon" class="chiudi-schede-icona"></i>
          <span class="chiudi-schede-nome">{{ resolveTabDisplayLabel(tab, t, te) }}</span>
          <span v-if="tab.dirty" class="chiudi-schede-modifiche">
            {{ t('tabs.chiudi_schede.modifiche') }}
          </span>
        </label>
      </li>
    </ul>
    <p v-if="conModifiche" class="app-field-error mt-05">
      {{ t('tabs.chiudi_schede.avviso_modifiche') }}
    </p>
  </AppDialog>
</template>

<style scoped>
.chiudi-schede-elenco {
  list-style: none;
  margin: 0.75rem 0 0;
  padding: 0;
  display: flex;
  flex-direction: column;
  gap: 0.15rem;
}
.chiudi-schede-voce {
  display: flex;
  align-items: center;
  gap: 0.6rem;
  padding: 0.35rem 0.25rem;
  border-radius: 4px;
  cursor: pointer;
}
.chiudi-schede-voce:hover {
  background: var(--app-hover-bg);
}
.chiudi-schede-icona {
  color: var(--app-text-muted);
}
.chiudi-schede-nome {
  flex: 1;
  min-width: 0;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
/* Stesso colore del pallino «modifiche non salvate» della barra (ContentTabs). */
.chiudi-schede-modifiche {
  font-size: 0.8rem;
  color: var(--app-warning-color);
  white-space: nowrap;
}
</style>
