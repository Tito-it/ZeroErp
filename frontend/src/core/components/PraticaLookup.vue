<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: scegliere una pratica cercandola per codice, descrizione o soggetto,
//        dentro un'azienda. Il gemello di `BillingAccountLookup`.
import { useI18n } from 'vue-i18n'
import AutoComplete from 'primevue/autocomplete'
import { cercaPratiche } from '../api/pratiche'
import { useAutocompleteRefineHint } from '../composables/useAutocompleteRefineHint'
import { useLookupDisplayModel } from '../composables/useLookupDisplayModel'
import { useServerAutocomplete } from '../composables/useServerAutocomplete'
import { RICERCA } from '../constants'

const props = defineProps({
  // La pratica scelta: `{ id, codice, descrizione, … }`.
  modelValue: { type: Object, default: null },
  // L'azienda in cui cercare: la lista delle pratiche ne vuole una.
  emittenteFiscaleId: { type: Number, default: null },
  invalid: { type: Boolean, default: false },
})
const emit = defineEmits(['update:modelValue'])

const { t } = useI18n()
const { totalCount, mostrati, daAffinare, onResponse } = useAutocompleteRefineHint()

const nome = (p) => [p.codice, p.descrizione || p.tipo_prestazione_descrizione].filter(Boolean).join(' · ') || `#${p.id}`
const modello = useLookupDisplayModel(() => props.modelValue, nome)

const ac = useServerAutocomplete(
  (testo) => cercaPratiche({ emittenteFiscaleId: props.emittenteFiscaleId, testo }),
  {
    minLength: RICERCA.MIN_CARATTERI,
    transform: (res) => res.data.data.results.map(p => ({ ...p, _display: nome(p) })),
    // ⚠️ Una lista paginata: `count` e' il totale, non le righe arrivate.
    onResponse: (res) => {
      const dati = res?.data.data
      onResponse(dati ? { data: { data: { total_count: dati.count, limit: dati.results.length } } } : null)
    },
  },
)
</script>

<template>
  <AutoComplete
    :model-value="modello"
    :suggestions="ac.suggestions.value"
    option-label="_display"
    force-selection
    :invalid="invalid"
    :placeholder="t('core.agenda.pratica_lookup.search_placeholder')"
    :empty-search-message="t('core.agenda.pratica_lookup.no_results')"
    @complete="ac.onSearch"
    @item-select="e => emit('update:modelValue', e.value)"
    @clear="emit('update:modelValue', null)"
  >
    <template #option="{ option }">
      <div class="app-lookup-option">
        <div class="app-lookup-option__primary">{{ nome(option) }}</div>
        <div v-if="option.soggetto_display" class="app-lookup-option__secondary">{{ option.soggetto_display }}</div>
      </div>
    </template>
    <template v-if="daAffinare" #footer>
      <div class="app-lookup-hint">
        {{ t('billing_account.refine_hint', { shown: mostrati, total: totalCount }) }}
      </div>
    </template>
  </AutoComplete>
</template>
