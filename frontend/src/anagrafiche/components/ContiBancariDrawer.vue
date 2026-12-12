<script setup>
// Scopo: Drawer dedicato per gestione conti bancari di un soggetto (o ruolo).
// Riutilizzabile da: SoggettoDrawer (edit), futuro RuoloDrawer.
// Lista conti esistenti (click per modifica) + aggiungi nuovo.
// Context 'soggetto' o 'ruolo' determina API chiamate.
// ⭐ Il ritiro del conto (brief-db-ritiro-conto-bancario): la card dice se il
//    conto e' ritirato o ha un ritiro programmato, e il pulsante «Ritiro del
//    conto» apre `RitiroContoBancarioDialog`, che scrive il conto del registro
//    e non il legame. «Ritirato oggi» lo dice il DB (`conto_ritirato`).

import { computed, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import { useReadonlyMode } from '../../core/composables/useReadonlyMode'
import { useContoBancarioForm } from '../composables/useContoBancarioForm'
import { useConfirmAction } from '../../core/composables/useConfirmAction'
import { useSoggettoRuoloCollection } from '../composables/useSoggettoRuoloCollection'
import {
  listSoggettoContiBancari, createSoggettoContoBancario,
  updateSoggettoContoBancario, deleteSoggettoContoBancario,
  listRuoloContiBancari, createRuoloContoBancario,
  updateRuoloContoBancario, deleteRuoloContoBancario
} from '../api/anagrafiche'
import { displayDate } from '../../core/utils/date'
import { DRAWER_WIDTH, MANAGE_ICONS, READONLY_DOMAINS, READONLY_MODELS, RECAPITO_ICONS, STATUS_ICONS } from '../../core/constants'
import ContoBancarioForm from './ContoBancarioForm.vue'
import RitiroContoBancarioDialog from './RitiroContoBancarioDialog.vue'
import AppDrawer from '../../core/components/AppDrawer.vue'
import PredefinitoSegno from '../../core/components/PredefinitoSegno.vue'
import FormFooter from '../../core/components/FormFooter.vue'
import AccessoBloccatoPanel from '../../core/components/AccessoBloccatoPanel.vue'
import PageActionsBar from '../../core/components/PageActionsBar.vue'
import Button from 'primevue/button'
import Tag from 'primevue/tag'

const { t } = useI18n()
// Drawer autonomo: dichiara scope oggetto per reagire all'override
// `anagrafiche.conto_bancario` indipendentemente dal parent.
// L'OR interno di useReadonlyMode garantisce comunque rispetto dello stato
// readonly ereditato (se parent e' readonly, anche il drawer lo resta).
// ⚠️ `isBlocked` viene da qui e non da `useInjectBlocked()`: un `inject` legge
//    il provider del PADRE, mai il proprio, e direbbe il blocco della pagina.
const { isReadonly, isBlocked } = useReadonlyMode(READONLY_DOMAINS.ANAGRAFICHE, READONLY_MODELS.CONTO_BANCARIO)
const conto = useContoBancarioForm()
const { confirmDelete } = useConfirmAction()

// Context 'soggetto' (default) o 'ruolo': determina quale set di API usare.
// Per 'soggetto': ownerId = soggetto UUID. Per 'ruolo': ownerId = soggetto_ruolo_id (int).
const props = defineProps({
  visible: { type: Boolean, default: false },
  ownerId: { type: [String, Number], default: null },
  ownerName: { type: String, default: '' },
  context: { type: String, default: 'soggetto' },
  istanzaUtilityId: { type: Number, default: null },
})

const emit = defineEmits(['update:visible', 'saved'])

// Backbone master-detail soggetto/ruolo (B4, regola del 2): stato form +
// load con split fonte + handler start/save/delete. La card list, il form,
// readonly/blocked e la toolbar PageActionsBar restano nel drawer. Conti:
// delete con conferma su IBAN mascherato; nessun side-effect allo start.
const {
  list: contiList,
  listLoading,
  saving,
  formMode,
  ancoraForm,
  formErrors,
  campiErrati,
  loadList: loadConti,
  startNew: onStartNew,
  startEdit: onStartEdit,
  saveForm: onSaveForm,
  deleteItem: onDelete,
  modificato: modificatoInline,
  annullaForm,
  chiudiConConferma,
} = useSoggettoRuoloCollection({
  // Con il conto BLOCCATO la lista non si chiede: sarebbe un 403.
  visible: () => props.visible && !isBlocked.value,
  context: () => props.context,
  ownerId: () => props.ownerId,
  istanzaUtilityId: () => props.istanzaUtilityId,
  apiMap: {
    soggetto: { list: listSoggettoContiBancari, create: createSoggettoContoBancario,
                update: updateSoggettoContoBancario, remove: deleteSoggettoContoBancario },
    ruolo: { list: listRuoloContiBancari, create: createRuoloContoBancario,
             update: updateRuoloContoBancario, remove: deleteRuoloContoBancario },
  },
  splitKeys: { propri: 'conti_ruolo', ereditati: 'conti_ereditati' },
  flatSort: (a, b) => (a.uso || '').localeCompare(b.uso || ''),
  resetForm: () => conto.reset(props.ownerName),
  validateForm: () => conto.validate(),
  populateForm: (item) => conto.populate(item),
  buildCreatePayload: () => conto.toCreatePayload(),
  buildUpdatePayload: () => conto.toUpdatePayload(),
  // confirmDelete signature: (itemName, onAccept). Passare un oggetto
  // {message, accept} fa cadere il dialog (onAccept undefined): il pulsante
  // di conferma non triggera la delete (bug latente storico).
  confirmDelete: (item, doDelete) => {
    const itemName = `${item.uso} — ${maskIban(item.iban)}`
    confirmDelete(itemName, doDelete)
  },
  messages: {
    created: t('anagrafiche.conti_bancari.conto_creato'),
    saved: t('anagrafiche.conti_bancari.conto_salvato'),
    deleted: t('anagrafiche.conti_bancari.conto_eliminato'),
  },
  onSaved: () => emit('saved'),
  // Modifiche non salvate: il form del conto piu' il conto del registro
  // scelto dall'autocomplete (il Salva lo manda come conto_bancario_id).
  formDaConfrontare: () => ({ ...conto.form, conto_bancario_id: conto.contoRegistroId.value }),
})

const pageActions = computed(() => [
  {
    key: 'reload',
    kind: 'utility',
    label: t('common.reload_list'),
    icon: MANAGE_ICONS.RELOAD,
    command: loadConti,
  },
  {
    key: 'new',
    kind: 'primary',
    label: t('common.new'),
    tooltip: t('anagrafiche.conti_bancari.aggiungi_conto'),
    icon: MANAGE_ICONS.ADD,
    command: onStartNew,
  },
])

// Scopo: Maschera IBAN per visualizzazione card (primi 4 + ultimi 4).
function maskIban(iban) {
  if (!iban || iban.length <= 8) return iban || ''
  return iban.substring(0, 4) + '****' + iban.substring(iban.length - 4)
}

// Il ritiro del conto: la riga su cui si apre il dialog.
const ritiroVisibile = ref(false)
const ritiroConto = ref(null)

// Scopo: apre il dialog del ritiro sul conto della card.
function onRitiro(c) {
  ritiroConto.value = c
  ritiroVisibile.value = true
}

// Scopo: il ritiro cambia il conto, e con lui la lista (anche le card di
//        altri usi dello stesso IBAN): si rilegge, e il padre lo sa.
function onRitiroSalvato() {
  loadConti()
  emit('saved')
}

// Scopo: Severity tag per tipo uso.
function usoSeverity(uso) {
  const map = { INCASSO: 'success', PAGAMENTO: 'info', RIMBORSO: 'warn', GENERICO: 'secondary' }
  return map[uso] || 'secondary'
}

</script>

<template>
  <!-- Il chrome e' di AppDrawer dal 2026-10-03
       (work-done/analisi-fe-chrome-drawer.md). -->
  <AppDrawer
    :visible="visible"
    :title="t('anagrafiche.conti_bancari.titolo')"
    :icon="MANAGE_ICONS.CONTI_BANCARI"
    :action="formMode === 'create' ? t('common.new') : t('common.edit')"
    :width="DRAWER_WIDTH.STANDARD"
    :modificato="modificatoInline"
    :conferma-uscita="chiudiConConferma"
    :footer="formMode ? 'nessuno' : 'chiudi'"
    @update:visible="(v) => emit('update:visible', v)"
  >
    <!-- Livello oggetto BLOCCATO: pannello sostitutivo (safety net se
         l'utente raggiunge il drawer bypassando l'azione di riga). -->
    <AccessoBloccatoPanel v-if="isBlocked" />
    <template v-else>
      <!-- Loading -->
      <div v-if="listLoading" class="app-loading">
        <i :class="STATUS_ICONS.CARICAMENTO" />
      </div>

      <!-- Toolbar standard sub-drawer: reload + nuovo (allineato a
           ContrattoRigheDrawer / ArticoloBomDrawer). Visibile sempre
           quando non in form mode, anche con lista vuota: il pulsante
           "Nuovo" deve essere immediatamente raggiungibile. -->
      <div v-if="!listLoading && !formMode && !isReadonly" class="app-page-toolbar">
        <PageActionsBar :actions="pageActions" />
      </div>

      <!-- Lista conti esistenti -->
      <template v-if="!listLoading">
        <div v-if="contiList.length === 0 && !formMode" class="app-empty-state">
          <i :class="MANAGE_ICONS.CONTI_BANCARI" />
          <p>{{ t('anagrafiche.conti_bancari.nessun_conto') }}</p>
        </div>

        <div v-else-if="contiList.length > 0" class="conti-list">
          <div v-for="c in contiList" :key="c.id"
            class="conto-card" :class="{ 'conto-card-soggetto': c.fonte === 'soggetto', 'conto-card-ruolo': c.fonte === 'ruolo' || c.fonte === 'istanza' }">
            <div class="conto-card-content">
              <div class="conto-card-header">
                <Tag v-if="c.fonte" :value="c.fonte === 'soggetto' ? t('common.soggetto') : (c.fonte === 'istanza' && c.utility_codice ? c.utility_codice : t('common.ruolo'))"
                  :severity="c.fonte === 'soggetto' ? 'secondary' : 'info'" />
                <Tag :value="c.uso" :severity="usoSeverity(c.uso)" />
                <Tag v-if="c.bloccato" :value="t('anagrafiche.conti_bancari.bloccato')" severity="danger" />
                <Tag v-if="c.verificato && !c.bloccato" :value="t('anagrafiche.conti_bancari.verificato')" severity="info" />
                <!-- Ritirato oggi (lo dice il DB), o ritiro programmato. -->
                <Tag v-if="c.conto_ritirato"
                  :value="t('anagrafiche.conti_bancari.tag_ritirato_dal', { data: displayDate(c.conto_obsoleto_dal) })"
                  severity="warn" />
                <Tag v-else-if="c.conto_obsoleto_dal"
                  :value="t('anagrafiche.conti_bancari.tag_ritiro_programmato', { data: displayDate(c.conto_obsoleto_dal) })"
                  severity="secondary" />
              </div>
              <div class="app-mono conto-card-iban">
                <PredefinitoSegno :value="c.predefinito" />
                {{ c.iban }}
              </div>
              <div class="conto-card-detail">
                <span v-if="c.bic_swift"><i :class="RECAPITO_ICONS.BIC" /> {{ c.bic_swift }}</span>
                <span v-if="c.filiale_nome"><i :class="RECAPITO_ICONS.FILIALE" /> {{ c.filiale_nome }}</span>
              </div>
            </div>
            <div v-if="!formMode && !isReadonly && c.fonte !== 'soggetto'" class="conto-card-actions">
              <Button :icon="MANAGE_ICONS.EDIT" text rounded size="small"
                class="app-action-btn" :title="t('common.edit')" @click="onStartEdit(c)" />
              <Button :icon="MANAGE_ICONS.CLOSE_DATE" text rounded size="small"
                class="app-action-btn" :title="t('anagrafiche.conti_bancari.ritiro_titolo')"
                @click="onRitiro(c)" />
              <Button :icon="MANAGE_ICONS.DELETE" text rounded size="small"
                class="app-delete-btn" :title="t('common.delete')" @click="onDelete(c)" />
            </div>
          </div>
        </div>

      </template>

      <!-- Form (aggiungi o modifica) -->
      <template v-if="formMode">
        <div :ref="ancoraForm" class="app-drawer-section">
          <h4>{{ formMode === 'edit' ? t('anagrafiche.conti_bancari.modifica_conto') : t('anagrafiche.conti_bancari.nuovo_conto') }}</h4>
        </div>
        <ContoBancarioForm
          :form="conto.form"
          :usi-disponibili="conto.usiDisponibili"
          :errors="[...formErrors, ...campiErrati]"
          :disabled="false"
          :fermo="conto.fermo"
          :registro-fermo="formMode === 'edit'"
          @iban-select="conto.onIbanSelect"
          @iban-clear="conto.onIbanClear"
          @branch-select="conto.onBranchSelect"
        />

        <FormFooter
          :loading="saving"
          :disabled="!conto.form.iban?.trim()"
          @save="onSaveForm"
          @cancel="annullaForm"
        />
      </template>
    </template>

    <RitiroContoBancarioDialog
      v-model:visible="ritiroVisibile"
      :conto="ritiroConto"
      @saved="onRitiroSalvato"
    />
  </AppDrawer>
</template>

<style scoped>
.conti-list {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.conto-card {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  border: 1px solid var(--app-border-color);
  border-radius: var(--app-border-radius-sm);
  padding: 0.5rem 0.75rem;
}

.conto-card-soggetto {
  border-color: var(--app-fonte-soggetto-color);
  opacity: 0.5;
}
.conto-card-ruolo {
  border-color: var(--app-fonte-ruolo-color);
}

.conto-card-content {
  flex: 1;
  min-width: 0;
}

.conto-card-header {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  margin-bottom: 0.25rem;
}

.conto-card-iban {
  font-size: 0.85rem;
  font-weight: 600;
  color: var(--app-text-color);
  margin-bottom: 0.15rem;
}

.conto-card-detail {
  display: flex;
  flex-wrap: wrap;
  gap: 0.75rem;
  font-size: 0.8rem;
  color: var(--app-text-muted);
}

.conto-card-detail i {
  font-size: 0.75rem;
  margin-right: 0.15rem;
}

.conto-card-actions {
  display: flex;
  gap: 0.25rem;
  flex-shrink: 0;
}
</style>
