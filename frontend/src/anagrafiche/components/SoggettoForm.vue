<script setup>
// Scopo: Building block form universale per soggetto PF/PG/ENTE.
// Si adatta al tipo selezionato mostrando/nascondendo campi.
// Include: generazione CF, validazione congruenza CF, check duplicati CF/PIVA.

import { ref, computed } from 'vue'
import { useI18n } from 'vue-i18n'
import { useFonteLetture } from '../composables/fonteLetture'
import { extractApiError } from '../../core/utils/apiError'
import { toDateString, displayDate } from '../../core/utils/date'
import { capitalizeWords, capitalizeFirst, blockNonAlphanumeric } from '../../core/utils/string'
import InputText from 'primevue/inputtext'
import Select from 'primevue/select'
import DatePicker from 'primevue/datepicker'
import Button from 'primevue/button'
import Message from 'primevue/message'
import { DATE_FORMAT, MANAGE_ICONS } from '../../core/constants'
import ComuneAutocomplete from './ComuneAutocomplete.vue'
import InputMaiuscolo from '../../core/components/InputMaiuscolo.vue'
import { naturaSpenta, primoMotivoBloccante, fraseMotivo } from '../composables/cambioNatura'
import * as vocabolari from '../utils/vocabolariAnagrafici'

const { t, te } = useI18n()

// Form reattivo del padre via defineModel: il figlio muta `form.value.xxx`
// (oggetto condiviso per riferimento), senza violare no-mutating-props.
const form = defineModel('form', { type: Object, required: true })

const props = defineProps({
  // Campi che il BACKEND indica come da correggere (envelope `error.fields`).
  // Arrivano dal padre, che li prende da `useApiHandler().campiErrati`: questo
  // e' un form condiviso e non chiama le API da solo.
  // ⚠️ Qui il caso vive sul percorso DB: `script.fn_validate_cf_piva_it`
  // solleva `E_CF_NON_VALIDO` con `COLUMN = codice_fiscale`, e il nome arriva
  // fino a qui senza che nessuno lo scriva in Python.
  campiErrati: { type: Array, default: () => [] },
  tipiSoggetto: { type: Object, required: true },
  isPF: { type: Boolean, default: true },
  // Dalla `sesso_policy` del tipo scelto, decisa in `useSoggettoForm`:
  // NONE -> campo nascosto, REQUIRED -> asterisco, OPTIONAL -> vuoto ammesso.
  showSesso: { type: Boolean, default: false },
  requireSesso: { type: Boolean, default: false },
  showPartitaIva: { type: Boolean, default: false },
  tipoForzato: { type: Number, default: null },
  tipiAmmessiIds: { type: Array, default: null },
  // Le nature proponibili in modifica, dalla regola del DB (K-3 di
  // brief-db-cambio-natura-soggetto): `[{tipo_soggetto_dettaglio_id, ammessa,
  // motivo_codice, motivi}]`, tutte. `null` = creazione.
  natureProponibili: { type: Array, default: null },
  // Fase 6 B4: lista dei campi non modificabili per questo soggetto
  // (es. ['codice_fiscale', 'partita_iva']). Backend-driven.
  // null = non popolato (create mode o legacy) → fallback alla regola
  // cablata. [] = popolato vuoto (edit con CF/PIVA mancanti) → niente
  // bloccato.
  nonEditableFields: { type: Array, default: null },
  // Gli stati (`useLookup` di `lookupStati`): lo stato dell'identificativo
  // fiscale. `null` = il campo non si mostra.
  statiLookup: { type: Object, default: null },
  // La frase del perche' CF, P.IVA e stato sono spenti (la terna
  // `can_correggere_id_fiscale_*` del dettaglio, composta dal padre). Vuota =
  // nessun motivo da dire.
  motivoIdFiscale: { type: String, default: '' },
  isEdit: { type: Boolean, default: false },
  disabled: { type: Boolean, default: false },
  comuneNascitaItem: { type: Object, default: null }
})

// La terna (e il perche' di `X`) sta nel BB `vocabolariAnagrafici`.
const sessoOptions = vocabolari.sessoOptions(t)

