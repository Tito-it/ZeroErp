<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: dove si consegna: l'indirizzo scelto, e la scelta fra quelli che il
//        cliente ha gia' in anagrafica (D-N16). Senza una scelta l'elenco e'
//        gia' aperto. Con un indirizzo solo lo si propone, ma lo sceglie lui.
import { computed, onMounted, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import { useApiHandler } from '../../../core/composables/useApiHandler'
import { listIndirizziConsegna } from '../api'
import { useNegozioStore } from '../store'

const { t } = useI18n()
const negozio = useNegozioStore()
const { execute, loading } = useApiHandler()

const indirizzi = ref(null)
const cambia = ref(false)
const consegna = computed(() => negozio.carrello?.consegna ?? null)
const aperto = computed(() => cambia.value || !consegna.value)
const scelto = (i) => i.origine === consegna.value?.origine && i.indirizzo_id === consegna.value?.indirizzo_id

async function carica() {
  indirizzi.value = (await execute(() => listIndirizziConsegna(negozio.clienteId)))?.results ?? null
}

async function scegli(indirizzo) {
  if (await negozio.scegliConsegna(indirizzo)) cambia.value = false
}

onMounted(carica)
</script>

<template>
  <section class="negozio-card consegna">
    <div class="consegna__testa">
      <div>
        <h2 class="negozio-nota">{{ t('portale.negozio.consegna.titolo') }}</h2>
        <strong v-if="consegna">{{ consegna.indirizzo }}</strong>
        <span v-else>{{ t('portale.negozio.consegna.da_scegliere') }}</span>
      </div>
      <button v-if="consegna" type="button" class="negozio-btn" :aria-expanded="aperto" @click="cambia = !cambia">
        {{ t(cambia ? 'common.cancel' : 'portale.negozio.consegna.cambia') }}
      </button>
    </div>
    <p v-if="aperto && !loading && indirizzi && !indirizzi.length" class="negozio-nota">
      {{ t('portale.negozio.consegna.nessuno') }}
    </p>
    <button v-else-if="aperto && !loading && !indirizzi" type="button" class="negozio-btn" @click="carica">
      {{ t('portale.negozio.riprova') }}
    </button>
    <ul v-else-if="aperto && indirizzi" class="consegna__elenco">
      <li v-for="i in indirizzi" :key="`${i.origine}-${i.indirizzo_id}-${i.tipo_codice}`">
        <button
          type="button"
          class="consegna__voce"
          :aria-pressed="scelto(i)"
          :disabled="negozio.inScrittura"
          @click="scegli(i)"
        >
          <strong>{{ i.tipo_descrizione }}</strong>
          <span class="negozio-nota">{{ i.indirizzo }}</span>
        </button>
      </li>
    </ul>
  </section>
</template>

<style scoped>
.consegna {
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
}

.consegna__testa {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 0.75rem;
}

.consegna h2 {
  margin: 0;
  font-weight: 400;
}

.consegna__elenco {
  list-style: none;
  margin: 0;
  padding: 0;
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.consegna__voce {
  width: 100%;
  min-height: var(--app-clienti-tocco);
  padding: 0.625rem 0.875rem;
  display: flex;
  flex-direction: column;
  gap: 0.125rem;
  text-align: left;
  font: inherit;
  color: inherit;
  background: none;
  border: 1px solid var(--app-clienti-border);
  border-radius: var(--app-clienti-radius-sm);
  cursor: pointer;
}

.consegna__voce[aria-pressed='true'] {
  border-color: var(--app-clienti-accent);
  background: var(--app-clienti-accent-tenue);
}
</style>
