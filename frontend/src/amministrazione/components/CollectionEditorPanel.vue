<script setup>
// Shell delle sotto-liste editabili inline dell'editor definizioni (figli dello
// step + archi). Estratta nel controllo qualità Fase 3 (regola del 2): una sede
// sola per i sei tab.
//
// ⭐ DAL 2026-12-14 (R-C2 di piano-migrazione-primevue-5, ok Tid) la tabella
// e' la LISTA CONFIGURABILE: il pannello monta la shell core
// `ListaConFormInline` (lista a catalogo + ricerca + «Nuovo» + form sotto) col
// codice di lista del tab (121-126), e le collega la macchina CRUD del tab
// (`coll`, `useEditableCollection`): la shell possiede il form, la collezione i
// verbi del dominio. ⛔ Fino a quel giorno era una `DataTable` grezza sulle
// righe annidate del dettaglio, registrata come debito in
// `datatable.baseline.json`.
//
// Uso:
//   <CollectionEditorPanel :coll="coll" codice="pratiche.step_canali"
//     :store="store" :parent-id="{ definizioneId, stepId }" :can-save="canSave" @save="onSave">
//     <template #cell-attivo="{ data }"> … </template>
//     <template #form> <div class="form-field"> … </div> </template>
//   </CollectionEditorPanel>
//
// ⭐ L'emittente della lista e' quello dell'edizione aperta nell'editor (lo
//    store dell'editor: `emittenteLista`, `PADRE_SENZA_EMITTENTE` per il
//    preset). Il pannello vive solo dentro l'editor.
import { ref } from 'vue'
import { useI18n } from 'vue-i18n'
import Button from 'primevue/button'
import ListaConFormInline from '../../core/components/ListaConFormInline.vue'
import { useInjectReadonly } from '../../core/composables/useReadonlyMode'
import { useDefinizioneEditorStore } from '../stores/definizioneEditor'

const SLOT_PROPRI = ['form']

const props = defineProps({
  // Istanza di useEditableCollection (save/remove/toggleAttivo/buildRowActions).
  coll: { type: Object, required: true },
  // La lista a catalogo (`pratiche.step_canali`, …).
  codice: { type: String, required: true },
  // Lo store-lista per istanza (`definizioneListeFiglie`).
  store: { type: Object, required: true },
  // Il padre nel path: `{ definizioneId }` o `{ definizioneId, stepId }`.
  parentId: { type: Object, required: true },
  canSave: { type: Boolean, default: true },
})
defineEmits(['save'])

const { t } = useI18n()
const readonly = useInjectReadonly()
const editor = useDefinizioneEditorStore()

const listaRef = ref(null)
// La collezione legge form e verbi dalla shell (vedi `useEditableCollection`).
props.coll.collega(() => listaRef.value)

// In sola lettura nessuna azione: la shell toglie anche la colonna.
function azioniRiga(riga) {
  return readonly.value ? [] : props.coll.buildRowActions(riga)
}

// ⛔ Una funzione e non una `computed`: l'oggetto degli slot non e' reattivo.
function slotInoltrati(slots) {
  return Object.keys(slots).filter((n) => !SLOT_PROPRI.includes(n))
}
</script>

<template>
  <ListaConFormInline
    ref="listaRef"
    :codice="codice"
    :store="store"
    :parent-id="parentId"
    con-emittente
    :emittente-fiscale-id="editor.emittenteLista"
    :is-modificabile="!readonly"
    :row-actions="azioniRiga"
    new-tooltip-key="amministrazione.definizioni_workflow.ed_aggiungi"
    new-label-key="amministrazione.definizioni_workflow.ed_voce_nuova"
    edit-label-key="amministrazione.definizioni_workflow.ed_voce_modifica"
  >
    <template v-for="nome in slotInoltrati($slots)" #[nome]="scope" :key="nome">
      <slot :name="nome" v-bind="scope ?? {}" />
    </template>
    <template #form>
      <div class="coll-form">
        <slot name="form" />
        <div class="coll-form__actions">
          <Button :label="t('common.cancel')" severity="secondary" text @click="coll.chiudiForm()" />
          <Button :label="t('common.save')" :disabled="!canSave" :loading="coll.saving.value" @click="$emit('save')" />
        </div>
      </div>
    </template>
  </ListaConFormInline>
</template>

<style scoped>
.coll-form {
  display: flex;
  flex-wrap: wrap;
  align-items: flex-end;
  gap: 0.75rem 1rem;
}
.coll-form :deep(.form-field) {
  min-width: 200px;
}
.coll-form :deep(.form-field--num) {
  min-width: 130px;
}
.coll-form :deep(.form-field--wide) {
  min-width: 240px;
  flex: 1;
}
.coll-form :deep(.form-field--full) {
  flex-basis: 100%;
}
.coll-form :deep(.form-field--toggle) {
  min-width: auto;
}
.coll-form__actions {
  display: flex;
  gap: 0.5rem;
  margin-left: auto;
}
</style>
