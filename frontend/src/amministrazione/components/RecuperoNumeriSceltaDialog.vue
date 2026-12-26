<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: IL RECUPERO DEI NUMERI SENZA PARTIRE DAL CONTATORE — si sceglie il
//        registro, poi il suo contatore, e si apre la procedura di sempre
//        (`RecuperoNumeriDialog`). Lo apre il pulsante «Recupera numeri»
//        della lista dei recuperi, in Tool fatturazione (Tid, 2026-12-25).
//
// ⛔ Qui si sceglie e basta: che cosa è liberabile, motivi e conferma stanno
//    nella procedura. L'elenco porta i registri per cui la
//    procedura vale (`listRegistriRecuperabili`), spenti compresi.
// ⭐ Una scelta sola non si chiede: con un registro, o un contatore, si
//    seleziona da sé.
import { computed, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import Message from 'primevue/message'
import Select from 'primevue/select'

import AppDialog from '../../core/components/AppDialog.vue'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useFetchVersion } from '../../core/composables/useFetchVersion'
import { listRegistriRecuperabili } from '../api/recuperoNumeri'
import { getRegistro } from '../api/registriNumerazione'
import { etichettaContatore } from '../etichettaContatore'
import RecuperoNumeriDialog from './RecuperoNumeriDialog.vue'

const props = defineProps({
  visible: { type: Boolean, required: true },
})
const emit = defineEmits(['update:visible', 'recuperato'])

const { t } = useI18n()
const { execute: leggiRegistri, loading: leggendoRegistri, messaggioErrore: erroreRegistri } = useApiHandler()
const { execute: leggiContatori, loading: leggendoContatori, messaggioErrore: erroreContatori } = useApiHandler()

const registri = ref([])
const registroId = ref(null)
// `null` = non ancora letti; `[]` = il registro non ha mai numerato.
const contatori = ref(null)
const contatore = ref(null)
const proceduraVisibile = ref(false)

const opzioniRegistro = computed(() => registri.value.map((r) => {
  const nome = `${r.codice} — ${r.descrizione}`
  return {
    value: r.id,
    label: r.attivo === false
      ? t('amministrazione.registri_numerazione.recupero.scelta.registro_spento', { registro: nome })
      : nome,
  }
}))
const opzioniContatore = computed(() => (contatori.value ?? []).map((c) => ({
  value: c,
  label: t('amministrazione.registri_numerazione.recupero.scelta.contatore_opzione', {
    contatore: etichettaContatore(t, c), numero: c.last_numero,
  }),
})))

// Le risposte arrivate dopo una riapertura o un'altra scelta si scartano.
const fvRegistri = useFetchVersion()
const fvContatori = useFetchVersion()

async function caricaRegistri() {
  const mia = fvRegistri.tag()
  const res = await leggiRegistri(() => listRegistriRecuperabili(), { silent: true })
  if (!fvRegistri.isCurrent(mia)) return
  registri.value = res?.results ?? []
  if (registri.value.length === 1) registroId.value = registri.value[0].id
}

watch(registroId, async (id) => {
  const mia = fvContatori.tag()
  contatori.value = null
  contatore.value = null
  if (id == null) return
  const res = await leggiContatori(() => getRegistro(id), { silent: true })
  if (!fvContatori.isCurrent(mia) || !res) return
  contatori.value = res.progressivi ?? []
  if (contatori.value.length === 1) contatore.value = contatori.value[0]
})

watch(
  () => props.visible,
  (aperto) => {
    fvRegistri.invalidate()
    if (!aperto) return
    registri.value = []
    registroId.value = null
    caricaRegistri()
  },
  { immediate: true },
)

// Scopo: passa alla procedura. Un dialog alla volta: la scelta si chiude.
function avanti() {
  if (!contatore.value) return
  proceduraVisibile.value = true
  emit('update:visible', false)
}
</script>

<template>
  <!-- conferma-uscita: nessuna — due scelte da un menu, niente di scritto da perdere -->
  <AppDialog
    :visible="visible"
    :header="t('amministrazione.registri_numerazione.recupero.scelta.titolo')"
    width="sm"
    :save-label="t('amministrazione.registri_numerazione.recupero.scelta.avanti')"
    :save-disabled="!contatore"
    @update:visible="(v) => emit('update:visible', v)"
    @save="avanti"
  >
    <p class="app-dialog-intro">{{ t('amministrazione.registri_numerazione.recupero.scelta.intro') }}</p>

    <Message v-if="erroreRegistri" severity="error" :closable="false" data-test="errore-registri">
      {{ erroreRegistri }}
    </Message>
    <p
      v-else-if="!leggendoRegistri && !registri.length"
      class="app-text-muted"
      data-test="nessun-registro"
    >
      {{ t('amministrazione.registri_numerazione.recupero.scelta.nessun_registro') }}
    </p>

    <div class="form-field">
      <label for="recupero-registro">{{ t('amministrazione.registri_numerazione.recupero.scelta.registro') }}</label>
      <Select
        v-model="registroId"
        input-id="recupero-registro"
        :options="opzioniRegistro"
        option-label="label"
        option-value="value"
        filter
        fluid
        :loading="leggendoRegistri"
        :placeholder="t('amministrazione.registri_numerazione.recupero.scelta.registro_placeholder')"
      />
    </div>

    <!-- ⚠️ Solo col registro scelto: alla riapertura il registro si azzera, e
         l'errore di quello di prima resterebbe al posto del contatore. -->
    <Message v-if="registroId != null && erroreContatori" severity="error" :closable="false" data-test="errore-contatori">
      {{ erroreContatori }}
    </Message>
    <p v-else-if="contatori && !contatori.length" class="app-text-muted" data-test="nessun-contatore">
      {{ t('amministrazione.registri_numerazione.recupero.scelta.nessun_contatore') }}
    </p>
    <div v-else class="form-field">
      <label for="recupero-contatore">{{ t('amministrazione.registri_numerazione.recupero.scelta.contatore') }}</label>
      <Select
        v-model="contatore"
        input-id="recupero-contatore"
        :options="opzioniContatore"
        option-label="label"
        option-value="value"
        fluid
        :loading="leggendoContatori"
        :disabled="!contatori"
        :placeholder="t('amministrazione.registri_numerazione.recupero.scelta.contatore_placeholder')"
      />
    </div>
  </AppDialog>

  <RecuperoNumeriDialog
    v-model:visible="proceduraVisibile"
    :registro-id="registroId"
    :anno="contatore?.anno ?? null"
    :serie="contatore?.serie ?? ''"
    @recuperato="(esito) => emit('recuperato', esito)"
  />
</template>
