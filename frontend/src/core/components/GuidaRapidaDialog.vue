<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// ------------------------------------------------------------
// Doc: Vue
// Scopo: ⭐ LA GUIDA RAPIDA DENTRO L'APP (Tid, 2026-11-29): i tasti che si
//        possono premere e il significato delle icone di uso comune, nella
//        lingua dell'operatore e coi nomi dei tasti della sua macchina (su Mac
//        ⌘ e ⌥). Si apre col tasto «?» (`SHORTCUTS.GUIDA_RAPIDA`, in
//        `AppLayout`) e dalla voce «Guida rapida» del menu utente.
//        Il contenuto è quello di `core/guidaRapida.js`, lo stesso da cui si
//        generano le tabelle della pagina «Usare ZeroErp - UI» della
//        documentazione: la guida dell'app e quella scritta non divergono.
// ⚠️ Il dialog si monta UNA volta, in `AppLayout`; lo stato sta nello store
//    `ui` (`guidaRapidaVisible`), perché lo aprono due punti.
// ------------------------------------------------------------
import { ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import Tabs from 'primevue/tabs'
import TabList from 'primevue/tablist'
import Tab from 'primevue/tab'
import TabPanels from 'primevue/tabpanels'
import TabPanel from 'primevue/tabpanel'
import AppDialog from './AppDialog.vue'
import { useUiStore } from '../../stores/ui'
import {
  GUIDA_ICONE, GUIDA_SCORCIATOIE, chiaveGruppo, chiaveIcona, chiaveScorciatoia,
} from '../guidaRapida'
import { nomeTasto } from '../utils/scorciatoie'

const { t, te } = useI18n()
const ui = useUiStore()

// Si riapre sempre sui tasti: è la domanda più frequente.
const scheda = ref('tasti')
watch(() => ui.guidaRapidaVisible, (aperta) => { if (aperta) scheda.value = 'tasti' })
</script>

<template>
  <AppDialog
    v-model:visible="ui.guidaRapidaVisible"
    :header="t('common.guida_rapida.titolo')"
    width="lg"
    close-only
  >
    <Tabs v-model:value="scheda">
      <TabList>
        <Tab value="tasti">{{ t('common.guida_rapida.tab_scorciatoie') }}</Tab>
        <Tab value="icone">{{ t('common.guida_rapida.tab_icone') }}</Tab>
      </TabList>
      <TabPanels>
        <TabPanel value="tasti">
          <p class="guida-intro app-text-muted">{{ t('common.guida_rapida.intro_scorciatoie') }}</p>
          <section v-for="g in GUIDA_SCORCIATOIE" :key="g.gruppo" class="guida-gruppo">
            <h4>{{ t(chiaveGruppo(g.gruppo)) }}</h4>
            <dl class="guida-elenco">
              <template v-for="v in g.voci" :key="v.id">
                <dt><kbd class="app-kbd">{{ nomeTasto(t, te, v.tasto) }}</kbd></dt>
                <dd>{{ t(chiaveScorciatoia(v.id)) }}</dd>
              </template>
            </dl>
          </section>
        </TabPanel>
        <TabPanel value="icone">
          <p class="guida-intro app-text-muted">{{ t('common.guida_rapida.intro_icone') }}</p>
          <section v-for="g in GUIDA_ICONE" :key="g.gruppo" class="guida-gruppo">
            <h4>{{ t(chiaveGruppo(g.gruppo)) }}</h4>
            <dl class="guida-elenco">
              <template v-for="v in g.voci" :key="v.id">
                <dt><i :class="v.icona" aria-hidden="true" /></dt>
                <dd>{{ t(chiaveIcona(v.id)) }}</dd>
              </template>
            </dl>
          </section>
        </TabPanel>
      </TabPanels>
    </Tabs>
  </AppDialog>
</template>

<style scoped>
.guida-intro {
  margin: 0.5rem 0 1rem;
}

.guida-gruppo h4 {
  margin: 1rem 0 0.5rem;
}

.guida-elenco {
  display: grid;
  grid-template-columns: max-content 1fr;
  gap: 0.5rem 1rem;
  align-items: baseline;
  margin: 0;
}

.guida-elenco dt {
  text-align: center;
  min-width: 2rem;
}

.guida-elenco dd {
  margin: 0;
}
</style>
