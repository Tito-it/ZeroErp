<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: «Prezzi bloccati» nella testata di contratto e offerta
//        (`listino_versione_bloccata`): il contratto tiene per tutta la durata i
//        prezzi di una versione del listino, invece di seguirlo. Si sceglie in
//        bozza e solo con un listino. Regola del 2: i due drawer, dalla nascita
//        (brief-db-listino-versione-chiusa-dalle-date, giro 2).
// ⚠️ Lo spegnimento arriva come booleano e non come funzione: il drawer scrive
//    per esteso `testata.bloccato('listino_versione_bloccata')`, ed e' li' che
//    lo legge il presidio `campiFormTestata.spec.js`.
// ⭐ Tolto il listino la scelta si spegne da sola: resterebbe accesa dietro un
//    campo spento, e il DB la rifiuterebbe.
import { useId, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import ToggleSwitch from 'primevue/toggleswitch'

const props = defineProps({
  listinoId: { type: Number, default: null },
  bloccato: { type: Boolean, default: false },
  campiErrati: { type: Array, default: () => [] },
})

const scelta = defineModel({ type: Boolean, default: false })

const { t } = useI18n()
const inputId = useId()

watch(() => props.listinoId, (id) => {
  if (id == null && scelta.value) scelta.value = false
})
</script>

<template>
  <div class="form-field">
    <label :for="inputId">{{ t('vendite.listini.field_prezzi_bloccati') }}</label>
    <div class="app-form-inline-toggle">
      <ToggleSwitch
        v-model="scelta"
        :input-id="inputId"
        :disabled="bloccato || listinoId == null"
        :invalid="campiErrati.includes('listino_versione_bloccata')"
      />
      <small class="app-text-muted">{{ t('vendite.listini.hint_prezzi_bloccati') }}</small>
    </div>
  </div>
</template>