// CF/PIVA bloccati: lo dice SOLO il backend, via non_editable_fields (Fase 6 B4).
// `null` = nessun dettaglio letto (creazione): niente bloccato.
// ⛔ Fino al 2026-11-09 con `null` il form rifaceva da sé la regola «bloccati
//    se valorizzati»: una seconda copia, che il giorno in cui la regola passa
//    al DB (S-BE-3 di brief-db-revisione-dbops) avrebbe continuato a dire la
//    sua. In modifica il drawer passa sempre la lista del dettaglio.
const cfDisabled = computed(() => !!props.nonEditableFields?.includes('codice_fiscale'))
const pivaDisabled = computed(() => !!props.nonEditableFields?.includes('partita_iva'))
const statoDisabled = computed(() => !!props.nonEditableFields?.includes('stato_id'))
// Il motivo si dice una volta sola, sotto i tre campi, quando ne spegne almeno
// uno: un campo vuoto si riempie anche a finestra chiusa.
const mostraMotivoIdFiscale = computed(() =>
  !!props.motivoIdFiscale && (cfDisabled.value || pivaDisabled.value || statoDisabled.value))

// Tipo soggetto filtrato: per ids ammessi (resolver, in creazione) o dalle
// nature proponibili (modifica, dal DB).
const tipiSoggettoFiltrati = computed(() => {
  if (!props.tipiSoggetto.items?.value) return props.tipiSoggetto
  // Filtro per ids ammessi dal config-resolver (creazione da resolver).
  // ⛔ `null` = nessun filtro; un elenco VUOTO filtra tutto (il ruolo oggi non
  //    ammette nessuna natura). Fino al 2026-12-21 il vuoto valeva «nessun
  //    filtro», e il form proponeva ogni natura.
  if (props.tipiAmmessiIds) {
    return {
      ...props.tipiSoggetto,
      items: { value: props.tipiSoggetto.items.value.filter(t => props.tipiAmmessiIds.includes(t.id)) },
    }
  }
  if (!props.isEdit || !props.natureProponibili) return props.tipiSoggetto
  // ⭐ Modifica: le nature le dice il DB, con la stessa check del guard che
  //    giudica il PATCH. Una natura non ammessa resta nell'elenco col motivo:
  //    spenta se il motivo non si toglie dal form, accesa se basta correggere
  //    un campo della riga nello stesso salvataggio (P.IVA, flag) — se chi
  //    agisce lo puo' scrivere (`nonEditableFields`).
  // ⛔ Fino al 2026-11-15 qui c'era la regola «stessa macro-tipologia»,
  //    calcolata dal backend (`tipi_modificabili_ids`) e ripiegata sulla
  //    natura nel form: due copie di una regola che oggi e' del DB.
  const perId = new Map(props.natureProponibili.map(n => [n.tipo_soggetto_dettaglio_id, n]))
  return {
    ...props.tipiSoggetto,
    items: {
      value: props.tipiSoggetto.items.value
        .filter(tipo => perId.has(tipo.id))
        .map(tipo => {
          const motivi = perId.get(tipo.id).motivi ?? []
          const bloccante = primoMotivoBloccante(motivi, props.nonEditableFields)
          return {
            ...tipo,
            _spenta: naturaSpenta(motivi, props.nonEditableFields),
            _motivo: bloccante ? fraseMotivo(t, te, bloccante) : null,
          }
        }),
    },
  }
})

// Genera CF e valida CF/P.IVA dalla fonte di chi ospita il form (BB
// `fonteLetture`). ⛔ La pagina anonima dell'iscrizione non li ha: la
// validazione avvisa dei duplicati, e direbbe a un anonimo chi e' gia' cliente
// (Tid, 2026-12-08). Senza, il pulsante non c'e' e il referto non si chiede:
// gli errori arrivano dal DB all'invio, col campo (`campiErrati`).
const fonte = useFonteLetture()

// === Genera CF ===
const cfLoading = ref(false)
const canGeneraCF = computed(() =>
  !!fonte.generaCF
  && props.isPF
  && form.value.cognome?.trim()
  && form.value.nome?.trim()
  // Il CF codifica solo M e F: con X (o vuoto) non si calcola.
  && ['M', 'F'].includes(form.value.sesso)
  && form.value.data_nascita
  && form.value.comune_nascita_id
  && !props.disabled
)

