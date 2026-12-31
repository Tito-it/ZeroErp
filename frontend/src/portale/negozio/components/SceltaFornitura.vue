<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: «Per quale fornitura?», il secondo passo dell'ingresso
//        (brief-fe-negozio-interfaccia §2.2): catalogo, prezzi e carrello sono
//        quelli della fornitura scelta.
import { useI18n } from 'vue-i18n'
import { MANAGE_ICONS } from '../../../core/constants'
import { useNegozioStore } from '../store'
import TornaIndietro from './TornaIndietro.vue'

const emit = defineEmits(['scelta'])
const { t } = useI18n()
const negozio = useNegozioStore()

function scegli(cliente) {
  negozio.scegliCliente(cliente.cliente_id)
  emit('scelta')
}
</script>

<template>
  <section class="negozio-pagina negozio-pagina--stretta">
    <TornaIndietro />
    <header class="negozio-testata">
      <h1>{{ t('portale.negozio.fornitura.titolo') }}</h1>
      <p>{{ t('portale.negozio.fornitura.testo') }}</p>
    </header>
    <ul class="scelta-fornitura">
      <li v-for="c in negozio.clienti" :key="c.cliente_id">
        <button
          type="button"
          class="scelta-fornitura__voce"
          :aria-current="c.cliente_id === negozio.clienteId ? 'true' : undefined"
          @click="scegli(c)"
        >
          <span class="scelta-fornitura__testo">
            <strong>{{ c.utility_descrizione }}</strong>
            <span v-if="c.fornitura_indirizzo" class="negozio-nota">{{ c.fornitura_indirizzo }}</span>
            <span v-if="c.righe_carrello" class="negozio-nota">
              {{ t('portale.negozio.fornitura.nel_carrello', { n: c.righe_carrello }, c.righe_carrello) }}
            </span>
          </span>
          <i :class="MANAGE_ICONS.ROW_EXPAND" aria-hidden="true" />
        </button>
      </li>
    </ul>
  </section>
</template>

<style scoped>
.scelta-fornitura {
  list-style: none;
  margin: 0;
  padding: 0;
  display: flex;
  flex-direction: column;
  gap: 0.625rem;
}

.scelta-fornitura__voce {
  width: 100%;
  min-height: 76px;
  padding: 0.75rem 1rem;
  display: flex;
  align-items: center;
  gap: 0.875rem;
  text-align: left;
  font: inherit;
  color: inherit;
  background: var(--app-clienti-surface);
  border: 1px solid var(--app-clienti-border);
  border-radius: var(--app-clienti-radius);
  cursor: pointer;
}

.scelta-fornitura__voce:hover,
.scelta-fornitura__voce[aria-current] {
  border-color: var(--app-clienti-accent);
}

.scelta-fornitura__testo {
  flex: 1;
  min-width: 0;
  display: flex;
  flex-direction: column;
  gap: 0.125rem;
}
</style>
