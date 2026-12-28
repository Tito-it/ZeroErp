<script setup>
// Scopo: Drawer unico creazione/modifica fornitore.
// In creazione: SoggettoResolver + campi editabili + contatto/indirizzo inline.
// In edit: banner soggetto readonly + campi editabili + badge contatti/indirizzi/conti.
// Pattern analogo a SoggettoDrawer: payload unificato al backend in transazione atomica.
import { ref, watch, computed } from 'vue'
import { useI18n } from 'vue-i18n'
import { useFornitoriStore } from '../stores/fornitori'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useDrawerFormPreserve } from '../../core/composables/useDrawerFormPreserve'
import { useNascitaRuolo } from '../composables/useNascitaRuolo'
import { useFetchVersion } from '../../core/composables/useFetchVersion'
import { getFornitoreFormDefaults } from '../api/anagrafiche'
import { useCodiceField } from '../../core/composables/useCodiceField'
import { DRAWER_WIDTH, TIPO_RUOLO, DATE_FORMAT } from '../../core/constants'
import { NAV_ICONS } from '../../core/navigation'
import { statoFornitoreSeverity } from '../../core/utils/severity'
import { toDateString, parseIsoDate } from '../../core/utils/date'
import { voceDalDettaglio, VOCE_REGIME_FISCALE } from '../../core/utils/voceDalDettaglio'
import SoggettoPreviewBadges from './SoggettoPreviewBadges.vue'
import NascitaSoggettoSezione from './NascitaSoggettoSezione.vue'
import SceltaSoggettoResolver from './SceltaSoggettoResolver.vue'
import NascitaAziendaCampo from './NascitaAziendaCampo.vue'
import NascitaRecapitiSezione from './NascitaRecapitiSezione.vue'
import AppDrawer from '../../core/components/AppDrawer.vue'
import LookupSelect from '../../core/components/LookupSelect.vue'
import InputText from 'primevue/inputtext'
import InputNumber from 'primevue/inputnumber'
import Checkbox from 'primevue/checkbox'
import DatePicker from 'primevue/datepicker'
import Textarea from 'primevue/textarea'
import Tag from 'primevue/tag'

const { t } = useI18n()
const store = useFornitoriStore()
const { execute, loading, campiErrati } = useApiHandler()
// Le proposte del form hanno il loro handler: non accendono il `loading` del Salva.
const { execute: executeProposti } = useApiHandler()
const propostiFv = useFetchVersion()
const dettaglioFv = useFetchVersion()
// ⭐ La nascita del ruolo (soggetto scelto, contatto e indirizzo inline, il
//    picker degli indirizzi che segue la natura del soggetto) e' del BB
//    `useNascitaRuolo` (D-BE-T13-1, 2026-11-30), comune a vettore e PSP.
// Annullata la ricerca aperta all'avvio senza un soggetto, la creazione si
// chiude (D-BE-T13-5 (a)).
// Il fornitore e' una riga per soggetto e azienda: nasce per l'azienda di
// lavoro, e senza non si salva (`perAzienda`).
const nascita = useNascitaRuolo(TIPO_RUOLO.FORNITORE, {
  onAbbandono: () => emit('update:visible', false), perAzienda: true,
})
const soggettoSelezionato = nascita.soggetto
const codiceField = useCodiceField('anagrafiche', 'fornitori')

const props = defineProps({
  visible: Boolean,
  mode: { type: String, default: 'create' },
  fornitoreId: { type: Number, default: null }
})

const emit = defineEmits(['update:visible', 'saved', 'cancelled'])

const isEdit = computed(() => props.mode === 'edit')

// Form unificato
const form = ref({})
const detail = ref(null)

// Modifiche non salvate (BB useDrawerFormPreserve): il form, il soggetto
// scelto in creazione, e contatto e indirizzo inline (il Salva della creazione
// li manda insieme al fornitore).
// ⚠️ Senza condizione su `isEdit`: dopo la creazione il padre porta `mode` a
//    'edit' a drawer aperto, e togliere le chiavi farebbe sembrare «modificato»
//    un form appena salvato. In modifica i due form non si vedono e non cambiano.
const formSalvato = computed(() => ({
  ...form.value,
  ...nascita.fotografia(),
}))
const { fissa, modificato, chiudiConConferma } = useDrawerFormPreserve(formSalvato, { visibile: () => props.visible })

function defaultForm() {
  return {
    codice: null,
    valuta_id: null, modalita_pagamento_id: null, termine_pagamento_id: null,
    ritenuta_acconto: false, ritenuta_aliquota: null,
    // Codice del catalogo `config.regimi_fiscali` (FK, RF01…). Facoltativo:
    // un fornitore privato non ha regime.
    regime_fiscale_rf: null,
    rating: null, qualifica_scadenza: null,
    note: null, stato_fornitore_id: null
  }
}

