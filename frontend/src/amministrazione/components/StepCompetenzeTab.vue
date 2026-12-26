<script setup>
// Sotto-lista COMPETENZE di uno step (FE-3.3): unità organizzativa + risorsa
// umana. La risorsa si sceglie cercando l'operatore (`OperatoreLookup`): si salva
// la `risorsa_umana_id` della sua riga. Scaffold nello shell.
// ⛔ Fino al 2026-12-26 era una tendina coi primi 200 operatori: gli altri non si
//    potevano scegliere, e niente lo diceva.
import { computed, reactive, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import ToggleSwitch from 'primevue/toggleswitch'
import LookupSelect from '../../core/components/LookupSelect.vue'
import OperatoreLookup from '../../core/components/OperatoreLookup.vue'
import { useInjectReadonly } from '../../core/composables/useReadonlyMode'
import { useStepFigliCollection } from '../composables/useStepFigliCollection'
import { useStepCompetenzeListaStore } from '../stores/definizioneListeFiglie'
import CollectionEditorPanel from './CollectionEditorPanel.vue'

const props = defineProps({
  definizioneId: { type: Number, required: true },
  stepId: { type: Number, required: true },
})

const { t } = useI18n()
const readonly = useInjectReadonly()
// La lista configurabile del tab (R-C2): uno store per istanza.
const store = useStepCompetenzeListaStore()

const coll = useStepFigliCollection({
  definizioneId: () => props.definizioneId,
  stepId: () => props.stepId,
  kind: 'competenze',
  messages: {
    created: t('amministrazione.definizioni_workflow.ed_msg_figlio_creato'),
    saved: t('amministrazione.definizioni_workflow.ed_msg_figlio_salvato'),
    deleted: t('amministrazione.definizioni_workflow.ed_msg_figlio_eliminato'),
  },
  confirmDelete: (row) =>
    t('amministrazione.definizioni_workflow.ed_conferma_elimina_figlio', { nome: row.risorsa_umana_display }),
})
// I campi che il rifiuto dell'ultimo salvataggio di QUESTO tab nomina
// (`error.fields`): vengono dall'`execute` della collezione, che e' quello
// che chiama le API. ⛔ Non una prop della vista: la vista ha un altro
// `useApiHandler`, e la prop restava vuota (useEditableCollection).
const { campiErrati } = coll

const form = reactive({ unita_organizzativa_id: null, operatore: null, attivo: true })
// Un nome scritto e non scelto: il Salva manderebbe la risorsa di prima.
const operatoreInSospeso = ref(false)
watch(
  [() => coll.formMode.value, () => coll.rigaInModifica.value?.id],
  () => {
    operatoreInSospeso.value = false
    if (coll.formMode.value === 'create') {
      form.unita_organizzativa_id = null
      form.operatore = null
      form.attivo = true
    } else if (coll.formMode.value === 'edit') {
      const r = coll.rigaInModifica.value
      form.unita_organizzativa_id = r?.unita_organizzativa_id ?? null
      // La riga porta la risorsa col suo nome, non l'operatore.
      form.operatore = r?.risorsa_umana_id != null
        ? { risorsa_umana_id: r.risorsa_umana_id, denominazione: r.risorsa_umana_display }
        : null
      form.attivo = r?.attivo ?? true
    }
  },
)
const canSave = computed(() =>
  !!form.unita_organizzativa_id && !!form.operatore?.risorsa_umana_id && !operatoreInSospeso.value)
function onSave() {
  coll.save({
    unita_organizzativa_id: form.unita_organizzativa_id,
    risorsa_umana_id: form.operatore.risorsa_umana_id,
    attivo: form.attivo,
  })
}
</script>

<template>
  <CollectionEditorPanel
    :coll="coll"
    codice="pratiche.step_competenze"
    :store="store"
    :parent-id="{ definizioneId, stepId }"
    :can-save="canSave"
    @save="onSave"
  >
    <template #cell-attivo="{ data }">
      <!-- @click.stop: il clic sull'interruttore non apre la voce. -->
      <span @click.stop>
        <ToggleSwitch :model-value="data.attivo" :disabled="readonly" @update:model-value="coll.toggleAttivo(data)" />
      </span>
    </template>
    <template #form>
      <div class="form-field">
        <label>{{ t('amministrazione.definizioni_workflow.ed_col_unita') }} *</label>
        <LookupSelect v-model="form.unita_organizzativa_id" rel="config.unita_organizzative" :placeholder="t('amministrazione.definizioni_workflow.ed_ph_seleziona')" />
      </div>
      <div class="form-field">
        <label>{{ t('amministrazione.definizioni_workflow.ed_col_risorsa') }} *</label>
        <OperatoreLookup v-model="form.operatore" v-model:in-sospeso="operatoreInSospeso" con-risorsa-umana />
      </div>
      <div class="form-field form-field--toggle">
        <label>{{ t('amministrazione.definizioni_workflow.ed_col_attivo') }}</label>
        <ToggleSwitch v-model="form.attivo"
        :invalid="campiErrati.includes('attivo')" />
      </div>
    </template>
  </CollectionEditorPanel>
</template>
