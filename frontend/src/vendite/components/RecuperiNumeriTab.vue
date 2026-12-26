<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: LA TRACCIA DEI RECUPERI DI NUMERI — chi ha liberato quali numeri di
//        fattura, su quale registro, quando e con quale motivo. Lista
//        configurabile `vendite.recuperi_numeri`
//        (brief-db-fattura-numerata-non-inviata §13.2 K-20, §13.6).
//
// ⭐ Le RIGHE sono in sola lettura: un recupero e' un fatto avvenuto, non si
//    corregge e non si annulla. Niente azioni di riga, niente drawer.
// ⭐ Il pulsante «Recupera numeri» (Tid, 2026-12-25) apre il GESTO facendo
//    scegliere registro e contatore; dalla riga del contatore, nel drawer del
//    registro, resta com'era. La procedura e' di amministrazione e arriva dal
//    punto di estensione: `vendite -> amministrazione` non e' un arco ammesso.
// ⚠️ Nessun filtro oltre la ricerca: il contratto BE non ne dichiara altri.
import { onMounted } from 'vue'
import { useI18n } from 'vue-i18n'
import InputText from 'primevue/inputtext'

import AccessoBloccatoPanel from '../../core/components/AccessoBloccatoPanel.vue'
import EstensioneDrawerHost from '../../core/components/EstensioneDrawerHost.vue'
import ExportDialog from '../../core/components/ExportDialog.vue'
import FiltriLista from '../../core/components/FiltriLista.vue'
import ListaConfigStatusTag from '../../core/components/ListaConfigStatusTag.vue'
import ListaConfigurabile from '../../core/components/ListaConfigurabile.vue'
import PageActionsBar from '../../core/components/PageActionsBar.vue'
import { useAzioniEstese } from '../../core/composables/useAzioniEstese'
import { useListaConfigurabilePage } from '../../core/composables/useListaConfigurabilePage'
import { useNotify } from '../../core/composables/useNotify'
import { useInjectBlocked } from '../../core/composables/useReadonlyMode'
import { STATUS_ICONS } from '../../core/constants'
import { PUNTI_ESTENSIONE } from '../../core/estensioni'
import { extractApiError } from '../../core/utils/apiError'
import { exportRecuperiNumeri } from '../api/recuperiNumeri'
import { useRecuperiNumeriStore } from '../stores/recuperiNumeri'

const { t } = useI18n()
const notify = useNotify()
const store = useRecuperiNumeriStore()
const isBlocked = useInjectBlocked()

const {
  voci: azioniEstese, aperto: dialogEsteso, impostaVisibile: visibileEsteso,
} = useAzioniEstese(PUNTI_ESTENSIONE.RECUPERI_NUMERI_AZIONI)

const {
  searchText, onPage, onSort, paginatorProps, tablePage,
  listaRef, dirty, exportDialogVisible, exportLoading, onExportConfirm,
  onConfigLoaded, pageActions, perimetroBloccato,
} = useListaConfigurabilePage(store, {
  exportFn: exportRecuperiNumeri,
  // L'export segue la lista a video — ricerca e ordinamento — dalla sede
  // unica dello store (`paramsFiltro`).
  getExportParams: (formato) => ({ formato, ...store.paramsFiltro() }),
  // Pulsante con l'etichetta, come «Nuovo». Il permesso lo porta la voce
  // (`action`); in sola lettura si nasconde.
  extraActions: () => azioniEstese({ ricarica: load }).map((v) => ({
    ...v, kind: 'primary', hideWhenReadonly: true,
  })),
})

// Scopo: carica la lista con toast d'errore (fail-visible: lo store propaga).
async function load() {
  try {
    await store.fetchList()
  } catch (err) {
    notify.error(extractApiError(err, t('common.error')))
  }
}

onMounted(load)
</script>

<template>
  <div class="app-tab-content">
    <AccessoBloccatoPanel v-if="isBlocked" />

    <template v-else>
      <div class="app-page-toolbar">
        <FiltriLista :store="store" :inert="perimetroBloccato">
          <!-- La ricerca: colonne dal catalogo (`ricerca_full`), sotto 3
               caratteri il termine non filtra; l'export porta la stessa
               `search`. -->
          <template #sempre>
            <InputText
              v-model="searchText"
              class="app-filter-w-lg"
              :placeholder="t('common.search')"
            />
          </template>
        </FiltriLista>
        <PageActionsBar :actions="pageActions">
          <template #suffix>
            <ListaConfigStatusTag :dirty="dirty" />
          </template>
        </PageActionsBar>
      </div>

      <!-- Colonne, ordine, visibilita' e formati dal catalogo
           `vendite.recuperi_numeri`: nessuna cella ha un rendering proprio. -->
      <ListaConfigurabile
        ref="listaRef"
        codice="vendite.recuperi_numeri"
        data-key="recupero_id"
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
        <template #empty>
          <div class="app-empty-state">
            <i :class="STATUS_ICONS.VUOTO" />
            <p>{{ t('vendite.recuperi_numeri.nessuna_riga') }}</p>
          </div>
        </template>
      </ListaConfigurabile>

      <ExportDialog
        v-model:visible="exportDialogVisible"
        :loading="exportLoading"
        @export="onExportConfirm"
      />
      <EstensioneDrawerHost :stato="dialogEsteso" @update:visible="visibileEsteso" />
    </template>
  </div>
</template>
