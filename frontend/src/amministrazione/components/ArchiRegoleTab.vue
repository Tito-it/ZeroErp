<script setup>
// Regole-generazione (arco livello edizione) — FE-3.4, anello BE 5. Alla
// transizione di uno step origine a COMPLETATO, genera/propone una pratica di un
// tipo destinazione (eventualmente su uno step dest). Il dest può essere
// cross-edizione: il tipo è obbligatorio, lo step dest è opzionale e scelto fra
// gli step dell'edizione corrente (il targeting cross-edizione per step non è
// esposto in questa UI — un valore esistente si preserva se non lo si tocca).
import { computed, reactive, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import Select from 'primevue/select'
import InputText from 'primevue/inputtext'
import ToggleSwitch from 'primevue/toggleswitch'
import LookupSelect from '../../core/components/LookupSelect.vue'
import { useInjectReadonly } from '../../core/composables/useReadonlyMode'
import { ESITO_REGOLA } from '../../core/constants'
import { useArchiCollection } from '../composables/useArchiCollection'
import { useStepOptions } from '../composables/useStepOptions'
import { useDefinizioneRegoleGenerazioneListaStore } from '../stores/definizioneListeFiglie'
import CollectionEditorPanel from './CollectionEditorPanel.vue'

const props = defineProps({
  definizioneId: { type: Number, required: true },
  steps: { type: Array, default: () => [] },
})

const { t } = useI18n()
const readonly = useInjectReadonly()
// La lista configurabile del tab (R-C2): uno store per istanza.
const store = useDefinizioneRegoleGenerazioneListaStore()
const { stepOptions } = useStepOptions(() => props.steps)

const coll = useArchiCollection({
  definizioneId: () => props.definizioneId,
  kind: 'regole-generazione',
  messages: {
    created: t('amministrazione.definizioni_workflow.ed_msg_figlio_creato'),
    saved: t('amministrazione.definizioni_workflow.ed_msg_figlio_salvato'),
    deleted: t('amministrazione.definizioni_workflow.ed_msg_figlio_eliminato'),
  },
  confirmDelete: (row) =>
    t('amministrazione.definizioni_workflow.ed_conferma_elimina_figlio', {
      nome: `${row.template_flusso_origine_codice} → ${row.tipo_prestazione_dest_descrizione}`,
    }),
})
// I campi che il rifiuto dell'ultimo salvataggio di QUESTO tab nomina
// (`error.fields`): vengono dall'`execute` della collezione, che e' quello
// che chiama le API. ⛔ Non una prop della vista: la vista ha un altro
// `useApiHandler`, e la prop restava vuota (useEditableCollection).
const { campiErrati } = coll


const esitoOptions = computed(() =>
  ESITO_REGOLA.map((v) => ({ value: v, label: t(`amministrazione.definizioni_workflow.ed_esito_regola_${v}`) })),
)
function esitoLabel(v) {
  return v ? t(`amministrazione.definizioni_workflow.ed_esito_regola_${v}`) : t('amministrazione.definizioni_workflow.ed_prereq_qualsiasi_esito')
}

const form = reactive({
  template_flusso_origine_id: null,
  tipo_prestazione_dest_id: null,
  template_flusso_dest_id: null,
  esito_richiesto: null,
  auto: false,
  attivo: true,
  descrizione: '',
})
watch(
  [() => coll.formMode.value, () => coll.rigaInModifica.value?.id],
  () => {
    if (coll.formMode.value === 'create') {
      Object.assign(form, {
        template_flusso_origine_id: null,
        tipo_prestazione_dest_id: null,
        template_flusso_dest_id: null,
        esito_richiesto: null,
        auto: false,
        attivo: true,
        descrizione: '',
      })
    } else if (coll.formMode.value === 'edit') {
      const r = coll.rigaInModifica.value
      Object.assign(form, {
        template_flusso_origine_id: r?.template_flusso_origine_id ?? null,
        tipo_prestazione_dest_id: r?.tipo_prestazione_dest_id ?? null,
        template_flusso_dest_id: r?.template_flusso_dest_id ?? null,
        esito_richiesto: r?.esito_richiesto ?? null,
        auto: r?.auto ?? false,
        attivo: r?.attivo ?? true,
        descrizione: r?.descrizione ?? '',
      })
    }
  },
)
const canSave = computed(
  () => !!form.template_flusso_origine_id && !!form.tipo_prestazione_dest_id,
)
function onSave() {
  coll.save({
    template_flusso_origine_id: form.template_flusso_origine_id,
    tipo_prestazione_dest_id: form.tipo_prestazione_dest_id,
    template_flusso_dest_id: form.template_flusso_dest_id || null,
    esito_richiesto: form.esito_richiesto || null,
    auto: form.auto,
    attivo: form.attivo,
    descrizione: form.descrizione?.trim() || null,
  })
}
</script>

<template>
  <CollectionEditorPanel
    :coll="coll"
    codice="pratiche.definizione_regole_generazione"
    :store="store"
    :parent-id="{ definizioneId }"
    :can-save="canSave"
    @save="onSave"
  >
    <template #cell-esito_richiesto="{ data }">{{ esitoLabel(data.esito_richiesto) }}</template>
    <template #cell-attivo="{ data }">
      <!-- @click.stop: il clic sull'interruttore non apre la voce. -->
      <span @click.stop>
        <ToggleSwitch :model-value="data.attivo" :disabled="readonly" @update:model-value="coll.toggleAttivo(data)" />
      </span>
    </template>
    <template #form>
      <div class="form-field">
        <label>{{ t('amministrazione.definizioni_workflow.ed_col_origine') }} *</label>
        <Select v-model="form.template_flusso_origine_id" :options="stepOptions" option-label="label" option-value="value" filter :placeholder="t('amministrazione.definizioni_workflow.ed_ph_seleziona')" />
      </div>
      <div class="form-field">
        <label>{{ t('amministrazione.definizioni_workflow.ed_col_tipo_dest') }} *</label>
        <LookupSelect v-model="form.tipo_prestazione_dest_id" rel="pratiche.tipi_prestazione" :placeholder="t('amministrazione.definizioni_workflow.ed_ph_seleziona')" />
      </div>
      <div class="form-field">
        <label>{{ t('amministrazione.definizioni_workflow.ed_col_dest') }}</label>
        <Select v-model="form.template_flusso_dest_id" :options="stepOptions" option-label="label" option-value="value" filter show-clear :placeholder="t('amministrazione.definizioni_workflow.ed_ph_seleziona')" />
      </div>
      <div class="form-field">
        <label>{{ t('amministrazione.definizioni_workflow.ed_col_esito_richiesto') }}</label>
        <Select v-model="form.esito_richiesto" :options="esitoOptions" option-label="label" option-value="value" show-clear :invalid="campiErrati.includes('esito_richiesto')" :placeholder="t('amministrazione.definizioni_workflow.ed_prereq_qualsiasi_esito')" />
      </div>
      <div class="form-field form-field--wide">
        <label>{{ t('amministrazione.definizioni_workflow.ed_col_descrizione') }}</label>
        <InputText v-model="form.descrizione"
        :invalid="campiErrati.includes('descrizione')" />
      </div>
      <div class="form-field form-field--toggle">
        <label>{{ t('amministrazione.definizioni_workflow.ed_col_auto') }}</label>
        <ToggleSwitch v-model="form.auto" />
      </div>
      <div class="form-field form-field--toggle">
        <label>{{ t('amministrazione.definizioni_workflow.ed_col_attivo') }}</label>
        <ToggleSwitch v-model="form.attivo"
        :invalid="campiErrati.includes('attivo')" />
      </div>
    </template>
  </CollectionEditorPanel>
</template>
