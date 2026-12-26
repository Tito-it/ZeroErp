<script setup>
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// ------------------------------------------------------------
// Scopo: Autocomplete server-side degli OPERATORI, per le schermate in cui chi
// amministra sceglie un utente (nasce coi parametri: la soglia personale di un
// altro utente, D-VS-8). Il valore e' la riga intera: l'id e' `auth_user_id`.
// ⚠️ La lista operatori e' riservata al SUPER_ADMIN: si monta solo per lui. Gli
//    operatori disattivati e gli utenti di prova non si propongono.
// ⭐ `v-model:in-sospeso`: c'e' un testo scritto e nessuna voce scelta dopo. Il
//    valore resta quello di prima, mentre a video si legge altro: chi salva per
//    l'utente scelto deve fermarsi finche' non si sceglie o si svuota.
// ⭐ `con-risorsa-umana`: chi salva la RISORSA UMANA dell'operatore
//    (`risorsa_umana_id` della riga) non propone chi non ne ha una.
import { useI18n } from 'vue-i18n'
import AutoComplete from 'primevue/autocomplete'
import { useServerAutocomplete } from '../composables/useServerAutocomplete'
import { useLookupDisplayModel } from '../composables/useLookupDisplayModel'
import { useAutocompleteRefineHint } from '../composables/useAutocompleteRefineHint'
import { listOperatori } from '../apiCore'

const LIMITE = 20

const { t } = useI18n()
const props = defineProps({
  // La riga dell'operatore: {auth_user_id, username, email, soggetto_cognome,
  // soggetto_nome}; chi ha gia' il nome composto passa `denominazione`.
  modelValue: { type: Object, default: null },
  placeholder: { type: String, default: null },
  disabled: { type: Boolean, default: false },
  inSospeso: { type: Boolean, default: false },
  conRisorsaUmana: { type: Boolean, default: false },
})
const emit = defineEmits(['update:modelValue', 'update:inSospeso'])

const { totalCount, mostrati, daAffinare, onResponse } = useAutocompleteRefineHint()

function nome(o) {
  return o.denominazione || `${o.soggetto_cognome || ''} ${o.soggetto_nome || ''}`.trim()
}
function buildDisplay(o) {
  return [nome(o), o.username].filter(Boolean).join(' · ')
}

const ac = useServerAutocomplete(
  (query) => listOperatori({ search: query, is_active: true, limit: LIMITE }),
  {
    transform: (res) => (res.data.data?.results || [])
      .filter(o => !props.conRisorsaUmana || o.risorsa_umana_id != null)
      .map(o => ({ ...o, _display: buildDisplay(o) })),
    // La lista porta `count`, l'hint legge `total_count` e `limit`.
    onResponse: (res) => onResponse(
      res && { data: { data: { total_count: res.data.data?.count, limit: LIMITE } } },
    ),
  },
)
const displayedModel = useLookupDisplayModel(() => props.modelValue, buildDisplay)

// Scopo: PrimeVue emette il TESTO mentre si scrive e la riga quando si sceglie.
//        Il testo non diventa mai il valore: dice solo che la scelta e' in sospeso.
function onModello(valore) {
  emit('update:inSospeso', typeof valore === 'string' && valore.trim() !== '')
}
</script>

<template>
  <AutoComplete
    :modelValue="displayedModel"
    :suggestions="ac.suggestions.value"
    optionLabel="_display"
    :placeholder="placeholder || t('operatore_lookup.search_placeholder')"
    :disabled="disabled"
    :emptySearchMessage="t('operatore_lookup.no_results')"
    @update:modelValue="onModello"
    @complete="ac.onSearch"
    @item-select="(e) => emit('update:modelValue', e.value)"
    @clear="emit('update:modelValue', null)"
  >
    <template #option="{ option }">
      <div class="app-lookup-option">
        <div class="app-lookup-option__primary"><span>{{ nome(option) || option.username }}</span></div>
        <div class="app-lookup-option__secondary">{{ option.username }}</div>
        <div v-if="option.email" class="app-lookup-option__meta"><span>{{ option.email }}</span></div>
      </div>
    </template>
    <template #footer v-if="daAffinare">
      <div class="app-lookup-hint">
        {{ t('operatore_lookup.refine_hint', { shown: mostrati, total: totalCount }) }}
      </div>
    </template>
  </AutoComplete>
</template>
