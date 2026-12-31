<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: l'operatore fermato da un rifiuto scrive all'amministratore: una nota
//        e, se serve, una scadenza (senza, scade oggi: lo decide il database).
//        Uno per tutta l'app, in `App.vue`, caricato alla prima apertura; lo
//        apre il toast dell'errore (`core/richiestaAmministratore.js`).
import { ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import DatePicker from 'primevue/datepicker'
import MotivoDialog from './MotivoDialog.vue'
import { inviaRichiesta } from '../api/richiesteAmministratore'
import { useApiHandler } from '../composables/useApiHandler'
import { useNotify } from '../composables/useNotify'
import { useTabEvents } from '../composables/useTabEvents'
import { DATE_FORMAT, TAB_ENTITIES } from '../constants'
import { richiestaOggetto } from '../richiestaAmministratore'
import { oggiAziendale, toDateStringOrNull } from '../utils/date'

const visible = defineModel('visible', { type: Boolean, required: true })

const { t } = useI18n()
const notify = useNotify()
const { emitDataChanged } = useTabEvents()
const { execute, loading, campiErrati } = useApiHandler()

const scadenza = ref(null)

// ⚠️ `flush: 'sync'`: la fotografia di `MotivoDialog` si prende all'apertura, e
//    la scadenza della richiesta di prima non deve entrarci.
watch(visible, (aperto) => { if (aperto) scadenza.value = null }, { flush: 'sync' })

async function invia(nota) {
  const esito = await execute(() => inviaRichiesta({
    ...richiestaOggetto.value,
    nota,
    data_scadenza: toDateStringOrNull(scadenza.value),
  }))
  if (esito === null) return
  visible.value = false
  // La richiesta e' una pratica: l'agenda a destra la mostra subito.
  emitDataChanged(TAB_ENTITIES.PRATICA, esito.pratica_id)
  if (esito.gia_aperta) notify.info(t('core.richiesta_amministratore.gia_aperta'))
  else notify.success(t('core.richiesta_amministratore.inviata'))
}
</script>

<template>
  <MotivoDialog
    v-model:visible="visible"
    :header="t('core.richiesta_amministratore.chiedi')"
    :label="t('core.richiesta_amministratore.nota')"
    :aiuto="t('core.richiesta_amministratore.nota_aiuto')"
    :save-label="t('core.richiesta_amministratore.invia')"
    :loading="loading"
    :invalid="campiErrati.includes('nota')"
    :altri-campi="() => ({ scadenza: scadenza })"
    @conferma="invia"
  >
    <p>{{ t('core.richiesta_amministratore.spiegazione') }}</p>
    <div class="form-field">
      <label>{{ t('core.richiesta_amministratore.scadenza') }}</label>
      <DatePicker
        v-model="scadenza"
        :date-format="DATE_FORMAT"
        :min-date="oggiAziendale()"
        :invalid="campiErrati.includes('data_scadenza')"
        show-icon
        show-button-bar
      />
      <small class="app-text-muted">{{ t('core.richiesta_amministratore.scadenza_aiuto') }}</small>
    </div>
  </MotivoDialog>
</template>