async function onGeneraCF() {
  if (!canGeneraCF.value) return
  cfLoading.value = true
  try {
    const res = await fonte.generaCF({
      cognome: form.value.cognome.trim(),
      nome: form.value.nome.trim(),
      sesso: form.value.sesso,
      data_nascita: toDateString(form.value.data_nascita),
      comune_nascita_id: form.value.comune_nascita_id,
    })
    form.value.codice_fiscale = res.data.data.codice_fiscale
    onValidaCF()
  } catch (err) {
    // Il calcolo lo rifiuta il DB con la sua frase (`E_CF_CALCOLO_*`): il
    // comune senza il codice dice di scriverlo a mano, e non si perde.
    cfMessages.value = [{
      severity: 'error', text: extractApiError(err, t('anagrafiche.soggetti.genera_cf_errore')),
    }]
  } finally {
    cfLoading.value = false
  }
}

// === Validazione CF/PIVA ===
const cfMessages = ref([])
const pivaMessages = ref([])

// ⚠️ TERZA SORGENTE DI ERRORE SU QUESTO CAMPO, e non passa da `useApiHandler`.
// `onValidaCF` chiama un endpoint che risponde **200** con
// `{errors, warnings}` nel payload: e' un REFERTO, non un errore HTTP. Quindi
// il `catch` non scatta mai e `campiErrati` resta vuoto — il messaggio
// compariva sotto il campo, ma l'input non si accendeva.
// Le due sorgenti sono complementari e servono entrambe:
//   - qui (al `blur`): il referto, prima di salvare;
//   - `campiErrati` (al salvataggio): il guard del database
//     (`fn_validate_cf_piva_it` -> `E_CF_NON_VALIDO` + `COLUMN`).
// ⚠️ Solo `severity: 'error'`: un warning non deve accendere il campo, o il
// rosso smette di voler dire «questo va corretto».
const cfHaErrore = computed(() => cfMessages.value.some(m => m.severity === 'error'))

async function onValidaCF() {
  const cf = (form.value.codice_fiscale || '').trim()
  if (!fonte.validaCFPIVA || cf.length < 16) { cfMessages.value = []; return }
  try {
    // Cognome e nome servono: la coerenza la giudica il DB
    // (`script.fn_check_codice_fiscale_coerente`), che confronta anche le
    // prime sei lettere del codice.
    const res = await fonte.validaCFPIVA({
      codice_fiscale: cf,
      cognome: form.value.cognome?.trim() || null,
      nome: form.value.nome?.trim() || null,
      sesso: form.value.sesso || null,
      data_nascita: toDateString(form.value.data_nascita),
      comune_nascita_id: form.value.comune_nascita_id || null,
    })
    const data = res.data.data
    cfMessages.value = [
      ...data.errors.filter(e => e.field === 'codice_fiscale').map(e => ({ severity: 'error', text: e.message })),
      ...data.warnings.filter(w => w.field === 'codice_fiscale').map(w => ({ severity: 'warn', text: w.message })),
    ]
  } catch {
    cfMessages.value = []
  }
}

async function onValidaPIVA() {
  const piva = (form.value.partita_iva || '').trim()
  if (!fonte.validaCFPIVA || piva.length < 11) { pivaMessages.value = []; return }
  try {
    const res = await fonte.validaCFPIVA({ partita_iva: piva })
    const data = res.data.data
    pivaMessages.value = data.warnings
      .filter(w => w.field === 'partita_iva')
      .map(w => ({ severity: 'warn', text: w.message }))
  } catch {
    pivaMessages.value = []
  }
}
</script>

