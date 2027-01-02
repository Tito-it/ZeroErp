<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: la testa della pagina «Fatture»: quanto resta da pagare e quanto di
//        quel totale e' scaduto, una coppia per valuta. Le due cifre sono
//        pulsanti: portano all'elenco gia' filtrato (D-F2).
// ⛔ Le cifre arrivano dal backend (`valute[]`): qui non si somma. Un credito
//    non scala il dovuto, e non si mostra (D-F9).
// ⭐ Accanto al totale il giorno a cui vale (D-F6): un pagamento appena fatto
//    puo' non essere ancora registrato.
import { computed } from 'vue'
import { useI18n } from 'vue-i18n'
import { STATUS_ICONS } from '../../../core/constants'
import { intlLocale } from '../../../core/i18n'
import { FILTRO, giorno, importo } from '../formato'

const props = defineProps({
  // `{ alla_data, valute: [{ valuta_codice, da_pagare, scaduto, a_credito }] }`.
  totali: { type: Object, required: true },
})
defineEmits(['filtra'])

const { t, locale } = useI18n()

// Le valute in cui c'e' qualcosa da pagare. Nessuna: «Niente da pagare», anche
// quando una valuta porta il solo credito.
const dovuti = computed(() => props.totali.valute.filter((v) => Number(v.da_pagare) > 0))
const conScaduto = (v) => Number(v.scaduto) > 0
</script>

<template>
  <div v-if="!dovuti.length" class="negozio-card fatture-totali fatture-totali--niente">
    <i :class="STATUS_ICONS.TUTTO_OK" aria-hidden="true" />
    <div>
      <strong>{{ t('portale.fatture.totali.niente_titolo') }}</strong>
      <p class="negozio-nota">{{ t('portale.fatture.totali.niente_testo') }}</p>
    </div>
  </div>
  <div v-else class="negozio-card fatture-totali">
    <div v-for="v in dovuti" :key="v.valuta_codice" class="fatture-totali__valuta">
      <button type="button" class="fatture-totali__cifra" @click="$emit('filtra', FILTRO.DA_PAGARE)">
        <span class="negozio-nota">{{ t('portale.fatture.totali.da_pagare') }}</span>
        <strong>{{ importo(v.da_pagare, v) }}</strong>
      </button>
      <button
        v-if="conScaduto(v)" type="button" class="fatture-totali__cifra fatture-totali__cifra--scaduto"
        @click="$emit('filtra', FILTRO.SCADUTE)"
      >
        <span class="negozio-nota">{{ t('portale.fatture.totali.scaduto') }}</span>
        <strong>{{ importo(v.scaduto, v) }}</strong>
      </button>
    </div>
    <p class="negozio-nota">
      {{ t('portale.fatture.totali.situazione', { data: giorno(totali.alla_data, intlLocale(locale)) }) }}
    </p>
  </div>
</template>

<style scoped>
.fatture-totali {
  display: flex;
  flex-direction: column;
  gap: 0.625rem;
}

.fatture-totali--niente {
  flex-direction: row;
  align-items: center;
  gap: 0.75rem;
}

.fatture-totali--niente > i {
  font-size: 1.5rem;
  color: var(--app-clienti-accent);
}

.fatture-totali__valuta {
  display: flex;
  flex-wrap: wrap;
  gap: 0.625rem;
}

.fatture-totali__cifra {
  flex: 1 1 10rem;
  min-height: var(--app-clienti-tocco);
  padding: 0.625rem 0.875rem;
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 0.125rem;
  font: inherit;
  text-align: left;
  color: var(--app-clienti-text);
  background: var(--app-clienti-accent-tenue);
  border: 0;
  border-radius: var(--app-clienti-radius-sm);
  cursor: pointer;
}

.fatture-totali__cifra strong {
  font-size: 1.375rem;
  letter-spacing: -0.01em;
}

.fatture-totali__cifra--scaduto {
  background: var(--app-clienti-surface);
  box-shadow: inset 0 0 0 1.5px var(--app-clienti-ink);
}
</style>
