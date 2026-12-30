<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: imponibile, IVA per aliquota e totale, come li rende il backend, per il
//        carrello e per un ordine. ⛔ Mai la somma dei prezzi a video. Al privato
//        il totale viene prima e l'IVA e' un «di cui».
import { useI18n } from 'vue-i18n'
import { formatCurrency, formatQuantita } from '../../../core/utils/format'

defineProps({
  // Il carrello o l'ordine: riepilogo_iva, imponibile_tot, totale_con_iva.
  documento: { type: Object, required: true },
  ivaInclusa: { type: Boolean, default: false },
  nota: { type: String, default: '' },
})
const { t } = useI18n()
</script>

<template>
  <div class="negozio-card">
    <dl class="negozio-voci">
      <div v-if="!ivaInclusa">
        <dt>{{ t('portale.negozio.totali.imponibile') }}</dt>
        <dd>{{ formatCurrency(documento.imponibile_tot) }}</dd>
      </div>
      <div v-for="v in documento.riepilogo_iva" :key="`${v.aliquota}-${v.imponibile}`" :class="{ 'riepilogo-dopo': ivaInclusa }">
        <dt>
          {{ t(ivaInclusa ? 'portale.negozio.totali.di_cui_iva' : 'portale.negozio.totali.iva', { aliquota: formatQuantita(v.aliquota) }) }}
        </dt>
        <dd>{{ formatCurrency(v.imposta) }}</dd>
      </div>
      <div class="riepilogo-totale">
        <dt>{{ t('portale.negozio.totali.totale') }}</dt>
        <dd>{{ formatCurrency(documento.totale_con_iva) }}</dd>
      </div>
    </dl>
    <p v-if="nota" class="negozio-nota">{{ nota }}</p>
  </div>
</template>

<style scoped>
.negozio-voci {
  display: flex;
  flex-direction: column;
}

.riepilogo-dopo {
  order: 1;
}

.negozio-voci .riepilogo-totale dt,
.negozio-voci .riepilogo-totale dd {
  font-size: 1.0625rem;
  font-weight: 700;
  color: var(--app-clienti-text);
}
</style>