<template>
  <div class="form-grid">
    <!-- Select tipo soggetto (nascosto se forzato) -->
    <div v-if="!tipoForzato" class="form-field">
      <label>{{ t('common.tipo_soggetto') }} *</label>
      <Select
        v-model="form.tipo_soggetto_dettaglio_id"
        :options="tipiSoggettoFiltrati.items.value"
        :loading="tipiSoggetto.loading.value"
        option-label="descrizione"
        option-value="id"
        option-disabled="_spenta"
        :placeholder="t('common.select_tipo_soggetto')"
        :disabled="disabled"
        :invalid="campiErrati.includes('tipo_soggetto_dettaglio_id')"
      >
        <template #option="{ option }">
          <div>
            <div>{{ option.descrizione }}</div>
            <small v-if="option._motivo" class="app-field-hint">{{ option._motivo }}</small>
          </div>
        </template>
      </Select>
    </div>

    <!-- Sezione PF -->
    <template v-if="isPF">
      <div class="form-grid-2col">
        <div class="form-field">
          <label>{{ t('common.cognome') }} *</label>
          <InputText v-model="form.cognome" :disabled="disabled"
            @blur="form.cognome = capitalizeWords(form.cognome)" />
        </div>
        <div class="form-field">
          <label>{{ t('common.nome') }} *</label>
          <InputText v-model="form.nome" :disabled="disabled"
            @blur="form.nome = capitalizeWords(form.nome)" />
        </div>
      </div>
      <!-- Sesso, data e comune di nascita su una riga (~25/30/45): `flex-basis`
           0 e i pesi danno le proporzioni; senza il sesso (natura che non lo
           prevede) data e comune si dividono la riga negli stessi rapporti. -->
      <div class="form-row-inline">
        <div v-if="showSesso" class="form-field" style="flex: 25 1 0; min-width: 0;">
          <label>{{ t('common.sesso') }}{{ requireSesso ? ' *' : '' }}</label>
          <Select v-model="form.sesso" :options="sessoOptions"
            option-label="label" option-value="value" :disabled="disabled"
            :show-clear="!requireSesso && !disabled"
            :invalid="campiErrati.includes('sesso')" />
        </div>
        <div class="form-field" style="flex: 30 1 0; min-width: 0;">
          <label>{{ t('common.data_nascita') }}</label>
          <InputText v-if="disabled" :model-value="displayDate(form.data_nascita)" disabled />
          <DatePicker v-else v-model="form.data_nascita" :dateFormat="DATE_FORMAT"
            show-icon icon-display="input" show-button-bar :manual-input="true" />
        </div>
        <div class="form-field" style="flex: 45 1 0; min-width: 0;">
          <label>{{ t('common.comune_nascita') }}</label>
          <ComuneAutocomplete v-model="form.comune_nascita_id" :disabled="disabled"
            :initial-item="comuneNascitaItem" />
        </div>
      </div>
    </template>

    <!-- Sezione PG/ENTE -->
    <template v-else>
      <div class="form-field">
        <label>{{ t('common.ragione_sociale') }} *</label>
        <InputText v-model="form.ragione_sociale" :disabled="disabled"
          @blur="form.ragione_sociale = capitalizeFirst(form.ragione_sociale)" />
      </div>
    </template>

    <!-- CF, P.IVA e nazione in una griglia sola: senza la P.IVA (persona fisica)
         la nazione sta accanto al CF, con la P.IVA va alla riga sotto. -->
    <div class="form-grid-2col">
      <div class="form-field">
        <label>{{ t('common.codice_fiscale') }} *</label>
        <div class="app-input-with-action">
          <InputMaiuscolo v-model="form.codice_fiscale" senza-spazi :disabled="disabled || cfDisabled"
            :invalid="campiErrati.includes('codice_fiscale') || cfHaErrore"
            @blur="onValidaCF"
            @keypress="blockNonAlphanumeric" />
          <Button
            v-if="fonte.generaCF && isPF && !cfDisabled"
            :icon="MANAGE_ICONS.GENERA"
            :loading="cfLoading"
            :disabled="!canGeneraCF"
            @click="onGeneraCF"
            :title="t('anagrafiche.soggetti.genera_cf')"
            text
            rounded
            size="small"
            class="app-action-btn"
          />
        </div>
        <Message v-for="(msg, i) in cfMessages" :key="i" :severity="msg.severity" size="small" class="mt-1">
          {{ msg.text }}
        </Message>
      </div>

      <div v-if="showPartitaIva" class="form-field">
        <label>{{ t('common.partita_iva') }} *</label>
        <InputText v-model="form.partita_iva" :disabled="disabled || pivaDisabled"
          :invalid="campiErrati.includes('partita_iva')"
          @blur="onValidaPIVA" />
        <Message v-for="(msg, i) in pivaMessages" :key="i" :severity="msg.severity" size="small" class="mt-1">
          {{ msg.text }}
        </Message>
      </div>

      <div v-if="statiLookup" class="form-field">
        <label>{{ t('anagrafiche.soggetti.stato_id_fiscale') }}</label>
        <Select
          v-model="form.stato_id"
          :options="statiLookup.items.value"
          :loading="statiLookup.loading.value"
          option-label="descrizione"
          option-value="id"
          :placeholder="t('geo.select_stato')"
          :disabled="disabled || statoDisabled"
          :invalid="campiErrati.includes('stato_id')"
          filter
        />
      </div>
    </div>
    <small v-if="mostraMotivoIdFiscale" class="app-field-hint">{{ motivoIdFiscale }}</small>
  </div>
</template>

<!-- Stili .form-grid e .form-field definiti in main.css -->
