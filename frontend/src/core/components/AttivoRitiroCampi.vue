<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: I DUE CAMPI «Attivo» e «Ritirato dal» di un'anagrafica che si ritira,
//        uno accanto all'altro: l'interruttore, il calendario e il tag
//        «Ritirato» di chi lo e' gia'.
//
// Estratto il 2026-12-11 (regola del 2, ok Tid): era scritto uguale nei drawer
// di magazzino e ubicazione, e con una data anche futura in quello
// dell'emittente.
//
// ⭐ Stanno INSIEME perche' una voce usata non si spegne, si ritira: il DB
//    rifiuta lo spegnimento con 409 `E_ATTIVO_BLOCK_SI_RITIRA` e
//    `fields: ['obsoleto_dal']`, e il campo della data si accende in rosso
//    (`campiErrati`) proprio accanto all'interruttore appena toccato.
// ⭐ `ritirato` lo dice il DB (`script.fn_e_obsoleto`, alla data operativa):
//    qui non si confrontano date.
// ⭐ `nonFuturo` ferma il calendario a oggi, per cio' che si ritira solo da
//    vuoto (magazzino, ubicazione: `E_MAG_RITIRO_DATA_FUTURA`). Senza, il
//    ritiro si puo' programmare (l'emittente). La regola resta del DB.
// ⚠️ I testi li passa il drawer, gia' tradotti: dicono CHE COSA si ritira e
//    con quali conseguenze, e le chiavi i18n restano del suo dominio.
// ⚠️ Il PATCH per delta e' di `deltaAttivoRitiro` (`core/utils/attivoRitiro`).
import { computed } from 'vue'
import DatePicker from 'primevue/datepicker'
import Tag from 'primevue/tag'
import ToggleSwitch from 'primevue/toggleswitch'

import { DATE_FORMAT } from '../constants'
import { oggiAziendale } from '../utils/date'

const attivo = defineModel('attivo', { type: Boolean, default: true })
// `Date` o null (`parseIsoDate` del dettaglio); una stringa mentre si digita una
// data a mano: se resta storta la respinge il backend.
const obsoletoDal = defineModel('obsoletoDal', { type: [Date, String], default: null })

const props = defineProps({
  etichettaAttivo: { type: String, required: true },
  hintAttivo: { type: String, default: '' },
  etichettaRitiro: { type: String, required: true },
  hintRitiro: { type: String, default: '' },
  etichettaRitirato: { type: String, required: true },
  // La voce e' ritirata alla data operativa (`ritirato` del dettaglio).
  ritirato: { type: Boolean, default: false },
  // `false` in creazione: niente nasce ritirato.
  conRitiro: { type: Boolean, default: true },
  // Il calendario si ferma a oggi.
  nonFuturo: { type: Boolean, default: false },
  disabled: { type: Boolean, default: false },
  // I campi rifiutati dal backend (`campiErrati` di `useApiHandler`).
  campiErrati: { type: Array, default: () => [] },
})

// Il corpo di un drawer si monta a ogni apertura: «oggi» e' quello di adesso.
const oggi = oggiAziendale()
const dataMassima = computed(() => (props.nonFuturo ? oggi : undefined))
</script>

<template>
  <div class="form-grid-2col">
    <div class="form-field">
      <label>{{ etichettaAttivo }}</label>
      <ToggleSwitch v-model="attivo" :disabled="disabled" :invalid="campiErrati.includes('attivo')" />
      <small v-if="hintAttivo" class="app-text-muted">{{ hintAttivo }}</small>
    </div>
    <div v-if="conRitiro" class="form-field">
      <label>
        {{ etichettaRitiro }}
        <Tag v-if="ritirato" class="ml-05" :value="etichettaRitirato" severity="warn" />
      </label>
      <DatePicker
        v-model="obsoletoDal"
        :date-format="DATE_FORMAT"
        show-icon
        show-button-bar
        :max-date="dataMassima"
        :disabled="disabled"
        :invalid="campiErrati.includes('obsoleto_dal')"
      />
      <small v-if="hintRitiro" class="app-text-muted">{{ hintRitiro }}</small>
    </div>
  </div>
</template>