function resetForm() {
  nascita.reset()
  detail.value = null
  form.value = defaultForm()
}

// Scopo: Popola form dai dati dettaglio (edit mode).
function populateFormFromDetail(d) {
  form.value = {
    valuta_id: d.valuta_id,
    modalita_pagamento_id: d.modalita_pagamento_id,
    termine_pagamento_id: d.termine_pagamento_id,
    ritenuta_acconto: d.ritenuta_acconto ?? false,
    ritenuta_aliquota: d.ritenuta_aliquota,
    regime_fiscale_rf: d.regime_fiscale_rf ?? null,
    rating: d.rating,
    qualifica_scadenza: parseIsoDate(d.qualifica_scadenza),
    note: d.note,
    stato_fornitore_id: d.stato_fornitore_id
  }
}

// La voce del regime del fornitore come la conosce il dettaglio: un regime
// disattivato dopo la scelta resta del fornitore. BB `voceDalDettaglio`, con la
// forma del regime condivisa col drawer emittente.
const voceRegimeCorrente = computed(() => voceDalDettaglio(detail.value, VOCE_REGIME_FISCALE))

// Carica dati. ⚠️ Anche su `mode` e id: dopo la CREATE il padre riapre in
// modifica (`useDrawerSavedListRefresh` → `editRow`) col drawer GIA' visibile,
// e col solo `visible` il dettaglio non si rileggeva (codice e stato assenti,
// form ancora quello della creazione).
// ⚠️ Da una scheda all'altra (/verifica 2026-12-27): il form si svuota PRIMA
//    della lettura e una risposta in ritardo si scarta (`useFetchVersion`).
//    Senza, chiusa la scheda di A e aperta quella di B, i dati di A restavano
//    a video (o ci tornavano) e il Salva li scriveva su B. Finche' il
//    dettaglio non c'e' il Salva e' spento; se non si legge, l'errore va in toast.
watch([() => props.visible, () => props.mode, () => props.fornitoreId], async ([val]) => {
  const v = dettaglioFv.tag()
  if (!val) return
  if (!codiceField.loaded.value) codiceField.load()
  if (isEdit.value && props.fornitoreId) {
    resetForm()
    fissa()
    const d = await execute(() => store.fetchDetail(props.fornitoreId))
    if (!dettaglioFv.isCurrent(v) || !d) return
    detail.value = d
    populateFormFromDetail(d)
  } else {
    // La matrice degli indirizzi del ruolo FO si legge alla scelta del
    // soggetto (`seguiSoggettoDelRuolo`): prima la sezione non c'e'.
    resetForm()
    nascita.avvia()
    fissa()
    await proponiDefaults()
    return
  }
  fissa()
})

// Scopo: la valuta proposta per un fornitore nuovo (quella dell'azienda, dal
//        backend). Solo se il campo e' ancora vuoto, e se il drawer e' ancora
//        in quella creazione. Una proposta non e' una modifica dell'operatore:
//        si rifissa la fotografia solo se non ha ancora toccato niente.
async function proponiDefaults() {
  const v = propostiFv.tag()
  const proposti = await executeProposti(() => getFornitoreFormDefaults(), { silent: true })
  if (!propostiFv.isCurrent(v) || !props.visible || isEdit.value) return
  if (proposti?.valuta_id == null || form.value.valuta_id != null) return
  const intatto = !modificato.value
  form.value.valuta_id = proposti.valuta_id
  if (intatto) fissa()
}

// Scopo: Costruisce il payload dei campi editabili.
function buildEditablePayload() {
  const f = form.value
  const payload = {
    valuta_id: f.valuta_id || null,
    modalita_pagamento_id: f.modalita_pagamento_id || null,
    termine_pagamento_id: f.termine_pagamento_id || null,
    ritenuta_acconto: f.ritenuta_acconto,
    ritenuta_aliquota: f.ritenuta_aliquota,
    regime_fiscale_rf: f.regime_fiscale_rf || null,
    rating: f.rating,
    // ⛔ Mai `toISOString()` su una data: il DatePicker da' la mezzanotte
    //    LOCALE, e in UTC diventa il giorno prima — fino al 2026-10-04 la
    //    scadenza si salvava un giorno prima di quella scelta.
    qualifica_scadenza: toDateString(f.qualifica_scadenza),
    note: f.note || null,
  }
  if (isEdit.value) {
    payload.stato_fornitore_id = f.stato_fornitore_id
  }
  return payload
}

