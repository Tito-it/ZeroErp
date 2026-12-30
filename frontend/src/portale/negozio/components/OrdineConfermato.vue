<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: l'ordine e' nato: il numero, che cosa si e' ordinato, e l'avviso che
//        la conferma arriva per mail.
import { useI18n } from 'vue-i18n'
import { MANAGE_ICONS, RECAPITO_ICONS } from '../../../core/constants'
import { formatCurrency } from '../../../core/utils/format'

defineProps({
  // La risposta della conferma, nella forma del dettaglio dell'ordine.
  ordine: { type: Object, required: true },
})
const { t } = useI18n()
</script>

<template>
  <section class="negozio-pagina negozio-pagina--stretta">
    <header class="ordine-nato" role="status">
      <span class="ordine-nato__segno"><i :class="MANAGE_ICONS.CONFIRM" aria-hidden="true" /></span>
      <h1>{{ t('portale.negozio.confermato.titolo') }}</h1>
      <p>{{ t('portale.negozio.confermato.numero', { numero: ordine.numero }) }}</p>
    </header>
    <div class="negozio-card">
      <dl class="negozio-voci">
        <div><dt>{{ t('portale.negozio.confermato.articoli') }}</dt><dd>{{ ordine.righe.length }}</dd></div>
        <div v-if="ordine.consegna"><dt>{{ t('portale.negozio.consegna.titolo') }}</dt><dd>{{ ordine.consegna }}</dd></div>
        <div><dt>{{ t('portale.negozio.ordini.documento') }}</dt><dd>{{ t(`portale.negozio.documento.${ordine.documento}`) }}</dd></div>
        <div><dt>{{ t('portale.negozio.totali.totale_con_iva') }}</dt><dd>{{ formatCurrency(ordine.totale_con_iva) }}</dd></div>
      </dl>
    </div>
    <p class="negozio-nota ordine-nato__mail">
      <i :class="RECAPITO_ICONS.EMAIL" aria-hidden="true" />{{ t('portale.negozio.confermato.mail') }}
    </p>
    <RouterLink :to="{ name: 'portale-ordine', params: { ordineId: ordine.ordine_id } }" class="negozio-btn negozio-btn--pieno">
      {{ t('portale.negozio.confermato.vedi') }}
    </RouterLink>
    <RouterLink :to="{ name: 'portale-home' }" class="negozio-btn">{{ t('portale.negozio.torna_al_catalogo') }}</RouterLink>
  </section>
</template>

<style scoped>
.ordine-nato {
  padding: 1.75rem 0.5rem 0.5rem;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 0.75rem;
  text-align: center;
}

.ordine-nato h1 {
  margin: 0;
  font-size: 1.625rem;
}

.ordine-nato p {
  margin: 0;
}

.ordine-nato__segno {
  width: 80px;
  height: 80px;
  display: grid;
  place-items: center;
  font-size: 2rem;
  color: var(--app-clienti-accent-contrast);
  background: var(--app-clienti-accent);
  border-radius: 50%;
}

.ordine-nato__mail {
  display: flex;
  gap: 0.625rem;
}
</style>
