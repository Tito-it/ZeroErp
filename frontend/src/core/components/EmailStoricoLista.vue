<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: Lo STORICO delle mail di un padre (un documento, una controparte),
//        come tab-lista dentro un dialog o un drawer: la lista del registro
//        (`config.email_log`) filtrata sul padre, col dettaglio di ogni mail
//        (`EmailLogDettaglioDialog`). Brief-db-email-documenti-stampati, giro
//        FE.
//
// ⭐ Il padre e' un FILTRO: le righe le decide la RLS. Lo store lo porta il
//    chiamante (`useEmailStoricoDocumentoStore`/`…ControparteStore`, uno per
//    istanza), e `padre` dice le sue parti col nome delle proprieta' dello
//    store (`{ sorgenteCodice, sorgenteId }` o `{ soggettoRuoloId }`).
// ⭐ IL SUPER ADMIN SENZA AZIENDA SCELTA non vede la posta d'azienda (D-15,
//    D-31): la lista gli tornerebbe vuota, e un vuoto muto direbbe «nessuna
//    mail». Glielo si dice sopra la lista: scegliere un'azienda (la condizione
//    e' il BB `usePostaSenzaAzienda`).
import { ref } from 'vue'
import { useI18n } from 'vue-i18n'
import InputText from 'primevue/inputtext'
import Message from 'primevue/message'
import Tag from 'primevue/tag'
import DrawerTabLista from './DrawerTabLista.vue'
import RowActionsMenu from './RowActionsMenu.vue'
import EmailLogDettaglioDialog from './EmailLogDettaglioDialog.vue'
import { useDrawerTabLista } from '../composables/useDrawerTabLista'
import { usePostaSenzaAzienda } from '../composables/usePostaSenzaAzienda'
import { statoEmailLogSeverity } from '../utils/severity'
import { MANAGE_ICONS } from '../constants'

const props = defineProps({
  // Uno store di `core/stores/emailStorico`.
  store: { type: Object, required: true },
  // Le parti del padre: `{ nomeProprieta: () => valore }`, letti dal BB.
  padre: { type: Object, required: true },
})

const { t } = useI18n()

const {
  searchText, onPage, onSort, paginatorProps, tablePage,
  listaRef, dirty, onConfigLoaded, pageActions, perimetroBloccato,
} = useDrawerTabLista(props.store, { parentId: props.padre })

const senzaAzienda = usePostaSenzaAzienda()

const dettaglioId = ref(null)
const dettaglioVisibile = ref(false)

function apriDettaglio(riga) {
  dettaglioId.value = riga.id
  dettaglioVisibile.value = true
}

function azioniRiga(riga) {
  return [{
    key: 'dettaglio',
    label: t('core.email_storico.apri'),
    icon: MANAGE_ICONS.INSPECT,
    command: () => apriDettaglio(riga),
  }]
}
</script>

<template>
  <DrawerTabLista
    ref="listaRef"
    codice="config.email_log"
    :store="store"
    :rows="store.items"
    :total="store.totalRecords"
    :loading="store.loading"
    :paginator-options="paginatorProps"
    :page="tablePage"
    :sort-field="paginatorProps.sortField"
    :sort-order="paginatorProps.sortOrder"
    :page-actions="pageActions"
    :dirty="dirty"
    :perimetro-bloccato="perimetroBloccato"
    @page="onPage"
    @sort="onSort"
    @config-loaded="onConfigLoaded"
    @row-click="apriDettaglio"
  >
    <template #testata>
      <Message v-if="senzaAzienda" severity="info" :closable="false" size="small">
        {{ t('core.email_storico.scegli_azienda') }}
      </Message>
    </template>

    <template #filtri-sempre>
      <InputText v-model="searchText" class="app-filter-w-lg" :placeholder="t('common.search')" />
    </template>

    <template #empty>
      <span v-if="!store.erroreCaricamento">{{ t('core.email_storico.vuoto') }}</span>
    </template>

    <template #cell-errore="{ data }">
      <span v-if="data.errore" class="app-text-warn">{{ data.errore }}</span>
    </template>
    <template #cell-stato="{ data }">
      <Tag :value="data.stato" :severity="statoEmailLogSeverity(data.stato)" />
    </template>

    <template #actions="{ data }">
      <RowActionsMenu :row="data" :actions="azioniRiga(data)" />
    </template>
  </DrawerTabLista>

  <EmailLogDettaglioDialog v-model:visible="dettaglioVisibile" :log-id="dettaglioId" />
</template>
