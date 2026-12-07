<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: LA PAGINA E' GIA' APERTA: QUALE SCHEDA? Dal menu, verso una pagina
//        che ammette piu' schede e ne ha gia' una aperta (D3), l'operatore
//        sceglie una delle sue schede — una riga per scheda, col riassunto
//        dei filtri — o «Apri nuova scheda». «Annulla» (o ESC) lo lascia
//        dov'era. Giro 3 di brief-fe-content-tab-piu-schede-stessa-pagina
//        (§5.2, 2026-12-07).
// ⭐ La richiesta la custodisce lo store (`richiestaScelta`), come per
//    `ChiudiSchedeDialog`: chi chiede e' il guard del router, che non ha un
//    componente. Qui si legge e si risponde, sempre: una richiesta senza
//    risposta lascerebbe la navigazione appesa.
// ⚠️ Al limite di schede questa dialog non compare: compare solo
//    `ChiudiSchedeDialog`, che sa anche «vai a questa scheda» (D10).
import { computed, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import AppDialog from './AppDialog.vue'
import SchedaDescritta from './SchedaDescritta.vue'
import { useTabsStore } from '../../stores/tabs'

const { t } = useI18n()
const tabs = useTabsStore()

const visible = ref(false)

watch(() => tabs.richiestaScelta, (richiesta) => {
  visible.value = Boolean(richiesta)
})

const schede = computed(() => {
  const pagina = tabs.richiestaScelta?.pagina
  return pagina ? tabs.schedeDelPercorso(pagina) : []
})

function rispondi(risposta) {
  tabs.richiestaScelta?.rispondi(risposta)
}
</script>

<template>
  <!-- conferma-uscita: nessuna — non ci sono dati, uscire e' restare dove si era. -->
  <AppDialog
    v-model:visible="visible"
    :header="t('tabs.scelta_scheda.titolo')"
    width="sm"
    :save-label="t('tabs.scelta_scheda.nuova')"
    @save="rispondi({ nuova: true })"
    @cancel="rispondi(null)"
  >
    <p class="app-dialog-intro">{{ t('tabs.scelta_scheda.messaggio') }}</p>
    <ul class="scelta-scheda-elenco">
      <li v-for="tab in schede" :key="tab.id">
        <button
          type="button"
          class="scelta-scheda-voce"
          :class="{ attiva: tab.id === tabs.activeTabId }"
          @click="rispondi({ vai: tab.id })"
        >
          <SchedaDescritta :tab="tab" con-riassunto />
        </button>
      </li>
    </ul>
  </AppDialog>
</template>

<style scoped>
.scelta-scheda-elenco {
  list-style: none;
  margin: 0.75rem 0 0;
  padding: 0;
  display: flex;
  flex-direction: column;
  gap: 0.15rem;
}
.scelta-scheda-voce {
  display: flex;
  width: 100%;
  align-items: center;
  padding: 0.4rem 0.25rem;
  border: 0;
  border-radius: 4px;
  background: none;
  color: inherit;
  font: inherit;
  text-align: left;
  cursor: pointer;
}
.scelta-scheda-voce:hover,
.scelta-scheda-voce:focus-visible {
  background: var(--app-hover-bg);
}
.scelta-scheda-voce.attiva {
  font-weight: 600;
}
</style>
