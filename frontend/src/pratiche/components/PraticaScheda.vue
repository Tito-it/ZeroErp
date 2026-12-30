<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: LA SCHEDA DI UNA PRATICA — testata, azioni di stato, assegnazione e le
//        schede Dati, Flussi, Note, Allegati, Sospensioni, Giornale. Estratta da
//        `PraticaDrawer` il 2026-12-30 (regola del 2, ok Tid; brief-fe-pratica-
//        revisione-visualizzazione §2.5): la pratica si mostra nel drawer e
//        nella pagina delle pratiche.
//
// ⭐ Il DETTAGLIO lo legge chi la ospita, e lo passa in `pratica`: la scheda non
//    fa la sua lettura. Quando serve rileggerlo emette `ricarica`.
// ⭐ Il SALVA e' dell'ospite (footer del drawer, o altro): la scheda espone
//    `salva()` e cio' che serve a disegnarlo (`modificabile`, `loading`,
//    `modificato`, `chiudiConConferma`, `terminale`).
//
// Uso:
//   const scheda = ref(null)
//   <PraticaScheda v-if="dettaglio" ref="scheda" :pratica="dettaglio"
//     @ricarica="rileggi" @saved="…" />
//   Salva → scheda.value.salva()
//
// NELLA PAGINA (`PraticheDashboard`, 2026-12-30), dove il footer non c'e':
//   · slot `#lavoro` → una scheda «Lavoro» in testa, quella che si apre;
//   · `con-salva`    → Annulla/Salva in fondo alla scheda Dati;
//   · slot `#uscita` → il comando che chiude, accanto allo stato.
import { ref, watch, computed, provide, useSlots } from 'vue'
import { useI18n } from 'vue-i18n'
import { usePraticheStore } from '../stores/pratiche'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useDrawerFormPreserve } from '../../core/composables/useDrawerFormPreserve'
import { useInjectReadonly, READONLY_KEY } from '../../core/composables/useReadonlyMode'
import { useConfirmAction } from '../../core/composables/useConfirmAction'
import { displayDate, toDateString, parseIsoDate } from '../../core/utils/date'
import { statoPraticaSeverity, prioritaPraticaSeverity } from '../../core/utils/severity'
import { MANAGE_ICONS, STATO_PRATICA, STATI_PRATICA_TERMINALI, DATE_FORMAT } from '../../core/constants'
import DrawerEntityHeader from '../../core/components/DrawerEntityHeader.vue'
import DrawerActionsBar from '../../core/components/DrawerActionsBar.vue'
import FormFooter from '../../core/components/FormFooter.vue'
import LookupSelect from '../../core/components/LookupSelect.vue'
import PraticaFlussiTab from './PraticaFlussiTab.vue'
import PraticaNoteTab from './PraticaNoteTab.vue'
import PraticaAllegatiTab from './PraticaAllegatiTab.vue'
import PraticaSospensioniTab from './PraticaSospensioniTab.vue'
import PraticaGiornaleTab from './PraticaGiornaleTab.vue'
import AssegnazioneDialog from './AssegnazioneDialog.vue'
import SospensionePraticaDialog from './SospensionePraticaDialog.vue'
import InputText from 'primevue/inputtext'
import Textarea from 'primevue/textarea'
import DatePicker from 'primevue/datepicker'
import Tab from 'primevue/tab'
import Tabs from 'primevue/tabs'
import TabList from 'primevue/tablist'
import TabPanel from 'primevue/tabpanel'
import TabPanels from 'primevue/tabpanels'
import Tag from 'primevue/tag'

const props = defineProps({
  // Il dettaglio della pratica (`store.fetchDetail`), coi campi display.
  pratica: { type: Object, required: true },
  // Il Salva sta nella scheda Dati, non nell'ospite.
  conSalva: { type: Boolean, default: false },
})

// `ricarica` il dettaglio non e' piu' quello del server: l'ospite lo rilegge.
// `saved`    la pratica e' cambiata (dati o stato), col risultato della scrittura.
const emit = defineEmits(['ricarica', 'saved'])

