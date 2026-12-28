<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: il drawer di una SPECIALIZZAZIONE SEMPLICE di ruolo — vettore, PSP,
//        reseller — in creazione e in modifica. Creazione: il soggetto
//        esistente, il codice (se non lo genera il DB), la descrizione,
//        contatto e indirizzo del ruolo inline; il tutto alla madre del DB in
//        un colpo solo. Modifica: descrizione e attivo (con la data del ritiro
//        per chi si ritira); contatti, indirizzi e conti del ruolo dai badge.
// Note: ⭐ Regola del 2 (D-BE-T13-1 (a), ok Tid 2026-11-30): uno per tutte le
//       specializzazioni semplici, configurato dalle prop (store, tipo ruolo,
//       tabella del codice, prefisso i18n, icona). Le chiavi i18n sotto
//       `prefisso`: `titolo`, `section_soggetto`, `col_codice`,
//       `col_descrizione`, `col_attivo`, `placeholder_codice`, `creato`,
//       `salvato`; facoltativa `col_canali_attivi` (la mostra se il dettaglio
//       porta `canali_attivi`).
//       ⭐ Il RITIRO (brief-db-reseller §6.6.3, ok Tid 2026-12-20) si legge dal
//       dettaglio, come `canali_attivi`: se porta `obsoleto_dal` lo switch
//       diventa il BB `AttivoRitiroCampi` (ritiro programmabile: niente
//       `non-futuro`) e la PATCH il suo delta (`deltaAttivoRitiro`). Chiavi
//       `hint_attivo`, `col_obsoleto_dal`, `hint_ritiro`, `ritirato`.
//       ⭐ L'AZIENDA della riga (il reseller: una riga per soggetto e
//       azienda): in modifica la ragione sociale del dettaglio
//       (`emittente_ragione_sociale`), in sola lettura; in creazione, con
//       `perAzienda`, l'azienda di lavoro, e senza «Salva» resta spento. Il
//       campo e' `NascitaAziendaCampo`, la regola di `useNascitaRuolo`.
//       Chiave `col_emittente_fiscale`.
//       ⛔ Nessuna regola qui: natura ammessa, doppione, descrizione assente,
//       PSP con canali accesi li rifiuta il DB, e il messaggio arriva dal BE.
import { computed, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import InputText from 'primevue/inputtext'
import ToggleSwitch from 'primevue/toggleswitch'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useCodiceField } from '../../core/composables/useCodiceField'
import { useDrawerFormPreserve } from '../../core/composables/useDrawerFormPreserve'
import { useFetchVersion } from '../../core/composables/useFetchVersion'
import { DRAWER_WIDTH } from '../../core/constants'
import { deltaAttivoRitiro } from '../../core/utils/attivoRitiro'
import { parseIsoDate } from '../../core/utils/date'
import AppDrawer from '../../core/components/AppDrawer.vue'
import AttivoRitiroCampi from '../../core/components/AttivoRitiroCampi.vue'
import { useNascitaRuolo } from '../composables/useNascitaRuolo'
import NascitaSoggettoSezione from './NascitaSoggettoSezione.vue'
import SceltaSoggettoResolver from './SceltaSoggettoResolver.vue'
import NascitaAziendaCampo from './NascitaAziendaCampo.vue'
import NascitaRecapitiSezione from './NascitaRecapitiSezione.vue'
import SoggettoPreviewBadges from './SoggettoPreviewBadges.vue'

const props = defineProps({
  visible: Boolean,
  mode: { type: String, default: 'create' },
  itemId: { type: Number, default: null },
  readonly: { type: Boolean, default: false },
  // Lo store della specializzazione (`createCrudStore`).
  store: { type: Object, required: true },
  // `TIPO_RUOLO.*` del ruolo che nasce (il resolver e il picker degli indirizzi).
  tipoRuolo: { type: String, required: true },
  // La tabella in `config.sistema_codici` (schema `anagrafiche`).
  tabellaCodice: { type: String, required: true },
  prefisso: { type: String, required: true },
  icona: { type: String, required: true },
  // La specializzazione nasce per l'azienda di lavoro di chi la crea (il
  // reseller): in creazione si mostra, e senza non si salva.
  perAzienda: { type: Boolean, default: false },
})

const emit = defineEmits(['update:visible', 'saved', 'cancelled'])

