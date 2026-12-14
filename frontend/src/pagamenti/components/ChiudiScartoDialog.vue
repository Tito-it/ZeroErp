<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: LA CHIUSURA DI UNO SCARTO (giro 2b della revisione pagamenti,
//        R-G2b-5, Q24 (a)): una riga SCARTATA sotto una distinta registrata
//        e' denaro arrivato e non nostro, e resta aperta finche' qualcuno non
//        dice che cosa ne e' stato — restituito, o spiegato.
//
// ⭐ Si scrive UNA volta sola (`pagamenti.fn_chiudi_scartata`): dopo, la
//    riga esce dall'elenco degli incassi da risolvere. Se lo scarto era in
//    realta' denaro nostro, il gesto giusto non e' questo: e' il ripensamento.
// ⭐ La key del GESTO: un reinvio dopo un timeout riceve l'esito del primo.
import { computed, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import Message from 'primevue/message'
import SelectButton from 'primevue/selectbutton'
import Textarea from 'primevue/textarea'

import AppDialog from '../../core/components/AppDialog.vue'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useChiaveGesto } from '../../core/composables/useChiaveGesto'
import { useFotografiaDialog } from '../../core/composables/useFotografiaDialog'
import { displayDate } from '../../core/utils/date'
import { formatCurrency } from '../../core/utils/format'
import { chiudiScartoRiga } from '../api/pagamenti'
import { ESITI_SCARTO } from '../vocabolari'

const props = defineProps({
  visible: { type: Boolean, default: false },
  riga: { type: [Object, null], default: null },
})
const emit = defineEmits(['update:visible', 'chiuso'])

const { t } = useI18n()
const { execute, loading, campiErrati } = useApiHandler()
const gesto = useChiaveGesto()

const esito = ref(null)
const nota = ref('')

const opzioniEsito = computed(() => ESITI_SCARTO.map((codice) => ({
  value: codice,
  label: t(`pagamenti.chiudi_scarto.esito.${codice}`),
})))

watch(() => props.visible, (v) => {
  if (!v) return
  esito.value = null
  nota.value = ''
  gesto.azzera()
})

async function onChiudi() {
  const payload = {
    esito: esito.value,
    ...(nota.value.trim() ? { nota: nota.value.trim() } : {}),
  }
  const risposta = await execute(
    () => gesto.invia(
      { rigaId: props.riga.id, ...payload },
      (config) => chiudiScartoRiga(props.riga.id, payload, config),
    ),
    { successMessage: t('pagamenti.chiudi_scarto.fatto') },
  )
  if (risposta === null) return
  emit('chiuso', risposta)
  emit('update:visible', false)
}

// D-14: esito e nota sono lavoro dell'operatore.
const fotografia = useFotografiaDialog(
  () => ({ esito: esito.value, nota: nota.value }),
  { visibile: () => props.visible },
)
</script>

<template>
  <AppDialog
    :conferma-uscita="fotografia.chiudiConConferma"
    :visible="visible"
    :header="t('pagamenti.chiudi_scarto.titolo')"
    width="md"
    :loading="loading"
    :save-disabled="esito === null"
    :save-label="t('pagamenti.chiudi_scarto.conferma')"
    @update:visible="(v) => emit('update:visible', v)"
    @save="onChiudi"
    @cancel="emit('update:visible', false)"
  >
    <div class="form-grid">
      <Message severity="info" :closable="false">
        {{ t('pagamenti.chiudi_scarto.spiegazione') }}
      </Message>

      <Message v-if="riga" severity="secondary" :closable="false" size="small">
        {{ t('pagamenti.abbina.contesto', {
          importo: formatCurrency(riga.importo),
          data: displayDate(riga.data_pagamento),
        }) }}
        <template v-if="riga.riferimento_ente"> · {{ riga.riferimento_ente }}</template>
      </Message>

      <div class="form-field">
        <label>{{ t('pagamenti.chiudi_scarto.campo_esito') }} *</label>
        <SelectButton
          v-model="esito"
          :options="opzioniEsito"
          option-label="label"
          option-value="value"
          :invalid="campiErrati.includes('esito')"
        />
      </div>
      <div class="form-field">
        <label>{{ t('pagamenti.chiudi_scarto.campo_nota') }}</label>
        <Textarea v-model="nota" rows="2" auto-resize />
      </div>
    </div>
  </AppDialog>
</template>