const { t } = useI18n()
const store = usePraticheStore()
const { execute, loading, campiErrati } = useApiHandler()
const { confirmAction } = useConfirmAction()

// Stato corrente dalla risposta backend (campo display, no lookup)
const statoCorrente = computed(() => props.pratica.stato_codice_interno || '')

// Sola lettura su pratica in stato terminale (CHIUSA/ANNULLATA): non si modifica
// nulla. In OR col readonly iniettato (area/parent), e ri-fornito ai figli.
const isReadonly = useInjectReadonly()
const terminale = computed(() => STATI_PRATICA_TERMINALI.includes(statoCorrente.value))
const soloLettura = computed(() => isReadonly.value || terminale.value)
provide(READONLY_KEY, soloLettura)

// La prima scheda: il lavoro, se l'ospite lo porta.
const PRIMA_SCHEDA = useSlots().lavoro ? 'lavoro' : 'dati'
const activeTab = ref(PRIMA_SCHEDA)
// ⭐ Una scheda si monta la prima volta che la si apre, e poi resta (una nota a
//    meta' non si perde cambiando scheda). Montarle tutte vorrebbe dire una
//    lettura per scheda a ogni pratica scelta dalla lista.
const visitate = ref(new Set())
watch(activeTab, (scheda) => { visitate.value.add(scheda) }, { immediate: true })
// Le schede che raccontano cio' che e' successo: a pratica riletta si rimontano
// alla prossima apertura, o direbbero la storia di prima.
const SCHEDE_DI_STORIA = ['flussi', 'sospensioni', 'giornale']

const form = ref({})
// `visibile` sempre vero: la scheda esiste solo finche' la si guarda.
const { preserva, reset, fissa, modificato, chiudiConConferma } =
  useDrawerFormPreserve(form, { visibile: () => true })

// Scopo: il form segue il dettaglio. La STESSA pratica riletta non cancella le
//        modifiche non ancora salvate, salvo che sia diventata terminale: li'
//        non si potrebbero piu' salvare. Un'ALTRA pratica riparte da capo.
watch(() => props.pratica, (d, prima) => {
  if (d.id !== prima?.id) {
    activeTab.value = PRIMA_SCHEDA
    visitate.value = new Set([PRIMA_SCHEDA])
    campiErrati.value = []
    reset()
  } else {
    if (terminale.value) reset()
    SCHEDE_DI_STORIA.filter((s) => s !== activeTab.value).forEach((s) => visitate.value.delete(s))
  }
  riempiForm(d)
}, { immediate: true })

// Scopo: il form com'e' sul server, con sopra le modifiche ancora da salvare.
function riempiForm(d) {
  const applica = preserva()
  form.value = {
    priorita_id: d.priorita_id,
    descrizione: d.descrizione || '',
    data_scadenza: parseIsoDate(d.data_scadenza),
  }
  applica()
}

function annullaModifiche() {
  reset()
  riempiForm(props.pratica)
}

// Il riassunto in testata: di chi e', chi la segue, entro quando.
const riassunto = computed(() => [
  {
    etichetta: t('pratiche.responsabile'),
    valore: [props.pratica.risorsa_umana_display, props.pratica.unita_organizzativa_descrizione]
      .filter(Boolean).join(' · ') || t('core.agenda.non_assegnata'),
  },
  {
    etichetta: t('pratiche.col_data_scadenza'),
    valore: displayDate(props.pratica.data_scadenza) || t('pratiche.senza_scadenza'),
  },
  { etichetta: t('pratiche.col_descrizione'), valore: props.pratica.descrizione },
].filter((voce) => voce.valore))

// --- Azioni stato pratica ---

// Scopo: dopo un cambio di stato riuscito si rilegge il dettaglio e lo si dice
//        a chi ospita la scheda.
function statoCambiato(result) {
  emit('ricarica')
  emit('saved', result)
}

async function executeAction(fn) {
  const result = await execute(fn, { successMessage: t('pratiche.stato_cambiato') })
  if (result !== null) statoCambiato(result)
}

function onApriPratica() {
  executeAction(() => store.cambiaStato(props.pratica.id, { nuovo_stato: STATO_PRATICA.APERTA }))
}

