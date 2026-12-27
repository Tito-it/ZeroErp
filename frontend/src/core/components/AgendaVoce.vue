<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: un'attivita' (uno step) o una pratica da portare avanti nell'agenda.
//        Il gesto e' uno: aprire la pratica, sul passo se la voce ne ha uno.
import { computed } from 'vue'
import { useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import Button from 'primevue/button'
import Tag from 'primevue/tag'
import { FASCIA_AGENDA, MANAGE_ICONS, TIPO_VOCE_AGENDA } from '../constants'
import { displayDate } from '../utils/date'
import { prioritaPraticaSeverity, statoFlussoSeverity, statoPraticaSeverity } from '../utils/severity'

const props = defineProps({
  // Una voce di `pratiche.fn_agenda_voci`.
  voce: { type: Object, required: true },
  // Vista del reparto: di ogni voce si dice di chi e' e di quale reparto.
  conAssegnatario: { type: Boolean, default: false },
  // Si guardano piu' aziende insieme: di ogni voce si dice quale.
  conEmittente: { type: Boolean, default: false },
})

const { t } = useI18n()
const router = useRouter()

const titolo = computed(() =>
  props.voce.flusso_descrizione || props.voce.pratica_descrizione || props.voce.tipo_prestazione_descrizione)

// Di che pratica si parla, senza ripetere il titolo.
const contesto = computed(() => [
  props.voce.pratica_codice,
  props.voce.tipo_prestazione_descrizione,
  props.voce.pratica_descrizione,
  props.voce.soggetto_ragione_sociale,
  props.conEmittente ? props.voce.emittente_ragione_sociale : null,
].filter(v => v && v !== titolo.value).join(' · '))

const scadenza = computed(() => {
  const { data_scadenza, fascia, giorni_mancanti } = props.voce
  if (!data_scadenza) return ''
  const data = t('core.agenda.scadenza', { data: displayDate(data_scadenza) })
  if (fascia !== FASCIA_AGENDA.SCADUTA) return data
  const n = -giorni_mancanti
  return `${data} · ${t('core.agenda.in_ritardo', { n }, n)}`
})

const statoSeverity = computed(() => (
  props.voce.tipo === TIPO_VOCE_AGENDA.PRATICA ? statoPraticaSeverity : statoFlussoSeverity
)(props.voce.stato_codice_interno))

// Lo stesso link della coda di lavoro (`PraticheHome`).
function apri() {
  const { flusso_id, pratica_id } = props.voce
  router.push({
    name: 'pratiche-gestione',
    query: flusso_id ? { pratica_id, flusso_id } : { pratica_id },
  })
}
</script>

<template>
  <div class="app-voce-registro app-voce-azioni">
    <div class="app-voce-azioni__testo">
      <div class="app-voce-azioni__riga">
        <Tag :value="t(`core.agenda.tipi.${voce.tipo}`)" severity="secondary" />
        <strong>{{ titolo }}</strong>
        <Tag :value="voce.stato_descrizione" :severity="statoSeverity" />
        <Tag
          v-if="voce.priorita_descrizione"
          :value="voce.priorita_descrizione"
          :severity="prioritaPraticaSeverity(voce.priorita_codice_interno)"
        />
      </div>
      <small class="app-text-muted">{{ contesto }}</small>
      <small v-if="scadenza" class="app-text-muted">{{ scadenza }}</small>
      <small v-if="conAssegnatario" class="app-text-muted">
        {{ voce.assegnatario || t('core.agenda.non_assegnata') }}
        <template v-if="voce.reparto"> · {{ voce.reparto }}</template>
      </small>
    </div>
    <Button
      :icon="MANAGE_ICONS.VAI_A"
      :aria-label="t('core.agenda.apri_pratica', { codice: voce.pratica_codice })"
      v-tooltip.left="t('core.agenda.apri_pratica', { codice: voce.pratica_codice })"
      text
      rounded
      size="small"
      @click="apri"
    />
  </div>
</template>
