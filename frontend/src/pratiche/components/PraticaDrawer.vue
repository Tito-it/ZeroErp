<script setup>
// Scopo: Drawer della pratica. In creazione porta il suo form; in modifica
//        ospita la scheda della pratica (`PraticaScheda`) e ne legge il dettaglio.
import { ref, watch, computed } from 'vue'
import { useI18n } from 'vue-i18n'
import { usePraticheStore } from '../stores/pratiche'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useDrawerFormPreserve, unisciFotografie } from '../../core/composables/useDrawerFormPreserve'
import { useFetchVersion } from '../../core/composables/useFetchVersion'
import { toDateString } from '../../core/utils/date'
import { DRAWER_WIDTH, MANAGE_ICONS, DATE_FORMAT, TIPO_RUOLO } from '../../core/constants'
import { NAV_ICONS } from '../../core/navigation'
import AppDrawer from '../../core/components/AppDrawer.vue'
import SoggettoResolver from '../../anagrafiche/components/SoggettoResolver.vue'
import SoggettoRuoloLookup from '../../core/components/SoggettoRuoloLookup.vue'
import IstanzaUtilityLookup from '../../core/components/IstanzaUtilityLookup.vue'
import { getSoggettoRuoloLookupById } from '../../core/apiCore'
import { useLookupCodici } from '../../core/composables/useLookupCodici'
import { useFooterDocumento } from '../../core/composables/useFooterDocumento'
import PraticaScheda from './PraticaScheda.vue'
import LookupSelect from '../../core/components/LookupSelect.vue'
import Textarea from 'primevue/textarea'
import DatePicker from 'primevue/datepicker'
import Button from 'primevue/button'

const { t } = useI18n()
const store = usePraticheStore()
const { execute, loading, campiErrati } = useApiHandler()

const props = defineProps({
  visible: Boolean,
  mode: { type: String, default: 'create' },
  praticaId: { type: Number, default: null },
  // Default tipo prestazione in creazione (home launcher / filtro lista
  // attivo): pre-compila il Select, l'operatore puo' sempre cambiarlo.
  presetTipoPrestazioneId: { type: Number, default: null }
})

const emit = defineEmits(['update:visible', 'saved', 'cancelled'])

const isEdit = computed(() => props.mode === 'edit')
const form = ref({})
const detail = ref(null)
// La scheda in modifica: ha il suo form, le sue modifiche non salvate e il suo Salva.
const scheda = ref(null)

function defaultForm() {
  return {
    tipo_prestazione_id: null,
    priorita_id: null,
    descrizione: '',
    data_scadenza: null
  }
}

// Selezione contesto anagrafico (solo creazione): lookup ricco a una riga
// per soggetto+ruolo (+ riga "senza ruolo" per i soggetti privi di ruoli) +
// la FORNITURA a valle per il cliente. La fornitura e' il billing account,
// cioe' la coppia istanza+utility: e' il cliente a grana fine di cui la
// pratica parla (D-9 di brief-db-istanza-nasce-col-ba). L'istanza la ricava
// il backend dal BA.
const resolverVisible = ref(false)
const contestoSelezionato = ref(null)
// Riga del lookup forniture (IstanzaUtilityLookup, una riga per BA).
const fornituraSelezionata = ref(null)

// Modifiche non salvate: fotografia a form popolato (apertura, ricarica,
// salvataggio), chiudere con modifiche chiede conferma (BB useDrawerFormPreserve).
// In creazione contesto e fornitura scelti stanno fuori dal form: il confronto
// ne raccoglie gli id. Dopo i loro ref: il computed li legge subito (TDZ).
const formSalvato = computed(() => ({
  ...form.value,
  contesto_soggetto_id: contestoSelezionato.value?.soggetto_id ?? null,
  contesto_soggetto_ruolo_id: contestoSelezionato.value?.soggetto_ruolo_id ?? null,
  fornitura_ba_id: fornituraSelezionata.value?.billing_account_id ?? null
}))
const creazione = useDrawerFormPreserve(formSalvato, { visibile: () => props.visible && !isEdit.value })
const { fissa } = creazione
// Una domanda sola all'uscita, per il form di creazione o per quello della scheda.
const uscita = unisciFotografie(creazione, () => scheda.value)

