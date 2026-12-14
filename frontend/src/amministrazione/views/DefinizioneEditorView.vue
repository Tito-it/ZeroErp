<script setup>
// Scopo: Editor/ispettore di una singola edizione di workflow versionata (Fase 3).
// FE-3.1 = SOLA LETTURA: header + banner drift, lista step, e per lo step
// selezionato i figli (canali/handler-eventi/competenze) + i prerequisiti;
// in coda gli archi a livello edizione (formule tempo / regole generazione).
// Consuma GET /pratiche/definizioni/<id>/ (anelli BE 1-2).
//
// La sola-lettura dell'editor è derivata: livello area (useReadonlyMode) OR
// stato ≠ BOZZA (solo le BOZZE per emittente sono strutturalmente editabili —
// vincolo enforce dal DB). Il provide(READONLY_KEY) propaga il gate ai futuri
// componenti di editing (FE-3.2+), rispettando la convenzione OR del composable.
import { computed, onActivated, provide, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
// ⭐ Dal 2026-12-14 (R-C2 di piano-migrazione-primevue-5) gli step e le sei
// sotto-collezioni sono LISTE CONFIGURABILI (liste 120-126): gli step sulla
// shell core `ListaConFormInline` con la selezione (il clic sceglie lo step
// che i tab dei figli seguono, anche in sola lettura; la modifica passa dal
// kebab), i figli su `CollectionEditorPanel`. Il dettaglio strutturale
// (`store.load`) resta per la testata, il drift e le opzioni degli step nei
// form degli archi. ⛔ Fino a quel giorno erano `DataTable` grezze sulle righe
// annidate del dettaglio, debito in `datatable.baseline.json`.
import Tag from 'primevue/tag'
import Message from 'primevue/message'
import Button from 'primevue/button'
import Tabs from 'primevue/tabs'
import TabList from 'primevue/tablist'
import Tab from 'primevue/tab'
import TabPanels from 'primevue/tabpanels'
import TabPanel from 'primevue/tabpanel'
import ListaConFormInline from '../../core/components/ListaConFormInline.vue'
import { useReadonlyMode, READONLY_KEY } from '../../core/composables/useReadonlyMode'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useConfirmAction } from '../../core/composables/useConfirmAction'
import { MANAGE_ICONS, READONLY_DOMAINS, STATO_DEFINIZIONE } from '../../core/constants'
import { updateStep, deleteStep, forkDefinizione } from '../api/definizioniWorkflow'
import { useDefinizioneEditorStore } from '../stores/definizioneEditor'
import { useDefinizioneStepListaStore } from '../stores/definizioneListeFiglie'
import DefinizioneStepForm from '../components/DefinizioneStepForm.vue'
import StepCanaliTab from '../components/StepCanaliTab.vue'
import StepHandlerEventiTab from '../components/StepHandlerEventiTab.vue'
import StepCompetenzeTab from '../components/StepCompetenzeTab.vue'
import StepPrerequisitiTab from '../components/StepPrerequisitiTab.vue'
import ArchiFormuleTab from '../components/ArchiFormuleTab.vue'
import ArchiRegoleTab from '../components/ArchiRegoleTab.vue'

const { t } = useI18n()
const route = useRoute()
const router = useRouter()
const store = useDefinizioneEditorStore()
// La lista degli step (lista 120): uno store per istanza della vista.
const stepStore = useDefinizioneStepListaStore()
// La shell della lista degli step: possiede il form dello step.
const listaStep = ref(null)
// ⚠️ Niente `campiErrati` da passare ai tab: ogni tab salva con l'`execute`
//    della sua collezione e legge i campi in errore da lì (useEditableCollection).
const { execute } = useApiHandler()
const { confirmAction } = useConfirmAction()

const defId = computed(() => Number(route.params.id))

// Readonly di area (LETTURA/BLOCCATO amm-software) + gate stato edizione.
const { isReadonly } = useReadonlyMode(READONLY_DOMAINS.AMM_SOFTWARE)
const editorReadonly = computed(
  () => isReadonly.value || store.definizione?.stato !== STATO_DEFINIZIONE.BOZZA,
)
// Sovrascrive il READONLY_KEY per i figli: l'OR con isReadonly (che a sua volta
// ingloba l'eventuale parent) preserva la propagazione da contesti superiori.
provide(READONLY_KEY, editorReadonly)

