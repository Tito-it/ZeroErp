<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: lo schermo che non ha niente da mostrare, e che cosa si puo' fare:
//        carrello vuoto, nessun risultato, nessuna fornitura col negozio. I
//        gesti vanno nello slot.
defineProps({
  icona: { type: String, required: true },
  titolo: { type: String, required: true },
  testo: { type: String, default: '' },
})
</script>

<template>
  <div class="negozio-vuoto">
    <span class="negozio-vuoto__icona"><i :class="icona" aria-hidden="true" /></span>
    <h2>{{ titolo }}</h2>
    <p v-if="testo">{{ testo }}</p>
    <div class="negozio-vuoto__gesti"><slot /></div>
  </div>
</template>

<style scoped>
.negozio-vuoto {
  min-height: 55vh;
  max-width: 26rem;
  margin: 0 auto;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 0.875rem;
  text-align: center;
}

.negozio-vuoto__icona {
  width: 88px;
  height: 88px;
  display: grid;
  place-items: center;
  border-radius: 50%;
  font-size: 2rem;
  color: var(--app-clienti-accent);
  background: var(--app-clienti-accent-tenue);
}

.negozio-vuoto h2 {
  margin: 0;
  font-size: 1.375rem;
}

.negozio-vuoto p {
  margin: 0;
  color: var(--app-clienti-text-muted);
}

.negozio-vuoto__gesti {
  align-self: stretch;
  display: flex;
  flex-direction: column;
  gap: 0.625rem;
}
</style>