// Solo il ruolo CLIENTE ha forniture (il BA e' del ruolo CL); per gli altri
// ruoli, e per la riga "senza ruolo", il campo non ha senso: la pratica
// accetta un BA solo dal suo ruolo (E_PRATICHE_BA_NON_COERENTE).

// Fornitura auto-derivata: cliente con UN solo BA -> niente picker, hint
// informativo, payload automatico.
const baDerivato = computed(() => {
  const c = contestoSelezionato.value
  return (c?.ruolo_codice_interno === TIPO_RUOLO.CLIENTE && c?.billing_account_unico_id) || null
})

// Picker fornitura visibile solo quando la scelta e' davvero dell'operatore:
// - ruolo diverso da CL o riga "senza ruolo" -> mai;
// - CL con un BA solo -> mai (auto-derivato, vedi hint);
// - CL con piu' BA (piu' istanze, o un'istanza con piu' utility) -> visibile.
const mostraCampoFornitura = computed(() => {
  const c = contestoSelezionato.value
  if (c?.ruolo_codice_interno !== TIPO_RUOLO.CLIENTE) return false
  if (baDerivato.value) return false
  return (c.n_billing_account ?? 0) > 0
})

// Cambio contesto (soggetto O ruolo) → reset fornitura: quella selezionata
// apparteneva alla riga precedente e con ruolo non-CL il campo sparisce ma
// NON deve restare nel payload.
watch(contestoSelezionato, (next, prev) => {
  if (next?.soggetto_id !== prev?.soggetto_id
      || next?.soggetto_ruolo_id !== prev?.soggetto_ruolo_id) {
    fornituraSelezionata.value = null
  }
})

// Scopo: dopo creazione/selezione soggetto dal resolver (percorso secondario,
// es. soggetto nuovo non ancora in anagrafica), ricostruisce la riga lookup
// via restore by-id: per un soggetto appena creato e' la riga "senza ruolo"
// (nessuna fornitura).
async function onSoggettoRicevuto(data) {
  resolverVisible.value = false
  if (!data?.id) return
  // execute() unwrappa l'envelope: res e' direttamente la riga lookup.
  const res = await execute(() => getSoggettoRuoloLookupById({ soggetto_id: data.id }))
  if (res !== null) contestoSelezionato.value = res
}

function resetForm() {
  detail.value = null
  form.value = defaultForm()
  contestoSelezionato.value = null
  fornituraSelezionata.value = null
}

// Scopo: legge il dettaglio della pratica aperta. Una risposta superata si
//        scarta: arrivata in ritardo, metterebbe i dati di una pratica nella
//        scheda di un'altra, e il Salva li scriverebbe li'.
const versioneDettaglio = useFetchVersion()
async function caricaDettaglio() {
  const versione = versioneDettaglio.tag()
  const d = await store.fetchDetail(props.praticaId)
  if (versioneDettaglio.isCurrent(versione)) detail.value = d
}

// `immediate`: robustezza al mount già-visibile (caller che monta il drawer
// on-demand con `visible` true dal primo render — es. celle lineage): senza,
// il watch non scatterebbe mai e il drawer resterebbe vuoto. Montato nascosto
// (caso normale) il guard `!val` rende la chiamata immediate un no-op.
watch(() => props.visible, async (val) => {
  versioneDettaglio.invalidate()
  if (!val) return
  detail.value = null
  if (isEdit.value && props.praticaId) {
    await caricaDettaglio()
    return
  }
  resetForm()
  await preselectTipoPreset()
  await preselectPrioritaDefault()
  fissa()
}, { immediate: true })