// Step selezionato (riga master); il dettaglio figli/prerequisiti lo segue.
const selectedStep = ref(null)
// Il padre delle liste: l'edizione CARICATA, non l'id della rotta. Lista ed
// emittente (`store.emittenteLista`) cambiano cosi' insieme: con l'id della
// rotta la lista leggerebbe la nuova edizione con l'emittente della vecchia.
const padreLista = computed(() => ({ definizioneId: store.definizione?.id ?? null }))

// La selezione segue la pagina degli step: nessuna scelta → il primo step;
// lo step scelto c'e' ancora → la sua riga fresca; altrimenti (e' su un'altra
// pagina) resta com'e'. Chi elimina lo step scelto azzera la scelta.
watch(() => stepStore.items, (righe) => {
  const id = selectedStep.value?.id
  if (id == null) {
    selectedStep.value = righe?.[0] ?? null
    return
  }
  const fresca = righe?.find((s) => s.id === id)
  if (fresca) selectedStep.value = fresca
})

const drift = computed(() => {
  const d = store.definizione?.drift
  return d && d.versioni_indietro > 0 ? d : null
})

function statoSeverity(stato) {
  if (stato === STATO_DEFINIZIONE.PUBBLICATA) return 'success'
  if (stato === STATO_DEFINIZIONE.BOZZA) return 'warn'
  return 'secondary'
}

function emittenteLabel(def) {
  return def?.emittente_fiscale_id
    ? def.emittente_display
    : t('amministrazione.definizioni_workflow.preset')
}

function tornaLista() {
  router.push({ name: 'amm-software-definizioni-workflow' })
}

// «Allinea al preset» (FE-3.5, strada A). Nessun BE nuovo: forka il preset
// CORRENTE (aggiornato) per questo emittente → nuova BOZZA copia-fresca; le
// personalizzazioni le ri-applica l'admin a mano confrontando con l'edizione
// attuale. Il ≤1-BOZZA-per-scope resta guard DB (errore parlante se già aperta).
const allineaLoading = ref(false)
function onAllinea() {
  const d = drift.value
  const emittenteId = store.definizione?.emittente_fiscale_id
  if (!d?.preset_corrente_id || !emittenteId) return
  confirmAction({
    header: t('amministrazione.definizioni_workflow.ed_allinea'),
    message: t('amministrazione.definizioni_workflow.ed_allinea_conferma', { corrente: d.versione_preset_corrente }),
    onAccept: async () => {
      allineaLoading.value = true
      try {
        const res = await execute(
          () => forkDefinizione(d.preset_corrente_id, emittenteId),
          { successMessage: t('amministrazione.definizioni_workflow.ed_msg_allinea_ok') },
        )
        const nuovoId = res?.definizione_id
        if (res !== null && nuovoId) {
          router.push({ name: 'amm-software-definizione-editor', params: { id: nuovoId } })
        }
      } finally {
        allineaLoading.value = false
      }
    },
  })
}

// Il giro delle liste: cambia quando l'editor ricarica l'edizione che QUESTA
// istanza mostra gia' (il rientro sotto KeepAlive), e rimonta liste e tab.
// ⛔ Il padre delle liste e' lo stesso, e una lista si rilegge solo quando il
//    padre cambia: senza il giro le righe restavano quelle di prima, e la
//    selezione, azzerata qui sotto, non tornava mai — i tab dei figli
//    sparivano. Su un'edizione nuova non serve: il padre cambia da se'.
const giroListe = ref(0)
let edizioneMostrata = null

async function loadDettaglio() {
  // La selezione riparte: il primo step lo sceglie la lista quando arriva.
  selectedStep.value = null
  if (!defId.value) return
  try {
    await store.load(defId.value)
    const id = store.definizione?.id ?? null
    if (id !== null && id === edizioneMostrata) giroListe.value += 1
    edizioneMostrata = id
  } catch {
    // lastError già valorizzato dallo store → banner in template.
  }
}

