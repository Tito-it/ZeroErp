<script setup>
// Sotto-lista CANALI di uno step (FE-3.3). Attach/detach + toggle attivo.
// Scaffold (toolbar/tabella/azioni/form) nello shell CollectionEditorPanel;
// macchina CRUD nel composable; qui solo colonne + campo canale_id.
import { computed, reactive, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import ToggleSwitch from 'primevue/toggleswitch'
import LookupSelect from '../../core/components/LookupSelect.vue'
import { useInjectReadonly } from '../../core/composables/useReadonlyMode'
import { useStepFigliCollection } from '../composables/useStepFigliCollection'
import { useStepCanaliListaStore } from '../stores/definizioneListeFiglie'
import CollectionEditorPanel from './CollectionEditorPanel.vue'

const props = defineProps({
  definizioneId: { type: Number, required: true },
  stepId: { type: Number, required: true },
})

const { t } = useI18n()
const readonly = useInjectReadonly()
// La lista configurabile del tab (R-C2): uno store per istanza.
const store = useStepCanaliListaStore()

const coll = useStepFigliCollection({
  definizioneId: () => props.definizioneId,
  stepId: () => props.stepId,
  kind: 'canali',
  messages: {
    created: t('amministrazione.definizioni_workflow.ed_msg_figlio_creato'),
    saved: t('amministrazione.definizioni_workflow.ed_msg_figlio_salvato'),
    deleted: t('amministrazione.definizioni_workflow.ed_msg_figlio_eliminato'),
  },
  confirmDelete: (row) =>
    t('amministrazione.definizioni_workflow.ed_conferma_elimina_figlio', { nome: row.canale_codice }),
})
// I campi che il rifiuto dell'ultimo salvataggio di QUESTO tab nomina
// (`error.fields`): vengono dall'`execute` della collezione, che e' quello
// che chiama le API. ⛔ Non una prop della vista: la vista ha un altro
// `useApiHandler`, e la prop restava vuota (useEditableCollection).
const { campiErrati } = coll

const form = reactive({ canale_id: null, attivo: true })
// Ri-popola il form su qualsiasi apertura/cambio riga (anche edit→edit su una
// riga diversa: rigaInModifica.id cambia pur restando in 'edit').
watch(
  [() => coll.formMode.value, () => coll.rigaInModifica.value?.id],
  () => {
    if (coll.formMode.value === 'create') {
      form.canale_id = null
      form.attivo = true
    } else if (coll.formMode.value === 'edit') {
      form.canale_id = coll.rigaInModifica.value?.canale_id ?? null
      form.attivo = coll.rigaInModifica.value?.attivo ?? true
    }
  },
)
const canSave = computed(() => !!form.canale_id)
function onSave() {
  coll.save({ canale_id: form.canale_id, attivo: form.attivo })
}
</script>

<template>
  <CollectionEditorPanel
    :coll="coll"
    codice="pratiche.step_canali"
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
        <label>{{ t('amministrazione.definizioni_workflow.ed_col_canale') }} *</label>
        <LookupSelect v-model="form.canale_id" rel="config.canali_pratiche" :placeholder="t('amministrazione.definizioni_workflow.ed_ph_seleziona')" show-code />
      </div>
      <div class="form-field form-field--toggle">
        <label>{{ t('amministrazione.definizioni_workflow.ed_col_attivo') }}</label>
        <ToggleSwitch v-model="form.attivo"
        :invalid="campiErrati.includes('attivo')" />
      </div>
    </template>
  </CollectionEditorPanel>
</template>
