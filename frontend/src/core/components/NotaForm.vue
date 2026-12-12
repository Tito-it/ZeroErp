<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: il form di UNA nota (crea / modifica), montato da `NoteDrawer` nello
//        slot `#form` di `ListaConFormInline`. Estratto dal corpo di
//        `NoteDrawer` il 2026-10-31, quando la lista delle note e' passata al
//        BB (brief-db-liste-datatable-grezze-secondo-giro riga 3): il form e'
//        quello di prima, spostato.
// Default applicativi minimi: anchor_tipo lo governa il BE (lo deriva da
// target_riga_id: DOCUMENTO vs RIGA). La lingua di partenza e' il parametro
// NOTE_DEFAULT_LINGUA (pre-compilata in creazione).
// ⭐ LA POSIZIONE (2026-12-09, §7 riga 3 di brief-db-righe-documento-posizione-
//    descrizione-note): con `scegliePosizione` l'operatore sceglie dove sta la
//    nota — di riga sopra o sotto la riga, di testata in intestazione, in
//    sezione o a pie' di pagina — e la si manda; senza, decide il BE (HEADER /
//    AFTER). Le opzioni seguono la riga scelta: cambiando riga la posizione
//    torna al default di quell'aggancio.
// ⭐ `rigaIniziale`: in creazione la nota nasce gia' sulla riga (il drawer
//    aperto da «Note della riga»).
// ⭐ Espone la sua fotografia (`modificato`, `chiudiConConferma`): il BB la
//    registra (D-13) e chiede prima di cambiare nota o chiudere il drawer.
import { computed, onMounted, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import Select from 'primevue/select'
import Textarea from 'primevue/textarea'
import ToggleSwitch from 'primevue/toggleswitch'

import { fetchParameterDefaults, lookupCodici } from '../apiCore'
import { useApiHandler } from '../composables/useApiHandler'
import { useDrawerFormPreserve } from '../composables/useDrawerFormPreserve'
import FormFooter from './FormFooter.vue'
import LookupSelect from './LookupSelect.vue'

const props = defineProps({
  // La nota in modifica; `null` in creazione.
  riga: { type: Object, default: null },
  // Il CRUD delle note del padre (`makeNotesApi(...)`).
  apiClient: { type: Object, required: true },
  // Il select «Riga» (note di riga): visibile se ci sono opzioni.
  supportsRiga: { type: Boolean, default: false },
  righeOptions: { type: Array, default: () => [] },
  // Il select «Posizione» (vedi la testata). Lo accende chi ha le posizioni
  // del documento (le note di vendita).
  scegliePosizione: { type: Boolean, default: false },
  // La riga su cui nasce una nota NUOVA (`target_riga_id`), o null.
  rigaIniziale: { type: Number, default: null },
})
const emit = defineEmits(['saved', 'cancel'])

const { t } = useI18n()
const { execute, loading: saveLoading, campiErrati } = useApiHandler()

const inModifica = computed(() => props.riga != null)

// Le posizioni di una nota, per aggancio: il vocabolario del CHECK di
// `vendite.note.posizione` (COMMENT di 20261208-57). Il primo e' il default.
const POSIZIONI_DOCUMENTO = ['HEADER', 'SEZIONE', 'FOOTER']
const POSIZIONI_RIGA = ['AFTER', 'BEFORE']
// ⚠️ La testa di un kit in fattura (`KIT`) non ha una riga in tabella, ma la sua
//    nota sta sopra o sotto di lei: le posizioni sono quelle di riga.
const suKit = props.riga?.anchor_tipo === 'KIT'
const posizioniDi = (rigaId) => (rigaId != null || suKit ? POSIZIONI_RIGA : POSIZIONI_DOCUMENTO)
// Con `rigaIniziale` il form e' quello di «Note della riga»: la riga e' gia'
// decisa, e il select non c'e' (togliendo la riga la nota finirebbe sul
// documento, che non e' cio' che si e' aperto).
const canSelectRiga = computed(
  () => props.supportsRiga && props.rigaIniziale == null && props.righeOptions.length > 0,
)

function formDa(n) {
  return n
    ? {
        testo_md: n.testo_md || n.testo || '',
        id_stile: n.id_stile ?? null,
        id_lingua: n.id_lingua ?? null,
        target_riga_id: n.target_riga_id ?? null,
        posizione: n.posizione ?? posizioniDi(n.target_riga_id ?? null)[0],
        in_stampa: n.in_stampa !== false,
      }
    : {
        testo_md: '', id_stile: null, id_lingua: null,
        target_riga_id: props.rigaIniziale,
        posizione: posizioniDi(props.rigaIniziale)[0],
        in_stampa: true,
      }
}

const form = ref(formDa(props.riga))

const opzioniPosizione = computed(() => posizioniDi(form.value.target_riga_id).map((p) => ({
  value: p, label: t(`note.posizione.${p}`),
})))
// Cambiando riga (solo in creazione) la posizione resta coerente coll'aggancio.
watch(() => form.value.target_riga_id, (rigaId) => {
  if (!posizioniDi(rigaId).includes(form.value.posizione)) form.value.posizione = posizioniDi(rigaId)[0]
})
// Il form vive solo aperto: la fotografia si fissa alla nascita.
const { fissa, modificato, chiudiConConferma } = useDrawerFormPreserve(form, { visibile: () => true })

// Cache del default `id_lingua` risolto da parametro sistema (per istanza del
// form, com'era nel drawer). Pattern 2 chiamate:
// parametro NOTE_DEFAULT_LINGUA (codice_iso) -> lookup config.lingue per l'id;
// lookupCodici sfrutta la cache globale del LookupSelect.
let _defaultLinguaIdCache = null

async function resolveDefaultLinguaId() {
  if (_defaultLinguaIdCache !== null) return _defaultLinguaIdCache
  try {
    const r = await fetchParameterDefaults(['NOTE_DEFAULT_LINGUA'])
    const codiceIso = r.data?.data?.NOTE_DEFAULT_LINGUA
    if (!codiceIso) return null
    const res = await lookupCodici('config.lingue', { search: codiceIso })
    const match = (res.data?.data?.results || []).find(
      l => l.codice === codiceIso || l.codice_interno === codiceIso,
    )
    _defaultLinguaIdCache = match?.id ?? null
    return _defaultLinguaIdCache
  } catch {
    return null
  }
}

onMounted(async () => {
  fissa()
  if (inModifica.value) return
  // Pre-fill lingua dal parametro (best-effort): il BE applica comunque il
  // fallback al salvataggio se id_lingua e' null.
  const linguaId = await resolveDefaultLinguaId()
  if (linguaId != null && !inModifica.value) {
    // Il default arriva dopo: rientra nella fotografia solo se l'utente non
    // ha ancora toccato niente (altrimenti fisseremmo anche le sue modifiche).
    const intatto = !modificato.value
    form.value.id_lingua = linguaId
    if (intatto) fissa()
  }
})

const canSave = computed(() =>
  (form.value.testo_md || '').trim().length > 0 && form.value.id_stile != null,
)

// Scopo: persistenza. PATCH in modifica, create in creazione.
async function onSave() {
  if (!canSave.value) return
  const payload = {
    testo_md: form.value.testo_md,
    id_stile: form.value.id_stile,
    in_stampa: form.value.in_stampa,
  }
  if (props.scegliePosizione) payload.posizione = form.value.posizione
  // id_lingua opzionale: NULL in create = fallback BE `NOTE_DEFAULT_LINGUA`.
  if (form.value.id_lingua != null) payload.id_lingua = form.value.id_lingua
  // target_riga_id solo in create (il BE lo rifiuta in PATCH).
  if (!inModifica.value && form.value.target_riga_id != null) {
    payload.target_riga_id = form.value.target_riga_id
  }
  const result = await execute(
    inModifica.value
      ? () => props.apiClient.updateNota(props.riga.id, payload)
      : () => props.apiClient.createNota(payload),
    { successMessage: t('note.saved') },
  )
  if (result === null) return
  fissa()
  emit('saved', result)
}

// Annulla: con modifiche chiede conferma.
const annulla = () => chiudiConConferma(() => emit('cancel'))

defineExpose({ modificato, chiudiConConferma })
</script>

<template>
  <div class="form-grid">
    <div class="form-grid-2col">
      <div class="form-field" v-if="canSelectRiga">
        <label>{{ t('note.field_riga') }}</label>
        <Select
          v-model="form.target_riga_id"
          :options="righeOptions"
          option-label="label" option-value="value"
          :placeholder="t('note.placeholder_riga_doc')"
          :disabled="inModifica"
          show-clear
          :invalid="campiErrati.includes('target_riga_id')"
        />
      </div>
      <div class="form-field" v-if="scegliePosizione">
        <label>{{ t('note.field_posizione') }}</label>
        <Select
          v-model="form.posizione"
          :options="opzioniPosizione"
          option-label="label" option-value="value"
          :invalid="campiErrati.includes('posizione')"
        />
      </div>
      <div class="form-field">
        <label>{{ t('note.field_stile') }} *</label>
        <LookupSelect
          v-model="form.id_stile"
          rel="config.note_stili"
          :placeholder="t('note.placeholder_stile')"
        />
      </div>
    </div>
    <div class="form-grid-2col">
      <div class="form-field">
        <label>{{ t('note.field_lingua') }}</label>
        <LookupSelect
          v-model="form.id_lingua"
          rel="config.lingue"
          :placeholder="t('note.placeholder_lingua')"
          show-code
          show-clear
        />
      </div>
    </div>
    <div class="form-field">
      <label>{{ t('note.field_testo') }} *</label>
      <Textarea
        v-model="form.testo_md" rows="6" auto-resize
        :placeholder="t('note.placeholder_testo')"
        :invalid="campiErrati.includes('testo_md')"
      />
    </div>
    <!-- Un flag solo (D-RD-21, 2026-12-08): a video la nota si vede sempre,
         `in_stampa` dice se esce sul documento stampato. -->
    <div class="form-field form-field-inline">
      <label>{{ t('note.field_in_stampa') }}</label>
      <ToggleSwitch v-model="form.in_stampa" :invalid="campiErrati.includes('in_stampa')" />
    </div>
  </div>

  <FormFooter :loading="saveLoading" :disabled="!canSave" @save="onSave" @cancel="annulla" />
</template>

<style scoped>
.form-field-inline {
  flex-direction: row;
  align-items: center;
  gap: 0.5rem;
}
</style>
