<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: UNA SCHEDA DESCRITTA in un elenco di schede — icona, nome (col
//        numero, «Preventivi (2)»), riassunto dei filtri e «modifiche non
//        salvate». La usano le due dialog delle schede: la scelta fra le
//        schede di una pagina (`SceltaSchedaDialog`) e la chiusura al limite
//        (`ChiudiSchedeDialog`). Giro 3 di
//        brief-fe-content-tab-piu-schede-stessa-pagina (§5.2, D10, 2026-12-07).
// ⚠️ Il riassunto si chiede con `conRiassunto`: in `ChiudiSchedeDialog` va
//    solo sulle schede della pagina che si sta aprendo (D10), le altre
//    pagine non si confondono fra loro.
import { useI18n } from 'vue-i18n'
import { resolveTabDisplayLabel } from '../navigation'
import { useRiassuntoScheda } from '../composables/useRiassuntoScheda'

defineProps({
  tab: { type: Object, required: true },
  conRiassunto: { type: Boolean, default: false },
})

const { t, te } = useI18n()
const riassunto = useRiassuntoScheda()
</script>

<template>
  <span class="scheda-descritta">
    <i v-if="tab.icon" :class="tab.icon" class="scheda-descritta-icona"></i>
    <span class="scheda-descritta-testo">
      <span class="scheda-descritta-nome">{{ resolveTabDisplayLabel(tab, t, te) }}</span>
      <span v-if="conRiassunto && riassunto(tab)" class="scheda-descritta-riassunto">
        {{ riassunto(tab) }}
      </span>
    </span>
    <span v-if="tab.dirty" class="scheda-descritta-modifiche">
      {{ t('tabs.chiudi_schede.modifiche') }}
    </span>
  </span>
</template>

<style scoped>
.scheda-descritta {
  display: flex;
  flex: 1;
  min-width: 0;
  align-items: center;
  gap: 0.6rem;
}
.scheda-descritta-icona {
  color: var(--app-text-muted);
}
.scheda-descritta-testo {
  display: flex;
  flex: 1;
  min-width: 0;
  flex-direction: column;
}
.scheda-descritta-nome,
.scheda-descritta-riassunto {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.scheda-descritta-riassunto {
  font-size: 0.8rem;
  color: var(--app-text-muted);
}
/* Stesso colore del pallino «modifiche non salvate» della barra (ContentTabs). */
.scheda-descritta-modifiche {
  font-size: 0.8rem;
  color: var(--app-warning-color);
  white-space: nowrap;
}
</style>
