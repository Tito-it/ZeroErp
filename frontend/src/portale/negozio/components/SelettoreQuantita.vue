<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: la quantita' di un articolo: meno, il numero (si scrive anche a mano),
//        piu'. Emette la quantita' FINALE. ⛔ Le regole dell'unita' (interi,
//        decimali, passo) le giudica il backend: qui il passo serve solo a
//        muoversi di quanto l'articolo si vende.
import { computed, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import { MANAGE_ICONS } from '../../../core/constants'
import { formatQuantita, QTA_MAX_DECIMALI } from '../../../core/utils/format'
import { leggiQuantita } from '../formato'

const props = defineProps({
  modelValue: { type: [Number, String], required: true },
  passo: { type: [Number, String], default: null },
  // La quantita' piu' bassa a cui si arriva col «meno».
  minimo: { type: Number, default: 0 },
  disabled: { type: Boolean, default: false },
  nome: { type: String, required: true },
})
const emit = defineEmits(['update:modelValue'])
const { t } = useI18n()

const valore = computed(() => Number(props.modelValue))
const passoUtile = computed(() => Number(props.passo) || 1)
const testo = ref('')
const allinea = () => { testo.value = formatQuantita(valore.value) }
watch(() => props.modelValue, allinea, { immediate: true })

// ⚠️ 0,1 + 0,2 non fa 0,3: senza arrotondare arriverebbe al backend una
//    quantita' con troppi decimali.
const pulita = (n) => Number(n.toFixed(QTA_MAX_DECIMALI))

function muovi(verso) {
  const nuova = pulita(valore.value + verso * passoUtile.value)
  if (nuova >= props.minimo) emit('update:modelValue', nuova)
}

// Scopo: il numero scritto a mano. Cio' che non e' una quantita' torna com'era.
// ⛔ `minimo` ferma il «meno», non chi scrive: mezzo chilo si ordina, se l'unita'
//    lo ammette, e a dirlo e' il backend.
function scritto() {
  const nuova = leggiQuantita(testo.value)
  if (Number.isFinite(nuova) && (nuova > 0 || nuova >= props.minimo) && nuova !== valore.value) {
    emit('update:modelValue', pulita(nuova))
  }
  allinea()
}
</script>

<template>
  <div class="selettore-qta" role="group" :aria-label="t('portale.negozio.quantita.gruppo', { nome })">
    <button
      type="button"
      :aria-label="t('portale.negozio.quantita.meno')"
      :disabled="disabled || valore - passoUtile < minimo"
      @click="muovi(-1)"
    >
      <i :class="MANAGE_ICONS.RIDUCI" aria-hidden="true" />
    </button>
    <input
      v-model="testo"
      type="text"
      inputmode="decimal"
      :aria-label="t('portale.negozio.quantita.campo')"
      :disabled="disabled"
      @change="scritto"
    >
    <button type="button" :aria-label="t('portale.negozio.quantita.piu')" :disabled="disabled" @click="muovi(1)">
      <i :class="MANAGE_ICONS.ADD" aria-hidden="true" />
    </button>
  </div>
</template>

<style scoped>
.selettore-qta {
  flex: none;
  display: inline-flex;
  align-items: center;
  gap: 0.125rem;
  padding: 2px;
  border-radius: 24px;
  background: var(--app-clienti-bg);
}

.selettore-qta button {
  width: var(--app-clienti-tocco);
  height: var(--app-clienti-tocco);
  padding: 0;
  color: var(--app-clienti-text);
  background: var(--app-clienti-surface);
  border: 0;
  border-radius: 50%;
  cursor: pointer;
}

.selettore-qta button:disabled {
  opacity: 0.45;
  cursor: default;
}

.selettore-qta input {
  width: 3.25rem;
  height: var(--app-clienti-tocco);
  padding: 0;
  text-align: center;
  font: inherit;
  font-weight: 700;
  color: inherit;
  background: none;
  border: 0;
}
</style>