// Scopo: Salva fornitore (create o update).
async function onSave() {
  if (isEdit.value) {
    const result = await execute(
      () => store.update(props.fornitoreId, buildEditablePayload()),
      { successMessage: t('anagrafiche.fornitori.fornitore_salvato') }
    )
    // Salvato: la fotografia e' il form di adesso (il parent decide se chiudere o riaprire in edit).
    if (result !== null) { fissa(); emit('saved', result) }
  } else {
    // Contatto inline: EMPTY → niente; PARTIAL → blocca col messaggio
    // (mirror della regola backend); VALID → va con la nascita.
    if (!nascita.contattoValido()) return
    if (!soggettoSelezionato.value) return
    const payload = {
      ...nascita.payload(),
      ...buildEditablePayload(),
    }
    // Codice manuale (solo se non auto-generato e compilato)
    if (codiceField.isEditable.value && form.value.codice) {
      payload.codice = form.value.codice.trim()
    }
    const result = await execute(
      () => store.create(payload),
      { successMessage: t('anagrafiche.fornitori.fornitore_creato') }
    )
    // Salvato: la fotografia e' il form di adesso (il parent decide se chiudere o riaprire in edit).
    if (result !== null) { fissa(); emit('saved', result) }
  }
}

const canSave = computed(() =>
  isEdit.value
    ? !!detail.value
    : (!!soggettoSelezionato.value && !nascita.motivoPermesso.value && !nascita.senzaAzienda.value))

</script>

