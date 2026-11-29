<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: Il ritiro di un conto bancario chiuso dalla banca (brief-db-ritiro-
//        conto-bancario, R-BE-1): la data `obsoleto_dal` del conto del
//        REGISTRO, non del legame. Oggi o passata = ritirato; futura = ritiro
//        programmato; «Riporta in uso» la toglie (D-RC-4, lo stesso gesto).
// Note: ⭐ Un gesto suo, una chiamata sola (`PATCH /conti-bancari/<id>/`), e
//        non un campo del form del legame: il conto e' uno per IBAN e il
//        ritiro vale per TUTTI i soggetti che lo usano, mentre il form salva il
//        legame di questo soggetto. Due PATCH dallo stesso Salva non sarebbero
//        atomiche.
//        ⭐ Che cosa vuol dire «ritirato» lo decide il DB alla data operativa
//        (`conto_ritirato`): qui non si confrontano date. Il guard che ferma
//        gli usi nuovi e la vista delle candidate sono del DB.

import { ref, computed, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useFotografiaDialog } from '../../core/composables/useFotografiaDialog'
import { updateContoBancario } from '../api/anagrafiche'
import { displayDate, toDateString, parseIsoDate, oggiAziendale } from '../../core/utils/date'
import { DATE_FORMAT } from '../../core/constants'
import AppDialog from '../../core/components/AppDialog.vue'
import FormFooter from '../../core/components/FormFooter.vue'
import DatePicker from 'primevue/datepicker'
import Button from 'primevue/button'
import Message from 'primevue/message'

const { t } = useI18n()
const { execute, loading, campiErrati } = useApiHandler()

// `conto`: la riga del legame come la dà la lista (`conto_bancario_id`,
// `iban`, `conto_obsoleto_dal`).
const props = defineProps({
  visible: { type: Boolean, default: false },
  conto: { type: Object, default: null },
})
const emit = defineEmits(['update:visible', 'saved'])

const dataRitiro = ref(null)
const haGiaRitiro = computed(() => props.conto?.conto_obsoleto_dal != null)

// All'apertura: la data che il conto ha gia', altrimenti oggi.
watch(() => props.visible, (v) => {
  if (!v || !props.conto) return
  dataRitiro.value = parseIsoDate(props.conto.conto_obsoleto_dal) ?? oggiAziendale()
  fotografia.fissa()
})

function chiudi() {
  emit('update:visible', false)
}

// Scopo: scrive la data (o la toglie con `null`) e, se riesce, avvisa il
//        drawer che rilegge la lista.
async function scrivi(obsoletoDal, successMessage) {
  if (loading.value || !props.conto) return
  const res = await execute(
    () => updateContoBancario(props.conto.conto_bancario_id, { obsoleto_dal: obsoletoDal }),
    { successMessage },
  )
  // useApiHandler.execute ritorna null SOLO su errore.
  if (res !== null) {
    emit('saved', res)
    chiudi()
  }
}

function conferma() {
  if (!dataRitiro.value) return
  scrivi(
    toDateString(dataRitiro.value),
    t('anagrafiche.conti_bancari.ritiro_salvato', { data: displayDate(dataRitiro.value) }),
  )
}

function riportaInUso() {
  scrivi(null, t('anagrafiche.conti_bancari.ritiro_tolto'))
}

// D-14: uscire con dati inseriti chiede (AppDialog `conferma-uscita`).
const fotografia = useFotografiaDialog(
  () => ({ dataRitiro: dataRitiro.value }),
  { visibile: () => props.visible, fissaAllApertura: false },
)
</script>

<template>
  <AppDialog
    :visible="visible"
    :conferma-uscita="fotografia.chiudiConConferma"
    :header="t('anagrafiche.conti_bancari.ritiro_titolo')"
    width="sm"
    :loading="loading"
    @update:visible="chiudi"
  >
    <p class="app-dialog-intro app-mono">{{ conto?.iban }}</p>

    <Message severity="warn" :closable="false">
      {{ t('anagrafiche.conti_bancari.ritiro_avviso') }}
    </Message>

    <div class="form-grid mt-05">
      <div class="form-field">
        <label for="ritiro-conto-data">{{ t('anagrafiche.conti_bancari.ritirato_dal') }}</label>
        <DatePicker v-model="dataRitiro" input-id="ritiro-conto-data" :date-format="DATE_FORMAT"
          show-icon icon-display="input"
          :invalid="campiErrati.includes('obsoleto_dal')" />
        <small class="app-text-muted mt-025">{{ t('anagrafiche.conti_bancari.ritiro_hint') }}</small>
      </div>
    </div>

    <!-- Oltre ad Annulla/Conferma, «Riporta in uso» quando il conto ha gia'
         una data: e' lo stesso gesto, con la data tolta. -->
    <template #footer="{ chiudi: annulla }">
      <Button
        v-if="haGiaRitiro"
        :label="t('anagrafiche.conti_bancari.riporta_in_uso')"
        text
        :loading="loading"
        @click="riportaInUso"
      />
      <FormFooter
        :save-label="t('anagrafiche.conti_bancari.ritira')"
        save-severity="warn"
        :loading="loading"
        :disabled="!dataRitiro"
        @cancel="annulla"
        @save="conferma"
      />
    </template>
  </AppDialog>
</template>
