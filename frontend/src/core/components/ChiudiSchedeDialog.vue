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
// ⭐ LA PAGINA GIA' APERTA (D10, giro 3 di brief-fe-content-tab-piu-schede-
//    stessa-pagina, 2026-12-07). Al limite di schede, chi apre una pagina che
//    ammette piu' schede e ce l'ha gia' aperta vede SOLO questa dialog (una
//    sola per clic): le righe delle schede di quella pagina (`pagina` della
//    richiesta) hanno il riassunto dei filtri e «vai a questa scheda», che
//    risponde `{ vai: id }` e non chiude niente.
import { computed, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import Button from 'primevue/button'
import Checkbox from 'primevue/checkbox'
import AppDialog from './AppDialog.vue'
import SchedaDescritta from './SchedaDescritta.vue'
import { useTabsStore } from '../../stores/tabs'
import { MANAGE_ICONS } from '../constants'

const { t } = useI18n()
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

// Le schede della pagina che si sta aprendo (D10), o nessuna.
function dellaPagina(tab) {
  const pagina = tabs.richiestaChiusura?.pagina
  return Boolean(pagina) && tab.path === pagina
}

function vai(tab) {
  rispondi({ vai: tab.id })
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
        <div class="chiudi-schede-riga">
          <label class="chiudi-schede-voce">
            <Checkbox v-model="scelte" :value="tab.id" :input-id="`chiudi-${tab.id}`" />
            <SchedaDescritta :tab="tab" :con-riassunto="dellaPagina(tab)" />
          </label>
          <Button
            v-if="dellaPagina(tab)"
            :icon="MANAGE_ICONS.VAI_A"
            text size="small" class="app-action-btn"
            :aria-label="t('tabs.chiudi_schede.vai')"
            v-tooltip.top="t('tabs.chiudi_schede.vai')"
            @click="vai(tab)"
          />
        </div>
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
.chiudi-schede-riga {
  display: flex;
  align-items: center;
  gap: 0.25rem;
}
.chiudi-schede-voce {
  flex: 1;
  min-width: 0;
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
</style>