// --- Editing step (FE-3.2, anello BE 3). Solo con editor editabile. ---
// La macchina del form (null | 'create' | 'edit', e lo step in modifica) e'
// quella della shell della lista: un'altra edizione chiude il form.

// Ordine stabile per il riordino ▲▼ (la DataTable ordina per sequenza in view).
const stepsOrdinati = computed(() => [...store.steps].sort((a, b) => a.sequenza - b.sequenza))
const nextSequenza = computed(
  () => store.steps.reduce((m, s) => Math.max(m, s.sequenza ?? 0), 0) + 10,
)

// Modificare uno step lo seleziona anche nel dettaglio.
function onEditStep(step) {
  listaStep.value?.apriRiga(step)
  selectedStep.value = step
}

// Scopo: gli step sono cambiati: si rilegge la lista (la selezione la segue)
//        e il dettaglio, che da' le opzioni degli step ai form degli archi e
//        la prossima sequenza.
async function stepCambiati() {
  listaStep.value?.cambiata()
  await store.load(defId.value)
}

// Scopo: lo step e' stato scritto: la shell chiude il form e rilegge la
//        lista (`onSaved`); lo step scritto diventa quello scelto. La sua riga
//        viene dal dettaglio riletto (ha il codice per il titolo), e la lista,
//        quando arriva, la sostituisce con la sua.
async function onStepSaved(stepId, onSaved) {
  onSaved()
  await store.load(defId.value)
  selectedStep.value = stepStore.items.find((s) => s.id === stepId)
    ?? store.steps.find((s) => s.id === stepId)
    ?? selectedStep.value
}

function onDeleteStep(step) {
  confirmAction({
    header: t('confirm.delete_title'),
    message: t('amministrazione.definizioni_workflow.ed_conferma_elimina_step', { codice: step.codice }),
    onAccept: async () => {
      const res = await execute(() => deleteStep(defId.value, step.id), {
        successMessage: t('amministrazione.definizioni_workflow.ed_msg_step_eliminato'),
      })
      if (res === null) return
      if (listaStep.value?.rigaInModifica?.id === step.id) listaStep.value.chiudiForm()
      if (selectedStep.value?.id === step.id) selectedStep.value = null
      await stepCambiati()
    },
  })
}

// Riordino ▲▼ zero-dep: normalizza le sequenze a (i+1)*10 sull'ordine nuovo e
// PATCH solo gli step la cui sequenza cambia. Nessun UNIQUE su `sequenza` (solo
// su definizione_id+codice) → niente collisione durante lo swap. Le PATCH sono
// sequenziali: su fallimento parziale si ricarica comunque per riconciliare la UI
// con lo stato DB effettivo.
async function onMoveStep(step, dir) {
  const ordered = stepsOrdinati.value
  const idx = ordered.findIndex((s) => s.id === step.id)
  const swap = dir === 'up' ? idx - 1 : idx + 1
  if (swap < 0 || swap >= ordered.length) return
  const nuovo = [...ordered]
  ;[nuovo[idx], nuovo[swap]] = [nuovo[swap], nuovo[idx]]
  const changed = nuovo
    .map((s, i) => ({ id: s.id, seq: (i + 1) * 10, old: s.sequenza }))
    .filter((c) => c.seq !== c.old)
  if (!changed.length) return
  await execute(async () => {
    let last
    for (const c of changed) last = await updateStep(defId.value, c.id, { sequenza: c.seq })
    return last
  }, {})
  await stepCambiati()
}

function buildStepActions(step) {
  // In sola lettura nessuna azione: la shell toglie anche la colonna.
  if (editorReadonly.value) return []
  const ordered = stepsOrdinati.value
  const idx = ordered.findIndex((s) => s.id === step.id)
  return [
    { key: 'edit', label: t('common.edit'), icon: MANAGE_ICONS.EDIT, command: () => onEditStep(step) },
    {
      key: 'up',
      label: t('amministrazione.definizioni_workflow.ed_step_su'),
      icon: MANAGE_ICONS.COLLAPSE,
      disabled: idx <= 0,
      command: () => onMoveStep(step, 'up'),
    },
    {
      key: 'down',
      label: t('amministrazione.definizioni_workflow.ed_step_giu'),
      icon: MANAGE_ICONS.EXPAND,
      disabled: idx >= ordered.length - 1,
      command: () => onMoveStep(step, 'down'),
    },
    {
      key: 'delete',
      label: t('common.delete'),
      icon: MANAGE_ICONS.DELETE,
      severity: 'danger',
      command: () => onDeleteStep(step),
    },
  ]
}

