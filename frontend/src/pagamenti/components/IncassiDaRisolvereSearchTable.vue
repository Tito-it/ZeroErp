<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: GLI INCASSI DA RISOLVERE — il denaro registrato che non ha ancora una
//        destinazione (`<ListaConfigurabile codice="pagamenti.incassi_da_risolvere">`).
//
// ⭐ Due situazioni, due gesti: il denaro DA ATTRIBUIRE si ripensa verso la sua
//    fattura; il denaro NON NOSTRO si chiude (restituito o spiegato), o si
//    ripensa se era nostro. I gesti sono quelli del drawer della distinta:
//    stessa fabbrica (`useAzioniRigaRegistrata`), stessi dialoghi.
// ⚠️ «Ripensa» qui e' sempre acceso: la vista tiene gia' le sole righe che si
//    ripensano, e non porta le colonne del motivo.
import { onMounted, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import InputText from 'primevue/inputtext'
import Tag from 'primevue/tag'
import Select from 'primevue/select'

import AccessoBloccatoPanel from '../../core/components/AccessoBloccatoPanel.vue'
import FiltriLista from '../../core/components/FiltriLista.vue'
import ListaConfigStatusTag from '../../core/components/ListaConfigStatusTag.vue'
import ListaConfigurabile from '../../core/components/ListaConfigurabile.vue'
import PageActionsBar from '../../core/components/PageActionsBar.vue'
import ReadonlyBadge from '../../core/components/ReadonlyBadge.vue'
import RowActionsMenu from '../../core/components/RowActionsMenu.vue'
import { useInjectBlocked, useInjectReadonly } from '../../core/composables/useReadonlyMode'
import { useListaConfigurabilePage } from '../../core/composables/useListaConfigurabilePage'
import { useStoreFilterBindings } from '../../core/composables/useStoreFilterBindings'
import { STATUS_ICONS } from '../../core/constants'
import { useAzioniRigaRegistrata } from '../composables/useAzioniRigaContabile'
import { useEtichettePagamenti } from '../etichette'
import { useIncassiDaRisolvereStore } from '../stores/incassiDaRisolvere'
import { SEVERITY_SITUAZIONE_INCASSO } from '../vocabolari'
import ChiudiScartoDialog from './ChiudiScartoDialog.vue'
import RipensaRigaDialog from './RipensaRigaDialog.vue'

const { t } = useI18n()
const store = useIncassiDaRisolvereStore()
const isBlocked = useInjectBlocked()
const isReadonly = useInjectReadonly()

const {
  searchText, onPage, onSort, applyFilters, paginatorProps, tablePage,
  listaRef, dirty, onConfigLoaded, pageActions, perimetroBloccato,
} = useListaConfigurabilePage(store, {
})

const { bindSelect } = useStoreFilterBindings(store, applyFilters)
const { value: situazioneFilter, onChange: onSituazioneChange } = bindSelect('situazione')

const { situazioneIncasso, opzioniSituazioneIncasso } = useEtichettePagamenti()
const opzioniSituazione = opzioniSituazioneIncasso()

// ── azioni di riga ────────────────────────────────────────────────
const ripensaVisible = ref(false)
const chiudiScartoVisible = ref(false)
const rigaInLavoro = ref(null)

// Scopo: la riga nella forma che i dialoghi leggono (quella del drawer della
//        distinta): qui la chiave e' `contabile_riga_id`, e al posto dello
//        stato c'e' la situazione.
const perIlDialogo = (riga) => ({
  ...riga,
  id: riga.contabile_riga_id,
  stato_descrizione: situazioneIncasso(riga.situazione),
})

const { azioniRigaRegistrata } = useAzioniRigaRegistrata({
  onRipensa: (riga) => {
    rigaInLavoro.value = perIlDialogo(riga)
    ripensaVisible.value = true
  },
  onChiudiScarto: (riga) => {
    rigaInLavoro.value = perIlDialogo(riga)
    chiudiScartoVisible.value = true
  },
})

// In sola lettura il gesto non c'e': e' un permesso, si nasconde.
const buildRowActions = (riga) => (isReadonly.value ? [] : azioniRigaRegistrata(riga))

// ⛔ Niente `onActivated` che ricarica: al rientro nella scheda ci pensa gia'
//    `useSearchTable`.
onMounted(() => store.fetchList())
</script>

<template>
  <div class="app-tab-content">
    <AccessoBloccatoPanel v-if="isBlocked" />

    <template v-else>
      <div class="app-page-toolbar">
        <FiltriLista :store="store" :inert="perimetroBloccato">
          <template #sempre>
            <InputText
              v-model="searchText"
              class="app-filter-w-lg"
              :placeholder="t('common.search')"
            />
          </template>
          <Select
            v-model="situazioneFilter"
            class="app-filter-w-md"
            :options="opzioniSituazione"
            option-label="label"
            option-value="value"
            :placeholder="t('pagamenti.incassi_da_risolvere.filtro_situazione')"
            show-clear
            @update:model-value="onSituazioneChange"
          />
        </FiltriLista>
        <PageActionsBar :actions="pageActions">
          <template #suffix>
            <ListaConfigStatusTag :dirty="dirty" />
            <ReadonlyBadge />
          </template>
        </PageActionsBar>
      </div>

      <ListaConfigurabile
        ref="listaRef"
        codice="pagamenti.incassi_da_risolvere"
        data-key="contabile_riga_id"
        :rows="store.items"
        :total="store.totalRecords"
        :loading="store.loading"
        :paginator-options="paginatorProps"
        :page="tablePage"
        :sort-field="paginatorProps.sortField"
        :sort-order="paginatorProps.sortOrder"
        @page="onPage"
        @sort="onSort"
        @config-loaded="onConfigLoaded"
      >
        <!-- Fail-visible: una situazione che i locales non conoscono si vede
             come codice, di colore neutro. -->
        <template #cell-situazione="{ data }">
          <Tag
            :value="situazioneIncasso(data.situazione)"
            :severity="SEVERITY_SITUAZIONE_INCASSO[data.situazione] || 'secondary'"
          />
        </template>

        <template #actions="{ data }">
          <RowActionsMenu :row="data" :actions="buildRowActions(data)" />
        </template>

        <template #empty>
          <div class="app-empty-state">
            <i :class="STATUS_ICONS.TUTTO_OK" />
            <p>{{ t('pagamenti.incassi_da_risolvere.vuoto') }}</p>
          </div>
        </template>
      </ListaConfigurabile>

      <RipensaRigaDialog
        v-model:visible="ripensaVisible"
        :riga="rigaInLavoro"
        :contabile-id="rigaInLavoro?.contabile_id ?? null"
        @ripensata="store.fetchList()"
      />
      <ChiudiScartoDialog
        v-model:visible="chiudiScartoVisible"
        :riga="rigaInLavoro"
        @chiuso="store.fetchList()"
      />
    </template>
  </div>
</template>
