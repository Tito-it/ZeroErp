<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: l'amministratore risponde a una richiesta: un esito e una risposta,
//        che chiudono la pratica. La risposta la legge chi ha chiesto: il
//        dialog avvisa di non nominare altre aziende, perche' il database non
//        lo puo' controllare.
import { ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import Message from 'primevue/message'
import SelectButton from 'primevue/selectbutton'
import MotivoDialog from './MotivoDialog.vue'
import { chiudiRichiesta } from '../api/richiesteAmministratore'
import { useApiHandler } from '../composables/useApiHandler'
import { ESITO_RICHIESTA_AMMINISTRATORE } from '../constants'

const props = defineProps({
  visible: { type: Boolean, required: true },
  // La riga di `pratiche.vw_richieste_amministratore`.
  richiesta: { type: Object, default: null },
})
const emit = defineEmits(['update:visible'])

const { t } = useI18n()
const { execute, loading, campiErrati } = useApiHandler()

const esito = ref(ESITO_RICHIESTA_AMMINISTRATORE.ESEGUITA)
const opzioni = Object.values(ESITO_RICHIESTA_AMMINISTRATORE)

// ⚠️ `flush: 'sync'`: prima della fotografia di `MotivoDialog`.
watch(() => props.visible, (aperto) => {
  if (aperto) esito.value = ESITO_RICHIESTA_AMMINISTRATORE.ESEGUITA
}, { flush: 'sync' })

async function rispondi(risposta) {
  const ok = await execute(
    () => chiudiRichiesta(props.richiesta.pratica_id, { esito: esito.value, risposta }),
    { successMessage: t('core.richiesta_amministratore.risposta_inviata') },
  )
  if (ok === null) return
  emit('update:visible', false)
}
</script>

<template>
  <MotivoDialog
    :visible="visible"
    :header="t('core.richiesta_amministratore.rispondi')"
    :label="t('core.richiesta_amministratore.risposta')"
    obbligatorio
    :save-label="t('core.richiesta_amministratore.rispondi')"
    :loading="loading"
    :invalid="campiErrati.includes('risposta')"
    :altri-campi="() => ({ esito: esito })"
    @update:visible="(v) => emit('update:visible', v)"
    @conferma="rispondi"
  >
    <div class="form-field">
      <label>{{ t('core.richiesta_amministratore.esito') }}</label>
      <SelectButton
        v-model="esito"
        :options="opzioni"
        :option-label="(e) => t(`core.richiesta_amministratore.esiti.${e}`)"
        :allow-empty="false"
      />
      <small class="app-text-muted">{{ t(`core.richiesta_amministratore.esiti_aiuto.${esito}`) }}</small>
    </div>
    <Message severity="warn" :closable="false" size="small">
      {{ t('core.richiesta_amministratore.avviso_altre_aziende') }}
    </Message>
  </MotivoDialog>
</template>
