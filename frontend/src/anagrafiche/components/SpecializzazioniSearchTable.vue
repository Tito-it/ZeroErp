<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: la lista di una SPECIALIZZAZIONE SEMPLICE di ruolo — vettori, PSP,
//        reseller —
//        su `<ListaConfigurabile>`: ricerca, filtro «attivo», export, e nel
//        kebab apri, «Disattiva»/«Riattiva» (`useAzioniAttivo`) e i
//        sotto-drawer del ruolo (soggetto, contatti, indirizzi, conti).
// Note: ⭐ Regola del 2 (D-BE-T13-1 (a), ok Tid 2026-11-30): una per tutte le
//       specializzazioni semplici, configurata dalle prop. Le chiavi i18n sotto
//       `prefisso`: `search_placeholder`, `nuovo`, e il contratto di
//       `useAzioniAttivo` (`conferma_disattiva_title`, `conferma_disattiva`,
//       `conferma_riattiva_title`, `conferma_riattiva`, `esito_disattiva`,
//       `esito_riattiva`).
//       ⭐ Il rifiuto dello spegnimento e' del DB (il PSP con canali accesi,
//       `E_PSP_ENTI_INCASSO_ATTIVI`): il kebab chiede conferma e lascia
//       parlare il backend.
import { onMounted } from 'vue'
import { useI18n } from 'vue-i18n'
import InputText from 'primevue/inputtext'
import Select from 'primevue/select'
import AccessoBloccatoPanel from '../../core/components/AccessoBloccatoPanel.vue'
import AttivoTag from '../../core/components/AttivoTag.vue'
import ExportDialog from '../../core/components/ExportDialog.vue'
import FiltriLista from '../../core/components/FiltriLista.vue'
import ListaConfigStatusTag from '../../core/components/ListaConfigStatusTag.vue'
import ListaConfigurabile from '../../core/components/ListaConfigurabile.vue'
import PageActionsBar from '../../core/components/PageActionsBar.vue'
import ReadonlyBadge from '../../core/components/ReadonlyBadge.vue'
import RowActionsMenu from '../../core/components/RowActionsMenu.vue'
import SearchHint from '../../core/components/SearchHint.vue'
import { useAzioniAttivo } from '../../core/composables/useAzioniAttivo'
import { useListaConfigurabilePage } from '../../core/composables/useListaConfigurabilePage'
import { useFigliSoggetto } from '../composables/useFigliSoggetto'
import { useInjectBlocked, useInjectReadonly } from '../../core/composables/useReadonlyMode'
import { useStoreFilterBindings } from '../../core/composables/useStoreFilterBindings'
import { useTabFreshness } from '../../core/composables/useTabFreshness'
import { MANAGE_ICONS } from '../../core/constants'
import { buildAttivoOptions } from '../../core/utils/options'
import { useAzioniSottoDrawerRuolo } from '../composables/useAzioniSottoDrawerRuolo'

const props = defineProps({
  // Lo store della specializzazione (`createCrudStore`).
  store: { type: Object, required: true },
  // Il codice della lista a catalogo (`anagrafiche.vettori`, `pagamenti.psp`).
  codice: { type: String, required: true },
  // Il client dell'export (blob).
  exportFn: { type: Function, required: true },
  // L'entita' di tab (`TAB_ENTITIES.*`) per la freschezza fra le schede.
  tabEntity: { type: String, required: true },
  prefisso: { type: String, required: true },
})

const emit = defineEmits(['new', 'row-click', 'soggetto', 'contatti', 'indirizzi', 'conti-bancari'])
const { azioniSottoDrawer } = useAzioniSottoDrawerRuolo(emit)
const { t } = useI18n()
const isBlocked = useInjectBlocked()
const isReadonly = useInjectReadonly()
const k = (chiave) => `${props.prefisso}.${chiave}`

