<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: dove si consegna: l'indirizzo che vale adesso, e la scelta fra quelli
//        che il cliente ha gia' in anagrafica (D-N16). Serve due volte: la
//        consegna di un carrello, e la consegna abituale di una fornitura nel
//        profilo. ⛔ Qui non si scrive niente: la scelta la porta `scegli`, di
//        chi ospita, e la consegna riletta torna dalla prop.
// ⭐ Senza una consegna l'elenco e' gia' aperto. Con un indirizzo solo lo si
//    propone, ma lo sceglie il cliente.
import { computed, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import { useApiHandler } from '../../../core/composables/useApiHandler'
import { listIndirizziConsegna } from '../api'

const props = defineProps({
  // La fornitura di cui si sceglie la consegna.
  clienteId: { type: Number, required: true },
  // La consegna di adesso: `{ origine, indirizzo_id, indirizzo }`, o null.
  consegna: { type: Object, default: null },
  titolo: { type: String, required: true },
  // Porta la scelta a chi la scrive: `(indirizzo) => Promise<riuscita>`.
  scegli: { type: Function, required: true },
  // Si legge e non si cambia (la consegna abituale a negozio chiuso).
  modificabile: { type: Boolean, default: true },
  occupato: { type: Boolean, default: false },
})
const { t } = useI18n()
const { execute, loading } = useApiHandler()

// null = non ancora letti, o lettura non riuscita.
const indirizzi = ref(null)
const cambia = ref(false)
const aperto = computed(() => props.modificabile && (cambia.value || !props.consegna))
const scelto = (i) => i.origine === props.consegna?.origine && i.indirizzo_id === props.consegna?.indirizzo_id

async function carica() {
  indirizzi.value = (await execute(() => listIndirizziConsegna(props.clienteId)))?.results ?? null
}

async function conferma(indirizzo) {
  if (await props.scegli(indirizzo)) cambia.value = false
}

// I candidati si leggono quando l'elenco si apre la prima volta.
watch(aperto, (ora) => { if (ora && !indirizzi.value && !loading.value) carica() }, { immediate: true })
</script>

<template>
  <section class="consegna">
    <div class="consegna__testa">
      <div>
        <h3 class="negozio-nota">{{ titolo }}</h3>
        <strong v-if="consegna">{{ consegna.indirizzo }}</strong>
        <span v-else>{{ t(modificabile ? 'portale.negozio.consegna.da_scegliere' : 'portale.negozio.consegna.assente') }}</span>
      </div>
      <button
        v-if="consegna && modificabile" type="button" class="negozio-btn" :aria-expanded="aperto"
        @click="cambia = !cambia"
      >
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
          :disabled="occupato"
          @click="conferma(i)"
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

.consegna h3 {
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