const { t } = useI18n()
const { execute, loading, campiErrati } = useApiHandler()
// Senza soggetto la creazione non ha niente da creare: annullata la ricerca
// aperta all'avvio, il drawer si chiude (D-BE-T13-5 (a)).
const nascita = useNascitaRuolo(props.tipoRuolo, {
  onAbbandono: () => emit('update:visible', false), perAzienda: props.perAzienda,
})
const codiceField = useCodiceField('anagrafiche', props.tabellaCodice)

const isEdit = computed(() => props.mode === 'edit')
const k = (chiave) => `${props.prefisso}.${chiave}`

const formVuoto = () => ({ codice: null, descrizione: null, attivo: true, obsoleto_dal: null })
const form = ref(formVuoto())
const detail = ref(null)

// Il dettaglio dice se la specializzazione si ritira con una data.
const conRitiro = computed(() => isEdit.value && !!detail.value && 'obsoleto_dal' in detail.value)

const formSalvato = computed(() => ({ ...form.value, ...nascita.fotografia() }))
const { fissa, modificato, chiudiConConferma } = useDrawerFormPreserve(
  formSalvato, { visibile: () => props.visible },
)

// ⚠️ Anche su `mode` e id: dopo la creazione il padre riapre in modifica col
//    drawer gia' visibile (`useDrawerSavedListRefresh` → `editRow`).
// ⚠️ Da una scheda all'altra (/verifica 2026-12-27): il form si svuota PRIMA
//    della lettura e una risposta in ritardo si scarta (`useFetchVersion`).
//    Senza, chiusa la scheda di A e aperta quella di B, i dati di A restavano
//    a video (o ci tornavano) e il Salva li scriveva su B. Finche' il
//    dettaglio non c'e' il Salva e' spento; se non si legge, l'errore va in toast.
const dettaglioFv = useFetchVersion()
watch([() => props.visible, () => props.mode, () => props.itemId], async ([visibile]) => {
  const v = dettaglioFv.tag()
  if (!visibile) return
  if (!codiceField.loaded.value) codiceField.load()
  nascita.reset()
  detail.value = null
  form.value = formVuoto()
  if (isEdit.value && props.itemId) {
    fissa()
    const d = await execute(() => props.store.fetchDetail(props.itemId))
    if (!dettaglioFv.isCurrent(v) || !d) return
    detail.value = d
    form.value = {
      codice: d.codice,
      descrizione: d.descrizione,
      attivo: d.attivo,
      obsoleto_dal: parseIsoDate(d.obsoleto_dal ?? null),
    }
  } else {
    nascita.avvia()
  }
  fissa()
})

// Scopo: in modifica, le sole chiavi cambiate: spegnere un PSP passa dal suo
//        guard solo quando `attivo` cambia davvero. Con il ritiro, `attivo` e
//        `obsoleto_dal` dal delta del BB (la data confrontata come giorno).
function payloadModifica() {
  const d = detail.value
  const p = {}
  if ((form.value.descrizione ?? '') !== (d.descrizione ?? '')) p.descrizione = form.value.descrizione
  if (conRitiro.value) {
    Object.assign(p, deltaAttivoRitiro(form.value, {
      attivo: d.attivo, obsoleto_dal: d.obsoleto_dal ?? null,
    }))
  } else if (form.value.attivo !== d.attivo) {
    p.attivo = form.value.attivo
  }
  return p
}

async function onSave() {
  if (isEdit.value) {
    // ⭐ Senza modifiche «Salva» chiude, senza chiamare il backend: la PATCH
    //    vuota e' un 400 (D-BE-T13-4 (a), Tid 2026-11-30 — come nei fornitori,
    //    «Salva» in modifica e' sempre acceso).
    const payload = payloadModifica()
    if (Object.keys(payload).length === 0) {
      emit('update:visible', false)
      return
    }
    const result = await execute(
      () => props.store.update(props.itemId, payload),
      { successMessage: t(k('salvato')) },
    )
    if (result !== null) { fissa(); emit('saved', result) }
    return
  }
  if (!nascita.contattoValido()) return
  if (!nascita.soggetto.value) return
  const payload = { ...nascita.payload(), descrizione: form.value.descrizione }
  if (codiceField.isEditable.value && form.value.codice) payload.codice = form.value.codice.trim()
  const result = await execute(
    () => props.store.create(payload),
    { successMessage: t(k('creato')) },
  )
  if (result !== null) { fissa(); emit('saved', result) }
}