<template>
  <!-- Il chrome e' di AppDrawer dal 2026-10-03
       (work-done/analisi-fe-chrome-drawer.md). -->
  <!-- In creazione il drawer si apre dopo la scelta del soggetto: prima si
       vede la sola ricerca (`nascita.inAttesa`, D-BE-T13-5). -->
  <AppDrawer
    :visible="props.visible && !nascita.inAttesa.value"
    :title="t('anagrafiche.fornitori.fornitore')"
    :icon="NAV_ICONS.FORNITORI"
    :action="isEdit ? t('common.edit') : t('common.new')"
    :width="DRAWER_WIDTH.STANDARD"
    :modificato="modificato"
    :conferma-uscita="chiudiConConferma"
    :loading="loading"
    :save-disabled="!canSave"
    @update:visible="(v) => emit('update:visible', v)"
    @cancel="emit('cancelled')"
    @save="onSave"
  >
    <div class="form-grid">

      <!-- === Soggetto === (BB della nascita: resolver in creazione, banner in modifica) -->
      <NascitaSoggettoSezione
        v-if="!isEdit || detail"
        :nascita="nascita"
        :soggetto-del-ruolo="isEdit ? detail : null"
        :titolo="t('anagrafiche.fornitori.section_soggetto')"
      />

      <!-- === Azienda === (in modifica quella della riga, in creazione quella di lavoro) -->
      <NascitaAziendaCampo
        v-if="isEdit ? !!detail : !!soggettoSelezionato"
        :nascita="nascita"
        :dettaglio="isEdit ? detail : null"
        :etichetta="t('anagrafiche.fornitori.col_emittente_fiscale')"
      />

      <!-- === Codice manuale (solo create, se non auto-generato) === -->
      <div v-if="!isEdit && codiceField.isEditable.value" class="form-field">
        <label>{{ t('anagrafiche.fornitori.col_codice') }}</label>
        <InputText v-model="form.codice" class="app-codice-input" :placeholder="t('anagrafiche.fornitori.placeholder_codice')"
          :invalid="campiErrati.includes('codice')"
        />
      </div>

      <!-- === Identificativo (solo edit) === -->
      <template v-if="isEdit && detail">
        <div class="form-grid-2col">
          <div class="form-field">
            <label>{{ t('anagrafiche.fornitori.col_codice') }}</label>
            <InputText :model-value="detail.codice" disabled />
          </div>
          <div class="form-field" style="align-self: flex-end;">
            <Tag :value="detail.stato_descrizione" :severity="statoFornitoreSeverity(detail.stato_codice_interno)"
              style="font-size: 0.95rem; padding: 0.5rem 1rem;" />
          </div>
        </div>
        <div class="form-field">
          <label>{{ t('anagrafiche.fornitori.field_stato') }}</label>
          <LookupSelect v-model="form.stato_fornitore_id" rel="config.stati_fornitore" />
        </div>
      </template>

      <!-- Sezioni dati fornitore: visibili solo dopo selezione soggetto (create) o sempre (edit) -->
      <template v-if="isEdit || soggettoSelezionato">

      <!-- === Pagamento === -->
      <h4>{{ t('anagrafiche.fornitori.section_pagamento') }}</h4>
      <div class="form-grid-2col">
        <div class="form-field">
          <label>{{ t('anagrafiche.fornitori.field_modalita_pagamento') }}</label>
          <LookupSelect v-model="form.modalita_pagamento_id" rel="config.modalita_pagamento"
            :placeholder="t('anagrafiche.fornitori.select_modalita')" show-clear />
        </div>
        <div class="form-field">
          <label>{{ t('anagrafiche.fornitori.field_valuta') }}</label>
          <LookupSelect v-model="form.valuta_id" rel="config.valute"
            :placeholder="t('anagrafiche.fornitori.select_valuta')" show-clear />
        </div>
        <div class="form-field">
          <!-- Giorni, fine mese e rate stanno nel termine (config.termini_pagamento). -->
          <label>{{ t('anagrafiche.fornitori.field_termine_pagamento') }}</label>
          <LookupSelect v-model="form.termine_pagamento_id" rel="config.termini_pagamento"
            :placeholder="t('anagrafiche.fornitori.select_termine')" show-clear />
        </div>
      </div>

      <!-- === Fiscale ===
           Split payment, canale FE e PEC sono del soggetto (soggetti,
           dati_societari): qui non si ripetono, come sul cliente. -->
      <h4>{{ t('anagrafiche.fornitori.section_fiscale') }}</h4>
      <div class="form-grid-2col">
        <div class="form-field">
          <label>{{ t('anagrafiche.fornitori.field_regime_fiscale') }}</label>
          <!-- Dal catalogo dei regimi, come sull'emittente; un codice fuori
               catalogo e' un 400 sul campo. -->
          <LookupSelect
            v-model="form.regime_fiscale_rf"
            rel="config.regimi_fiscali"
            value-field="codice_interno"
            show-code
            show-clear
            :voce-corrente="voceRegimeCorrente"
            :placeholder="t('anagrafiche.fornitori.field_regime_fiscale')"
            :invalid="campiErrati.includes('regime_fiscale_rf')"
          />
        </div>
        <div class="form-field">
          <label>{{ t('anagrafiche.fornitori.field_ritenuta_acconto') }}</label>
          <Checkbox v-model="form.ritenuta_acconto" :binary="true" input-id="ritenuta_acconto" />
        </div>
      </div>
      <div v-if="form.ritenuta_acconto" class="form-field">
        <label>{{ t('anagrafiche.fornitori.field_ritenuta_aliquota') }}</label>
        <InputNumber v-model="form.ritenuta_aliquota" :min="0" :max="100"
          suffix="%" mode="decimal" :min-fraction-digits="2" />
      </div>

      <!-- === Rating === -->
      <h4>{{ t('anagrafiche.fornitori.section_rating') }}</h4>
      <div class="form-grid-2col">
        <div class="form-field">
          <label>{{ t('anagrafiche.fornitori.field_rating') }}</label>
          <InputNumber v-model="form.rating" :min="0" :max="100" />
        </div>
        <div class="form-field">
          <label>{{ t('anagrafiche.fornitori.field_qualifica_scadenza') }}</label>
          <DatePicker v-model="form.qualifica_scadenza" :date-format="DATE_FORMAT" show-icon />
        </div>
      </div>

      <!-- === Note === -->
      <h4>{{ t('anagrafiche.fornitori.section_note') }}</h4>
      <div class="form-field">
        <Textarea v-model="form.note" rows="3" auto-resize
          :invalid="campiErrati.includes('note')"
        />
      </div>

      <!-- === Contatto e indirizzo inline (solo creazione, BB della nascita) === -->
      <NascitaRecapitiSezione v-if="!isEdit" :nascita="nascita" :campi-errati="campiErrati" />

      </template><!-- fine v-if="isEdit || soggettoSelezionato" -->

    </div>

    <!-- Badge indirizzi/contatti/conti — creazione: soggetto preview, edit: ruolo editabile -->
    <SoggettoPreviewBadges v-if="!isEdit && soggettoSelezionato"
      :soggetto-id="soggettoSelezionato.id"
      preview />
    <!-- §1.6: accessi web (solo portale per fornitori, no shop B2C)
         tramite pulsante Web in SoggettoPreviewBadges, apre
         WebAccessiDrawer autonomo. -->
    <SoggettoPreviewBadges v-else-if="isEdit && detail"
      :soggetto-ruolo-id="detail.soggetto_ruolo_id"
      entita-tipo-web="fornitore"
      :entita-id-web="props.fornitoreId" />
  </AppDrawer>

  <!-- La ricerca del soggetto, accanto al drawer: dentro non si aprirebbe a
       drawer chiuso. -->
  <SceltaSoggettoResolver v-if="!isEdit" :scelta="nascita" />
</template>