const { motivoNascita } = useFigliSoggetto()
const {
  searchText, onPage, onSort, applyFilters, paginatorProps, tablePage,
  listaRef, dirty,
  exportDialogVisible, exportLoading, onExportConfirm, onConfigLoaded,
  pageActions, perimetroBloccato, mostraLista, mostraSearchHint,
} = useListaConfigurabilePage(props.store, {
  exportFn: props.exportFn,
  // La lista che si sta guardando, dalla sede unica dello store.
  getExportParams: (formato) => ({ formato, ...props.store.paramsFiltro() }),
  newTooltipKey: k('nuovo'),
  // La nascita scrive anche indirizzi e contatti: senza permesso su di loro
  // «Nuovo» e' spento col motivo (D-SO-17).
  newMotivo: motivoNascita,
  onNew: () => emit('new'),
})

const { bindSelect } = useStoreFilterBindings(props.store, applyFilters)
const { value: attivoFilter, onChange: onAttivoChange } = bindSelect('attivo')
const attivoOptions = buildAttivoOptions(t)

const { azioniAttivo } = useAzioniAttivo(props.store, { prefisso: props.prefisso })

function onRowClick(data) { emit('row-click', data) }

// Scopo: il kebab di riga: aprire, spegnere o riaccendere, e i sotto-drawer
//        del ruolo. Il conto bancario si spegne se l'oggetto e' BLOCCATO.
function buildRowActions(data) {
  return [
    {
      key: 'apri',
      label: t(isReadonly.value ? 'common.view' : 'common.edit'),
      icon: isReadonly.value ? MANAGE_ICONS.INSPECT : MANAGE_ICONS.EDIT,
      allowWhenInactive: true,
      command: () => emit('row-click', data),
    },
    ...azioniAttivo(data),
    ...azioniSottoDrawer(data),
  ]
}

useTabFreshness(props.store, props.tabEntity)
// Al montaggio si chiede sempre la lista: se caricare lo decide il cancello
// dello store (parte vuota senza ricerca ne' filtri). Fino al 2026-12-08 si
// caricava solo con una ricerca: con gli ultimi filtri della pagina (D8 di
// brief-fe-content-tab-piu-schede-stessa-pagina) una pagina riaperta con un
// filtro e senza testo restava vuota, col filtro a video.
onMounted(() => {
  props.store.fetchList()
})
</script>

<template>
  <div class="app-tab-content">
    <AccessoBloccatoPanel v-if="isBlocked" />

    <template v-else>
      <div class="app-page-toolbar">
        <FiltriLista :store="props.store" :inert="perimetroBloccato">
          <template #sempre>
            <InputText
              v-model="searchText"
              class="app-filter-w-lg"
              :placeholder="t(k('search_placeholder'))"
            />
          </template>
          <Select
            v-model="attivoFilter"
            class="app-filter-w-sm"
            :options="attivoOptions"
            option-label="label"
            option-value="value"
            :placeholder="t(k('col_attivo'))"
            @change="onAttivoChange"
          />
        </FiltriLista>
        <PageActionsBar :actions="pageActions">
          <template #suffix>
            <ListaConfigStatusTag :dirty="dirty" />
            <ReadonlyBadge />
          </template>
        </PageActionsBar>
      </div>

      <SearchHint v-if="mostraSearchHint" />

      <ListaConfigurabile
        ref="listaRef"
        v-show="mostraLista"
        :codice="props.codice"
        :rows="props.store.items"
        :total="props.store.totalRecords"
        :loading="props.store.loading"
        :paginator-options="paginatorProps"
        :page="tablePage"
        :sort-field="paginatorProps.sortField"
        :sort-order="paginatorProps.sortOrder"
        @page="onPage"
        @sort="onSort"
        @row-click="onRowClick"
        @config-loaded="onConfigLoaded"
      >
        <template #cell-attivo="{ data }">
          <AttivoTag :active="data.attivo" />
        </template>
        <template #actions="{ data }">
          <RowActionsMenu :row="data" :actions="buildRowActions(data)" />
        </template>
      </ListaConfigurabile>
    </template>

    <ExportDialog
      v-model:visible="exportDialogVisible"
      :loading="exportLoading"
      @export="onExportConfirm"
    />
  </div>
</template>