// Scopo: preset tipo dal contesto del caller (filtro lista attivo): default
// visibile, non un lock — il Select resta editabile. Validato contro le
// OPZIONI del Select (lookup no-obsoleti, stessa chiave cache: zero round-trip
// extra): il filtro lista include gli obsoleti, e un id fuori opzioni
// renderebbe il Select vuoto a video ma il valore verrebbe comunque salvato.
// Preset non tra le opzioni → si ignora (campo vuoto, scelta all'operatore).
const tipiLookup = useLookupCodici('pratiche.tipi_prestazione', { includiObsoleti: false })

async function preselectTipoPreset() {
  const presetId = props.presetTipoPrestazioneId
  if (presetId == null) return
  try {
    await tipiLookup.load()
    if (tipiLookup.items.value.some(r => r.id === presetId)) {
      form.value.tipo_prestazione_id = presetId
    }
  } catch {
    // Lookup fallito: nessun preset, l'operatore sceglie dal Select.
  }
}

// Scopo: default priorita' NORMALE in creazione, risolto per codice_interno
// dal lookup (mai id hardcodato — feedback_no_hardcoded_ids). Il BE applica
// comunque lo stesso default se il campo arriva vuoto: qui serve solo a
// renderlo VISIBILE all'operatore nel form. STESSA entry di cache della
// LookupSelect del form, per costruzione (`useLookupCodici`): la
// preselezione non aggiunge round-trip.
const prioritaLookup = useLookupCodici('config.priorita_pratiche')

async function preselectPrioritaDefault() {
  if (form.value.priorita_id != null) return
  try {
    await prioritaLookup.load()
    form.value.priorita_id =
      prioritaLookup.items.value.find(r => r.codice_interno === 'NORMALE')?.id ?? null
  } catch {
    // Lookup fallito: il campo resta vuoto, il BE applica il default.
  }
}

// --- Salvataggio ---

async function onSave() {
  if (isEdit.value) return scheda.value?.salva()
  const payload = {
    tipo_prestazione_id: form.value.tipo_prestazione_id,
    priorita_id: form.value.priorita_id,
    descrizione: form.value.descrizione || null,
    data_scadenza: form.value.data_scadenza
      ? toDateString(form.value.data_scadenza)
      : null,
    soggetto_id: contestoSelezionato.value?.soggetto_id || null,
    soggetto_ruolo_id: contestoSelezionato.value?.soggetto_ruolo_id || null,
    // Il cliente a grana fine: scelta esplicita dell'operatore, poi
    // l'auto-derivata (un BA solo, picker nascosto). L'istanza la ricava il
    // backend dal BA.
    billing_account_id: fornituraSelezionata.value?.billing_account_id || baDerivato.value || null,
  }
  const result = await execute(
    () => store.create(payload),
    { successMessage: t('pratiche.pratica_creata') }
  )
  if (result !== null) { fissa(); emit('saved', result) }
}

// In creazione la priorita' non blocca: pre-selezionata NORMALE all'apertura e
// comunque difesa dal default BE se il lookup di preselezione fallisse.
const canSave = computed(() => isEdit.value || !!form.value.tipo_prestazione_id)

// Il footer del drawer (BB useFooterDocumento, 2026-10-03): Annulla/Salva in
// creazione e, in modifica, sulla scheda Dati — fino a quel giorno stava
// dentro quei due pannelli —; «Chiudi» sulle altre schede, che un footer non
// l'avevano e si chiudevano solo dalla X.
const footerDrawer = useFooterDocumento({
  modificabile: () => !isEdit.value || Boolean(scheda.value?.modificabile),
  presente: () => detail.value != null,
})
</script>

