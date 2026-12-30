<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: UN passo «da fare adesso» della pratica, lavorato sul posto: chi se ne
//        occupa, il documento collegato, e il lavoro (`FlussoEsecuzione`) senza
//        aprire un drawer. Un passo non ancora iniziato offre il suo documento
//        o «Inizia il passo».
// ⭐ Un componente per passo: i passi attivi possono essere piu' d'uno, e
//    ciascuno ha il suo dettaglio, il suo form e le sue modifiche non salvate.
import { computed, ref, shallowRef, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import Button from 'primevue/button'
import Tag from 'primevue/tag'
import { getFlusso } from '../api/pratiche-api'
import { getUiActivity } from '../uiActivityRegistry'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useFetchVersion } from '../../core/composables/useFetchVersion'
import { useInjectReadonly } from '../../core/composables/useReadonlyMode'
import { faseSorgenteSeverity, statoFlussoSeverity } from '../../core/utils/severity'
import { MANAGE_ICONS } from '../../core/constants'
import FlussoEsecuzione from './FlussoEsecuzione.vue'

const props = defineProps({
  // La riga del percorso (`/percorso/`).
  step: { type: Object, required: true },
  pratica: { type: Object, required: true },
  // Un gesto dell'ospite in corso: blocca i click (anti doppia creazione).
  busy: { type: Boolean, default: false },
})

// `cambiata`: il passo e' cambiato (avvio, esito, assegnazione).
const emit = defineEmits(['cambiata', 'create-flusso', 'open-attivita'])

const { t } = useI18n()
const isReadonly = useInjectReadonly()
const { execute } = useApiHandler()

// Il dettaglio del flusso, riletto a ogni rilettura del percorso (la riga e' un
// oggetto nuovo). Quello di prima resta a video finche' non arriva il nuovo.
const dettaglio = shallowRef(null)
const versione = useFetchVersion()
watch(() => props.step, async (step) => {
  const mia = versione.tag()
  if (!step.flusso_id) { dettaglio.value = null; return }
  const d = await execute(() => getFlusso(props.pratica.id, step.flusso_id))
  if (d !== null && versione.isCurrent(mia)) dettaglio.value = d
}, { immediate: true })

const chi = computed(() => [
  props.step.risorsa_umana_display || t('core.agenda.non_assegnata'),
  props.step.unita_organizzativa_descrizione,
].filter(Boolean).join(' · '))

// Il documento del passo (azione_ui_key del template) si offre qui solo PRIMA
// che il passo esista: poi lo offre `FlussoEsecuzione`. Alcuni vogliono il
// cliente (`requiresActiveClient`).
const attivita = computed(() => {
  const voce = getUiActivity(props.step.template_azione_ui_key)
  if (!voce) return null
  if (voce.requiresActiveClient && props.pratica.billing_account_id == null) return null
  return voce
})
function apriAttivita() {
  emit('open-attivita', {
    key: props.step.template_azione_ui_key,
    praticaId: props.pratica.id,
    billingAccountId: props.pratica.billing_account_id ?? null,
    istanzaUtilityId: props.pratica.istanza_utility_id ?? null,
    // Il passo non esiste ancora: lo crea l'ospite, dal template.
    flussoId: null,
    templateFlussoId: props.step.template_flusso_id,
  })
}

const esecuzione = ref(null)
defineExpose({
  modificato: computed(() => Boolean(esecuzione.value?.modificato)),
  chiudiConConferma: (chiudi) => (
    esecuzione.value ? esecuzione.value.chiudiConConferma(chiudi) : chiudi()
  ),
})
</script>

<template>
  <article class="passo-adesso">
    <div class="passo-adesso-testa">
      <strong class="passo-adesso-titolo">
        {{ step.template_flusso_descrizione || step.template_flusso_codice }}
      </strong>
      <Tag
        v-if="step.flusso_id && step.stato_descrizione"
        :value="step.stato_descrizione"
        :severity="statoFlussoSeverity(step.stato_codice_interno)"
      />
    </div>
    <!-- Un passo non ancora iniziato non ha un'assegnazione da dire. -->
    <span v-if="step.flusso_id" class="app-text-muted">{{ t('pratiche.passo_chi', { chi }) }}</span>
    <!-- Lo stato vivo del documento collegato (proiezione V10). -->
    <span v-if="step.doc_risolto === true" class="passo-adesso-doc">
      {{ step.doc_sorgente_descrizione }}
      <Tag :value="step.doc_stato_descrizione" :severity="faseSorgenteSeverity(step.doc_fase, step.doc_esito)" />
    </span>

    <template v-if="dettaglio">
      <FlussoEsecuzione
        ref="esecuzione"
        :flusso="dettaglio"
        :pratica-id="pratica.id"
        @saved="emit('cambiata')"
        @open-attivita="(payload) => emit('open-attivita', payload)"
      />
      <div v-if="esecuzione?.daRegistrare">
        <Button
          :label="esecuzione.salvaEtichetta ?? t('pratiche.flusso_registra_esito')"
          :icon="MANAGE_ICONS.SAVE"
          :disabled="esecuzione.salvaSpento || busy"
          :loading="esecuzione.loading"
          @click="esecuzione.salva()"
        />
      </div>
    </template>
    <div v-else-if="!step.flusso_id && !isReadonly">
      <Button
        v-if="attivita"
        :label="t(attivita.label)"
        :icon="attivita.icon"
        :disabled="busy"
        @click="apriAttivita"
      />
      <Button
        v-else
        :label="t('pratiche.percorso_crea')"
        :icon="MANAGE_ICONS.PLAY"
        :disabled="busy"
        @click="emit('create-flusso', step.template_flusso_id)"
      />
    </div>
  </article>
</template>

<style scoped>
.passo-adesso {
  display: flex;
  flex-direction: column;
  gap: 0.6rem;
  padding: 1rem;
  border: 1px solid var(--app-accent-color);
  border-radius: var(--app-border-radius);
  background: var(--app-surface-bg);
}
.passo-adesso-testa {
  display: flex;
  align-items: center;
  justify-content: space-between;
  flex-wrap: wrap;
  gap: 0.5rem;
}
.passo-adesso-titolo {
  font-size: var(--app-font-size-lg);
}
.passo-adesso-doc {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 0.4rem;
}
</style>