// ⚠️ `onActivated` e non `onMounted`: la view vive sotto `<KeepAlive :max="10">`
//    (AppLayout), quindi al rientro `onMounted` non riscatta e a video resterebbe
//    l'elenco di prima. ⛔ Sostituisce, non si aggiunge: sotto KeepAlive al primo
//    montaggio scattano ENTRAMBI, quindi tenerli tutti e due farebbe due fetch.
onActivated(loadDettaglio)
watch(defId, loadDettaglio)
</script>

<template>
  <div class="app-page definizione-editor">
    <div class="app-page-toolbar">
      <div class="app-page-toolbar-start">
        <Button
          :label="t('amministrazione.definizioni_workflow.ed_torna_lista')"
          :icon="MANAGE_ICONS.BACK"
          text
          @click="tornaLista"
        />
      </div>
    </div>

    <Message v-if="store.lastError" severity="error" :closable="false">
      {{ t('amministrazione.definizioni_workflow.ed_caricamento_errore') }}
    </Message>

    <template v-if="store.definizione">
      <!-- Header edizione -->
      <div class="editor-header">
        <div class="editor-header__main">
          <span class="editor-header__title">
            {{ store.definizione.tipo_prestazione_descrizione }}
          </span>
          <Tag :value="store.definizione.stato" :severity="statoSeverity(store.definizione.stato)" />
        </div>
        <div class="editor-header__meta">
          <span>
            <strong>{{ t('amministrazione.definizioni_workflow.ed_lbl_emittente') }}:</strong>
            {{ emittenteLabel(store.definizione) }}
          </span>
          <span>
            <strong>{{ t('amministrazione.definizioni_workflow.ed_lbl_versione') }}:</strong>
            {{ store.definizione.versione }}
          </span>
        </div>
        <p v-if="store.definizione.descrizione" class="editor-header__descr">
          {{ store.definizione.descrizione }}
        </p>
      </div>

      <Message v-if="editorReadonly" severity="info" :closable="false" size="small">
        {{ t('amministrazione.definizioni_workflow.ed_readonly_hint') }}
      </Message>

      <Message v-if="drift" severity="warn" :closable="false">
        <div class="editor-drift">
          <span>
            {{ t('amministrazione.definizioni_workflow.ed_drift_banner', {
              n: drift.versioni_indietro,
              origine: store.definizione.versione_origine,
              corrente: drift.versione_preset_corrente,
            }) }}
          </span>
          <Button
            v-if="!isReadonly"
            :label="t('amministrazione.definizioni_workflow.ed_allinea')"
            :icon="MANAGE_ICONS.CLONE"
            size="small"
            severity="warn"
            :loading="allineaLoading"
            @click="onAllinea"
          />
        </div>
      </Message>

      <!-- Step del workflow (lista 120): il clic sceglie lo step, il kebab lo
           modifica; il form dello step sta sotto la lista (shell). -->
      <h2 class="editor-section-title">{{ t('amministrazione.definizioni_workflow.ed_sez_steps') }}</h2>
      <ListaConFormInline
        ref="listaStep"
        :key="giroListe"
        v-model:selezionata="selectedStep"
        codice="pratiche.definizione_step"
        :store="stepStore"
        :parent-id="padreLista"
        con-emittente
        :emittente-fiscale-id="store.emittenteLista"
        selezionabile
        :is-modificabile="!editorReadonly"
        :row-actions="buildStepActions"
        new-tooltip-key="amministrazione.definizioni_workflow.ed_nuovo_step"
        new-label-key="amministrazione.definizioni_workflow.ed_step_form_new"
        edit-label-key="amministrazione.definizioni_workflow.ed_step_form_modifica"
      >
        <template #form="{ riga, onSaved, onCancel }">
          <DefinizioneStepForm
            :definizione-id="defId"
            :step="riga"
            :next-sequenza="nextSequenza"
            @saved="(id) => onStepSaved(id, onSaved)"
            @cancel="onCancel"
          />
        </template>
      </ListaConFormInline>

      <!-- Dettaglio dello step selezionato -->
      <template v-if="selectedStep">
        <h2 class="editor-section-title">
          {{ t('amministrazione.definizioni_workflow.ed_step_dettaglio', { codice: selectedStep.codice }) }}
        </h2>
        <Tabs value="canali">
          <TabList>
            <Tab value="canali">{{ t('amministrazione.definizioni_workflow.ed_tab_canali') }}</Tab>
            <Tab value="handler">{{ t('amministrazione.definizioni_workflow.ed_tab_handler_eventi') }}</Tab>
            <Tab value="competenze">{{ t('amministrazione.definizioni_workflow.ed_tab_competenze') }}</Tab>
            <Tab value="prerequisiti">{{ t('amministrazione.definizioni_workflow.ed_tab_prerequisiti') }}</Tab>
          </TabList>
          <TabPanels>
            <!-- :key = giro + step selezionato → remount al cambio step (azzera il
                 form figlio eventualmente aperto: niente save mis-targeted sul nuovo
                 step) e al rientro sulla stessa edizione (`giroListe`). -->
            <TabPanel value="canali">
              <StepCanaliTab
                :key="`${giroListe}-${selectedStep.id}`"
                :definizione-id="store.definizione.id"
                :step-id="selectedStep.id"
              />
            </TabPanel>
            <TabPanel value="handler">
              <StepHandlerEventiTab
                :key="`${giroListe}-${selectedStep.id}`"
                :definizione-id="store.definizione.id"
                :step-id="selectedStep.id"
              />
            </TabPanel>
            <TabPanel value="competenze">
              <StepCompetenzeTab
                :key="`${giroListe}-${selectedStep.id}`"
                :definizione-id="store.definizione.id"
                :step-id="selectedStep.id"
              />
            </TabPanel>
            <TabPanel value="prerequisiti">
              <StepPrerequisitiTab
                :key="`${giroListe}-${selectedStep.id}`"
                :definizione-id="store.definizione.id"
                :step-id="selectedStep.id"
                :steps="store.steps"
              />
            </TabPanel>
          </TabPanels>
        </Tabs>
      </template>
      <Message v-else severity="secondary" :closable="false" size="small">
        {{ t('amministrazione.definizioni_workflow.ed_step_seleziona') }}
      </Message>

      <!-- Archi a livello edizione -->
      <h2 class="editor-section-title">{{ t('amministrazione.definizioni_workflow.ed_sez_archi') }}</h2>
      <Tabs value="formule">
        <TabList>
          <Tab value="formule">{{ t('amministrazione.definizioni_workflow.ed_tab_formule_tempo') }}</Tab>
          <Tab value="regole">{{ t('amministrazione.definizioni_workflow.ed_tab_regole_generazione') }}</Tab>
        </TabList>
        <TabPanels>
          <TabPanel value="formule">
            <ArchiFormuleTab
              :key="giroListe"
              :definizione-id="store.definizione.id"
              :steps="store.steps"
            />
          </TabPanel>
          <TabPanel value="regole">
            <ArchiRegoleTab
              :key="giroListe"
              :definizione-id="store.definizione.id"
              :steps="store.steps"
            />
          </TabPanel>
        </TabPanels>
      </Tabs>
    </template>
  </div>
</template>

<style scoped>
.definizione-editor {
  overflow-y: auto;
}

.editor-header {
  margin-bottom: 0.75rem;
}

.editor-header__main {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  margin-bottom: 0.35rem;
}

.editor-header__title {
  font-size: var(--app-font-size-lg);
  font-weight: 600;
}

.editor-header__meta {
  display: flex;
  flex-wrap: wrap;
  gap: 1.25rem;
  color: var(--app-text-muted);
  font-size: var(--app-font-size-sm);
}

.editor-header__descr {
  margin: 0.35rem 0 0;
  color: var(--app-text-muted);
}

.editor-section-title {
  font-size: var(--app-font-size-base);
  font-weight: 600;
  margin: 0.5rem 0 0.5rem;
}

.editor-drift {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 1rem;
  width: 100%;
  flex-wrap: wrap;
}
</style>