// Sospendi/Riattiva non sono azioni dirette: aprono il dialog condiviso
// (data/ora manuale + motivo), che chiama lo store
// (feedback_dialog_cambio_stato_dati_processo).
const sospDialogVisible = ref(false)
const sospDialogMode = ref('sospendi')

function onSospendiPratica() {
  sospDialogMode.value = 'sospendi'
  sospDialogVisible.value = true
}
function onRiattivaPratica() {
  sospDialogMode.value = 'riattiva'
  sospDialogVisible.value = true
}

// Il responsabile della pratica intera (gli step hanno il loro). Assegnare non
// emette `saved`: lista e agenda le avvisa lo store.
const assegnaVisible = ref(false)

function onAnnullaPratica() {
  confirmAction({
    header: t('pratiche.azione_annulla'),
    message: t('pratiche.conferma_annulla'),
    danger: true,
    onAccept: () => executeAction(() => store.cambiaStato(props.pratica.id, { nuovo_stato: STATO_PRATICA.ANNULLATA }))
  })
}

// Azioni della testata pratica consumate da DrawerActionsBar (refactor UI
// drawer 2026-05-22, Fase 3.A). State actions condizionali per stato corrente:
// Apri (BOZZA), Sospendi (APERTA), Riattiva (SOSPESA), Annulla (non terminale).
// La CHIUSURA non e' un'azione manuale: e' guidata dal workflow (auto-chiusura
// al completamento dei flussi). CHIUSA/ANNULLATA terminali: nessuna azione.
// Annulla con confirmAction integrato.
const drawerActions = computed(() => {
  const s = statoCorrente.value
  return [
    {
      key: 'apri',
      kind: 'state',
      label: t('pratiche.azione_apri'),
      icon: MANAGE_ICONS.APRI,
      severity: 'info',
      visible: s === STATO_PRATICA.BOZZA,
      hideWhenReadonly: true,
      command: onApriPratica,
    },
    {
      key: 'sospendi',
      kind: 'state',
      label: t('pratiche.azione_sospendi'),
      icon: MANAGE_ICONS.SOSPENDI,
      severity: 'warn',
      visible: s === STATO_PRATICA.APERTA,
      hideWhenReadonly: true,
      command: onSospendiPratica,
    },
    {
      key: 'riattiva',
      kind: 'state',
      label: t('pratiche.azione_riattiva'),
      icon: MANAGE_ICONS.PLAY,
      severity: 'success',
      visible: s === STATO_PRATICA.SOSPESA,
      hideWhenReadonly: true,
      command: onRiattivaPratica,
    },
    // `action`: lo stesso permesso di processo che chiede il backend.
    {
      key: 'assegna',
      kind: 'manage',
      label: t('pratiche.azione_responsabile'),
      icon: MANAGE_ICONS.ASSIGN,
      action: 'assegna_pratica',
      visible: s !== '' && !STATI_PRATICA_TERMINALI.includes(s),
      hideWhenReadonly: true,
      command: () => { assegnaVisible.value = true },
    },
    // Chiusura: rimossa come azione manuale — ora e' guidata dal workflow
    // (auto-chiusura al completamento dei flussi, trgfn_flussi_autochiusura_pratica).
    {
      key: 'annulla',
      kind: 'state',
      label: t('pratiche.azione_annulla'),
      icon: MANAGE_ICONS.ANNULLA,
      severity: 'danger',
      outlined: true,
      visible: s !== '' && s !== STATO_PRATICA.CHIUSA && s !== STATO_PRATICA.ANNULLATA,
      hideWhenReadonly: true,
      command: onAnnullaPratica,
    },
  ]
})

// --- Salvataggio ---

async function salva() {
  const result = await execute(
    () => store.update(props.pratica.id, {
      priorita_id: form.value.priorita_id,
      descrizione: form.value.descrizione || null,
      data_scadenza: form.value.data_scadenza ? toDateString(form.value.data_scadenza) : null,
    }),
    { successMessage: t('pratiche.pratica_salvata') },
  )
  if (result === null) return
  fissa()
  emit('ricarica')
  emit('saved', result)
}

