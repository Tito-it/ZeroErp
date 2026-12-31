<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: «Le tue forniture» nel profilo: per ognuna l'indirizzo della
//        fornitura, la consegna abituale e la fatturazione
//        (guida negozio-area-clienti §5.3). Ci sono tutte, anche quelle per
//        cui il negozio e' chiuso.
// ⭐ La consegna abituale la cambia il cliente, fra gli indirizzi che ha gia',
//    e vale dal carrello successivo. Se si puo' cambiare lo dice il backend
//    (`consegna_modificabile`). La fatturazione si legge soltanto.
import { onMounted, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import { useApiHandler } from '../../../core/composables/useApiHandler'
import { useNotify } from '../../../core/composables/useNotify'
import { STATUS_ICONS } from '../../../core/constants'
import { listForniture, scegliConsegnaAbituale } from '../api'
import { nomeFornitura } from '../formato'
import SceltaConsegna from './SceltaConsegna.vue'

const { t } = useI18n()
const notify = useNotify()
const { execute: leggi, loading: inLettura } = useApiHandler()
const { execute: scrivi, loading: inScrittura } = useApiHandler()

// null = non ancora lette, o lettura non riuscita.
const forniture = ref(null)

async function carica() {
  forniture.value = (await leggi(() => listForniture(), { silent: true }))?.results ?? null
}

const consegnaDi = (f) => (f.consegna_indirizzo_id == null ? null : {
  origine: f.consegna_origine, indirizzo_id: f.consegna_indirizzo_id, indirizzo: f.consegna_indirizzo,
})

// Scopo: porta la scelta al backend e mette a video la fornitura che rende.
async function scegli(fornitura, indirizzo) {
  const riletta = await scrivi(() => scegliConsegnaAbituale(fornitura.cliente_id, {
    origine: indirizzo.origine, indirizzo_id: indirizzo.indirizzo_id,
  }))
  if (riletta === null) return false
  forniture.value = forniture.value.map((f) => (f.cliente_id === riletta.cliente_id ? riletta : f))
  notify.success(t('portale.profile.forniture.consegna_cambiata'))
  return true
}

onMounted(carica)
</script>

<template>
  <section class="forniture-profilo">
    <h2>{{ t('portale.profile.forniture.titolo') }}</h2>
    <div v-if="inLettura && !forniture" class="app-loading"><i :class="STATUS_ICONS.CARICAMENTO" /></div>
    <p v-else-if="!forniture" class="negozio-nota">
      {{ t('portale.negozio.errore_titolo') }}
      <button type="button" class="negozio-btn" @click="carica">{{ t('portale.negozio.riprova') }}</button>
    </p>
    <p v-else-if="!forniture.length" class="negozio-nota">{{ t('portale.profile.forniture.nessuna') }}</p>
    <ul v-else class="negozio-elenco negozio-pagina">
      <li v-for="f in forniture" :key="f.cliente_id" class="negozio-card forniture-profilo__voce">
        <strong>{{ nomeFornitura(f) }}</strong>
        <SceltaConsegna
          :cliente-id="f.cliente_id"
          :consegna="consegnaDi(f)"
          :titolo="t('portale.profile.forniture.consegna_abituale')"
          :scegli="(indirizzo) => scegli(f, indirizzo)"
          :modificabile="f.consegna_modificabile"
          :occupato="inScrittura"
        />
        <p v-if="!f.consegna_modificabile" class="negozio-nota">{{ t('portale.profile.forniture.consegna_ferma') }}</p>
        <div>
          <h3 class="negozio-nota">{{ t('portale.profile.forniture.fatturazione') }}</h3>
          <strong v-if="f.fatturazione_indirizzo">{{ f.fatturazione_indirizzo }}</strong>
          <span v-else>{{ t('portale.profile.forniture.fatturazione_assente') }}</span>
          <p class="negozio-nota">{{ t('portale.profile.forniture.fatturazione_nota') }}</p>
        </div>
      </li>
    </ul>
  </section>
</template>

<style scoped>
.forniture-profilo h2 {
  margin: 0 0 0.75rem;
  font-size: 1.125rem;
}

.forniture-profilo__voce {
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
}

.forniture-profilo__voce h3 {
  margin: 0;
  font-weight: 400;
}

.forniture-profilo__voce p {
  margin: 0.25rem 0 0;
}
</style>
