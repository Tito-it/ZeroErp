<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: un avviso del negozio, in testa a una pagina (con `titolo`) o dentro
//        una riga del carrello. Il tono segue la gravita' comune dell'app.
defineProps({
  tono: {
    type: String, default: 'secondary',
    validator: (v) => ['secondary', 'success', 'warn', 'danger'].includes(v),
  },
  icona: { type: String, required: true },
  titolo: { type: String, default: '' },
})
</script>

<template>
  <div class="avviso-negozio" :class="[`avviso-negozio--${tono}`, { 'avviso-negozio--testata': titolo }]" :role="titolo ? 'status' : undefined">
    <i :class="icona" aria-hidden="true" />
    <div>
      <strong v-if="titolo">{{ titolo }}</strong>
      <slot />
    </div>
  </div>
</template>

<style scoped>
.avviso-negozio {
  --tono: var(--app-severity-secondary);
  display: flex;
  gap: 0.5rem;
  padding: 0.5rem 0.625rem;
  font-size: 0.8125rem;
  line-height: 1.4;
  border-radius: 10px;
  background: color-mix(in srgb, var(--tono) 14%, var(--app-clienti-surface));
}

.avviso-negozio > i {
  color: var(--tono);
  line-height: inherit;
}

.avviso-negozio--testata {
  gap: 0.75rem;
  padding: 0.875rem 1rem;
  font-size: 0.875rem;
  border-radius: var(--app-clienti-radius);
}

.avviso-negozio strong {
  display: block;
  font-size: 0.9375rem;
}

.avviso-negozio--success { --tono: var(--app-severity-success); }
.avviso-negozio--warn { --tono: var(--app-severity-warn); }
.avviso-negozio--danger { --tono: var(--app-severity-danger); }
</style>