// ⚠️ In modifica «Salva» e' SEMPRE acceso, letto il dettaglio (D-BE-T13-4 (a), Tid 2026-11-30):
//    fino a quel giorno si accendeva solo con una modifica, e dopo la nascita
//    il drawer si riapriva in modifica col pulsante grigio — sembrava che la
//    creazione non fosse andata. Senza modifiche `onSave` chiude.
const canSave = computed(() =>
  isEdit.value
    ? !!detail.value
    : (!!nascita.soggetto.value && !nascita.motivoPermesso.value && !nascita.senzaAzienda.value))
</script>

<template>
  <!-- In creazione il drawer si apre dopo la scelta del soggetto: prima si
       vede la sola ricerca (`nascita.inAttesa`, D-BE-T13-5). -->
  <AppDrawer
    :visible="props.visible && !nascita.inAttesa.value"
    :title="t(k('titolo'))"
    :icon="props.icona"
    :action="isEdit ? t('common.edit') : t('common.new')"
    :width="DRAWER_WIDTH.STANDARD"
    :modificato="modificato"
    :conferma-uscita="chiudiConConferma"
    :loading="loading"
    :readonly="props.readonly"
    :save-disabled="!canSave"
    @update:visible="(v) => emit('update:visible', v)"
    @cancel="emit('cancelled')"
    @save="onSave"
  >
    <div class="form-grid">
      <NascitaSoggettoSezione
        v-if="!isEdit || detail"
        :nascita="nascita"
        :soggetto-del-ruolo="isEdit ? detail : null"
        :titolo="t(k('section_soggetto'))"
      />

      <template v-if="isEdit ? !!detail : !!nascita.soggetto.value">
        <div class="form-grid-2col">
          <div v-if="isEdit || codiceField.isEditable.value" class="form-field">
            <label>{{ t(k('col_codice')) }}</label>
            <InputText
              v-model="form.codice"
              class="app-codice-input"
              :disabled="isEdit"
              :placeholder="isEdit ? null : t(k('placeholder_codice'))"
              :invalid="campiErrati.includes('codice')"
            />
          </div>
          <div v-if="isEdit && !conRitiro" class="form-field">
            <label>{{ t(k('col_attivo')) }}</label>
            <!-- Lo switch da solo, come negli altri drawer: dentro
                 `app-input-with-action` il primo figlio si allarga (flex: 1)
                 e lo switch prendeva meta' riga. -->
            <ToggleSwitch
              v-model="form.attivo"
              input-id="specializzazione-attivo"
              :disabled="props.readonly"
              :invalid="campiErrati.includes('attivo')"
            />
          </div>
        </div>
        <div class="form-field">
          <label>{{ t(k('col_descrizione')) }} *</label>
          <InputText
            v-model="form.descrizione"
            :invalid="campiErrati.includes('descrizione')"
          />
        </div>
        <AttivoRitiroCampi
          v-if="conRitiro"
          v-model:attivo="form.attivo"
          v-model:obsoleto-dal="form.obsoleto_dal"
          :ritirato="detail.ritirato"
          :disabled="props.readonly"
          :campi-errati="campiErrati"
          :etichetta-attivo="t(k('col_attivo'))"
          :hint-attivo="t(k('hint_attivo'))"
          :etichetta-ritiro="t(k('col_obsoleto_dal'))"
          :hint-ritiro="t(k('hint_ritiro'))"
          :etichetta-ritirato="t(k('ritirato'))"
        />
        <NascitaAziendaCampo
          :nascita="nascita"
          :dettaglio="isEdit ? detail : null"
          :etichetta="t(k('col_emittente_fiscale'))"
        />
        <div v-if="isEdit && detail.canali_attivi !== undefined" class="form-field">
          <label>{{ t(k('col_canali_attivi')) }}</label>
          <span>{{ detail.canali_attivi }}</span>
          <small class="app-text-muted">{{ t(k('canali_attivi_nota')) }}</small>
        </div>

        <NascitaRecapitiSezione v-if="!isEdit" :nascita="nascita" :campi-errati="campiErrati" />
      </template>
    </div>

    <SoggettoPreviewBadges
      v-if="!isEdit && nascita.soggetto.value"
      :soggetto-id="nascita.soggetto.value.id"
      preview
    />
    <SoggettoPreviewBadges
      v-else-if="isEdit && detail"
      :soggetto-ruolo-id="detail.soggetto_ruolo_id"
    />
  </AppDrawer>

  <!-- La ricerca del soggetto, accanto al drawer: dentro non si aprirebbe a
       drawer chiuso. -->
  <SceltaSoggettoResolver v-if="!isEdit" :scelta="nascita" />
</template>