<template>
  <!-- Il chrome e' di AppDrawer dal 2026-10-03
       (work-done/analisi-fe-chrome-drawer.md). -->
  <AppDrawer
    :visible="props.visible"
    :title="t('pratiche.pratica')"
    :icon="NAV_ICONS.PRATICHE"
    :action="isEdit ? t('common.edit') : t('common.new')"
    :width="DRAWER_WIDTH.COMPLEX"
    :readonly="Boolean(scheda?.terminale)"
    :modificato="uscita.modificato.value"
    :conferma-uscita="uscita.chiudiConConferma"
    :footer="footerDrawer"
    :loading="loading || Boolean(scheda?.loading)"
    :save-disabled="!canSave"
    @update:visible="(v) => emit('update:visible', v)"
    @cancel="emit('cancelled')"
    @save="onSave"
  >

  <!-- === CREAZIONE: form con soggetto/ruolo opzionali === -->
  <template v-if="!isEdit">
    <div class="form-grid">

      <!-- Contesto anagrafico (opzionale — pratica interna se vuoto):
           lookup ricco a una riga per soggetto+ruolo, incl. riga
           "senza ruolo" per i prospect puri. -->
      <h4>{{ t('pratiche.section_soggetto') }}</h4>
      <div class="form-field">
        <label>{{ t('pratiche.field_contesto') }}</label>
        <SoggettoRuoloLookup v-model="contestoSelezionato" />
        <small class="app-text-muted">{{ t('pratiche.soggetto_opzionale') }}</small>
      </div>
      <div>
        <Button :label="t('pratiche.nuovo_soggetto')" :icon="MANAGE_ICONS.ADD"
          text size="small" @click="resolverVisible = true" />
      </div>

      <!-- Fornitura (il BA): visibile solo quando la scelta e' dell'operatore
           (cliente con piu' BA). Cliente con un BA solo -> auto-derivato con
           hint; ruoli non-CL e riga "senza ruolo" -> nessuna fornitura. -->
      <div v-if="mostraCampoFornitura" class="form-field">
        <label>{{ t('pratiche.field_fornitura') }}</label>
        <!-- La combo e' ristretta alle forniture del ruolo selezionato: una
             riga per BA, cioe' per coppia istanza+utility. -->
        <IstanzaUtilityLookup
          v-model="fornituraSelezionata"
          :soggetto-id="contestoSelezionato.soggetto_id"
          :soggetto-ruolo-id="contestoSelezionato.soggetto_ruolo_id"
        />
        <!-- Hint contestuale: con piu' forniture la scelta e' il punto, non
             un opzionale generico. -->
        <small class="app-text-muted">
          {{ t('pratiche.fornitura_scegli', { n: contestoSelezionato.n_billing_account }) }}
        </small>
      </div>
      <div v-else-if="baDerivato" class="form-field">
        <label>{{ t('pratiche.field_fornitura') }}</label>
        <div class="app-field-hint">
          <i :class="MANAGE_ICONS.DERIVATO" style="margin-right: 0.4rem;"></i>
          {{ t('pratiche.fornitura_derivata', { codice: contestoSelezionato.billing_account_unico_codice }) }}
        </div>
      </div>

      <!-- Dati pratica -->
      <h4>{{ t('pratiche.section_dati') }}</h4>
      <div class="form-field">
        <label>{{ t('pratiche.col_tipo_prestazione') }} *</label>
        <LookupSelect
          v-model="form.tipo_prestazione_id"
          rel="pratiche.tipi_prestazione"
          :includi-obsoleti="false"
          :placeholder="t('pratiche.select_tipo_prestazione')"
        />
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
      <div class="form-field">
        <label>{{ t('pratiche.col_data_scadenza') }}</label>
        <DatePicker v-model="form.data_scadenza" :date-format="DATE_FORMAT" show-icon />
      </div>
    </div>

    <!-- Sotto-drawer: SoggettoResolver -->
    <SoggettoResolver
      :visible="resolverVisible"
      tipo-ruolo-codice=""
      @update:visible="v => resolverVisible = v"
      @soggetto-selezionato="onSoggettoRicevuto"
      @soggetto-creato="onSoggettoRicevuto"
      @annullato="resolverVisible = false"
    />
  </template>

  <!-- === MODIFICA: la scheda della pratica === -->
  <PraticaScheda
    v-if="isEdit && detail"
    ref="scheda"
    :pratica="detail"
    @ricarica="caricaDettaglio"
    @saved="(result) => emit('saved', result)"
  />
  </AppDrawer>
</template>