defineExpose({
  salva,
  loading,
  modificato,
  chiudiConConferma,
  terminale,
  // Il form sta nella sola scheda Dati: altrove non c'e' niente da salvare.
  modificabile: computed(() => activeTab.value === 'dati'),
})
</script>

<template>
  <!-- Una radice sola: chi la ospita puo' darle classe e posto. `contents`: nel
       drawer i pezzi restano figli del suo corpo, con la sua spaziatura. -->
  <div class="pratica-scheda">
    <!-- Refactor UI drawer 2026-05-22 (Fase 3.A): header info + barra
         azioni state in alto al drawer (sopra i Tabs), simmetrici a
         contratti/preventivi. Tag stato + Tag priorita' in #status,
         codice come identificativo a sinistra. -->
    <DrawerEntityHeader>
      <strong class="pratica-scheda-cliente">
        {{ pratica.soggetto_display || t('pratiche.pratica_interna') }}
      </strong>
      <Tag :value="pratica.codice" severity="secondary" />
      <span class="app-drawer-header-muted">{{ pratica.tipo_prestazione_descrizione }}</span>
      <template #status>
        <div class="pratica-scheda-stato">
          <Tag
            :value="pratica.stato_descrizione"
            :severity="statoPraticaSeverity(pratica.stato_codice_interno)"
          />
          <Tag
            v-if="pratica.priorita_descrizione"
            :value="pratica.priorita_descrizione"
            :severity="prioritaPraticaSeverity(pratica.priorita_codice_interno)"
          />
          <slot name="uscita" />
        </div>
      </template>
    </DrawerEntityHeader>

    <dl class="pratica-scheda-riassunto">
      <div v-for="voce in riassunto" :key="voce.etichetta">
        <dt class="app-text-muted">{{ voce.etichetta }}</dt>
        <dd>{{ voce.valore }}</dd>
      </div>
    </dl>

    <DrawerActionsBar :actions="drawerActions" />

    <Tabs v-model:value="activeTab">
      <TabList>
        <Tab v-if="$slots.lavoro" value="lavoro">{{ t('pratiche.tab_lavoro') }}</Tab>
        <Tab value="dati">{{ t('pratiche.tab_dati') }}</Tab>
        <Tab value="flussi">{{ t('pratiche.tab_flussi') }}</Tab>
        <Tab value="note">{{ t('pratiche.tab_note') }}</Tab>
        <Tab value="allegati">{{ t('pratiche.tab_allegati') }}</Tab>
        <Tab value="sospensioni">{{ t('pratiche.tab_sospensioni') }}</Tab>
        <Tab value="giornale">{{ t('pratiche.tab_giornale') }}</Tab>
      </TabList>
      <!-- Il lavoro protegge i suoi comandi da se'; le altre schede hanno i form. -->
      <TabPanels :class="{ 'app-readonly': soloLettura && activeTab !== 'lavoro' }">

      <!-- Tab Lavoro: lo porta l'ospite -->
      <TabPanel v-if="$slots.lavoro" value="lavoro">
        <slot name="lavoro" />
      </TabPanel>

      <!-- Tab Dati -->
      <TabPanel value="dati">
        <!-- Soggetto (se presente) -->
        <div v-if="pratica.soggetto_display" class="form-field">
          <label>{{ t('pratiche.col_soggetto') }}</label>
          <InputText :model-value="pratica.soggetto_display" disabled />
        </div>

        <!-- Form dati editabili -->
        <div class="form-grid">
          <div class="form-field">
            <label>{{ t('pratiche.col_tipo_prestazione') }}</label>
            <InputText :model-value="pratica.tipo_prestazione_descrizione" disabled />
          </div>
          <div class="form-field">
            <label>{{ t('pratiche.col_priorita') }}</label>
            <LookupSelect
              v-model="form.priorita_id"
              rel="config.priorita_pratiche"
              :placeholder="t('pratiche.select_priorita')"
            />
          </div>
          <div class="form-field">
            <label>{{ t('pratiche.field_descrizione') }}</label>
            <Textarea v-model="form.descrizione" rows="3" auto-resize
              :invalid="campiErrati.includes('descrizione')"
            />
          </div>
          <div class="form-grid-2col">
            <div class="form-field">
              <label>{{ t('pratiche.col_data_scadenza') }}</label>
              <DatePicker v-model="form.data_scadenza" :date-format="DATE_FORMAT" show-icon />
            </div>
            <div class="form-field">
              <label>{{ t('pratiche.col_data_apertura') }}</label>
              <InputText :model-value="displayDate(pratica.data_apertura)" disabled />
            </div>
          </div>
          <div
            v-if="pratica.risorsa_umana_display || pratica.unita_organizzativa_descrizione"
            class="form-grid-2col"
          >
            <div v-if="pratica.unita_organizzativa_descrizione" class="form-field">
              <label>{{ t('pratiche.flusso_reparto') }}</label>
              <InputText :model-value="pratica.unita_organizzativa_descrizione" disabled />
            </div>
            <div v-if="pratica.risorsa_umana_display" class="form-field">
              <label>{{ t('pratiche.col_assegnata_a') }}</label>
              <InputText :model-value="pratica.risorsa_umana_display" disabled />
            </div>
          </div>
        </div>
        <FormFooter
          v-if="conSalva && !soloLettura"
          :cancel-label="t('pratiche.annulla_modifiche')"
          :loading="loading"
          :disabled="!modificato"
          @cancel="annullaModifiche"
          @save="salva"
        />
      </TabPanel>

      <!-- Tab Flussi -->
      <TabPanel value="flussi">
        <!-- L'emittente della pratica scioglie il cancello di perimetro
             della lista `pratiche.flussi` (non `multi_emittente`). -->
        <PraticaFlussiTab v-if="visitate.has('flussi')"
          :pratica-id="pratica.id"
          :emittente-fiscale-id="pratica.emittente_fiscale_id ?? null"
        />
      </TabPanel>

      <!-- Tab Note -->
      <TabPanel value="note">
        <PraticaNoteTab v-if="visitate.has('note')" :pratica-id="pratica.id" />
      </TabPanel>

      <!-- Tab Allegati -->
      <TabPanel value="allegati">
        <PraticaAllegatiTab v-if="visitate.has('allegati')" :pratica-id="pratica.id" />
      </TabPanel>

      <!-- Tab Sospensioni -->
      <TabPanel value="sospensioni">
        <PraticaSospensioniTab v-if="visitate.has('sospensioni')" :pratica-id="pratica.id" />
      </TabPanel>

      <!-- Tab Giornale -->
      <TabPanel value="giornale">
        <PraticaGiornaleTab v-if="visitate.has('giornale')" :pratica-id="pratica.id" />
      </TabPanel>

      </TabPanels>
    </Tabs>

    <AssegnazioneDialog
      v-model:visible="assegnaVisible"
      :assegna="payload => store.assegna(pratica.id, payload)"
      :success-message="t('pratiche.pratica_assegnata')"
      :current-risorsa-id="pratica.risorsa_umana_id"
      :current-unita-id="pratica.unita_organizzativa_id"
      @saved="emit('ricarica')"
    />

    <!-- Dialog condiviso sospendi/riattiva (data/ora manuale) aperto dai
         pulsanti della DrawerActionsBar. -->
    <SospensionePraticaDialog
      :visible="sospDialogVisible"
      :mode="sospDialogMode"
      :pratica-id="pratica.id"
      @update:visible="v => sospDialogVisible = v"
      @saved="statoCambiato"
    />
  </div>
</template>

<style scoped>
.pratica-scheda {
  display: contents;
}
.pratica-scheda-cliente {
  font-size: var(--app-font-size-lg);
}
.pratica-scheda-stato {
  display: flex;
  align-items: center;
  gap: 0.5rem;
}
.pratica-scheda-riassunto {
  display: flex;
  flex-wrap: wrap;
  gap: 0.5rem 2rem;
  margin: 0;
}
.pratica-scheda-riassunto dd {
  margin: 0;
}
</style>
