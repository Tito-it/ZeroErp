<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: La lista del log email (`<ListaConfigurabile codice="config.email_log">`)
//        con i suoi filtri — ricerca, stato, periodo — e le celle di stato ed
//        errore. Lista di sola consultazione: niente «Nuovo», niente click di
//        riga, niente export — lo scaffolding omette le azioni da se'.
//
// ⭐ BUILDING BLOCK (regola del 2, ok Tid 2026-09-26): la usano il log
//    dell'amministratore (`amministrazione/views/EmailLogsListView`, rotta
//    `/amm-software/email-log/`) e le email dell'operatore
//    (`strumenti/views/EmailLogView`, rotta `/core/email/log/`). Stessa lista,
//    due porte: cambia solo lo STORE, cioe' da dove legge. Chi vede quale riga
//    lo decide la porta (l'admin tutto, l'operatore il suo perimetro per RLS),
//    non questo componente.
// ⛔ Qui non c'e' `useReadonlyMode`: la modalita' e' della SCHERMATA (l'admin
//    la dichiara per Amm. Software, il dominio Personale non ha un'area).
// ⭐ Tre cose della sola porta dell'OPERATORE (2026-12-20,
//    brief-db-email-documenti-stampati giro FE), accese da chi la usa:
//    - «Solo le mie»: compare se lo store dichiara il filtro `solo_mie` (un
//      filtro, l'autore: le mail del reparto restano visibili senza);
//    - `conDettaglio`: il click sulla riga apre la mail (`GET
//      /core/email/log/{id}/`, la porta dell'operatore: sull'admin la riga
//      puo' non essere nel suo perimetro RLS, e non lo si accende);
//    - `avvisoAzienda`: il super admin senza azienda scelta vede solo le mail
//      di sistema (D-15), e glielo si dice invece di un elenco muto.
//
// Uso (lo store lo chiama la vista, di casa: e' uno store per scheda):
//   const store = useEmailLogsStore({ diCasa: true })
//   <EmailLogLista :store="store" />
import { computed, onMounted, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import Tag from 'primevue/tag'
import InputText from 'primevue/inputtext'
import ListaConfigurabile from './ListaConfigurabile.vue'
import ListaConfigStatusTag from './ListaConfigStatusTag.vue'
import PageActionsBar from './PageActionsBar.vue'
import FiltroPeriodo from './FiltroPeriodo.vue'
import FiltriLista from './FiltriLista.vue'
import EmailLogStatoSelect from './EmailLogStatoSelect.vue'
import EmailLogDettaglioDialog from './EmailLogDettaglioDialog.vue'
import FiltroToggle from './FiltroToggle.vue'
import Message from 'primevue/message'
import { usePostaSenzaAzienda } from '../composables/usePostaSenzaAzienda'
import { useListaConfigurabilePage } from '../composables/useListaConfigurabilePage'
import { useStoreFilterBindings } from '../composables/useStoreFilterBindings'
import { statoEmailLogSeverity } from '../utils/severity'

const props = defineProps({
  // Uno store `createListaStore` sulla lista `config.email_log`, con i filtri
  // `stato`, `data_da`, `data_a`.
  store: { type: Object, required: true },
  conDettaglio: { type: Boolean, default: false },
  avvisoAzienda: { type: Boolean, default: false },
})

const { t } = useI18n()
const store = props.store
const {
  searchText, onPage, onSort, applyFilters, paginatorProps, tablePage,
  listaRef, dirty, onConfigLoaded, pageActions, perimetroBloccato,
} = useListaConfigurabilePage(store)

// Il periodo e' UN filtro con due estremi: un binding, un componente, con
// l'invariante `da <= a`.
const { bindPeriodo, bindToggle } = useStoreFilterBindings(store, applyFilters)
const periodo = bindPeriodo()

const haSoloMie = computed(() => store.chiaviFiltro?.includes('solo_mie'))
const { value: soloMie, onChange: onSoloMieChange } = bindToggle('solo_mie')

const postaSenzaAzienda = usePostaSenzaAzienda()
const senzaAzienda = computed(() => props.avvisoAzienda && postaSenzaAzienda.value)

const dettaglioId = ref(null)
const dettaglioVisibile = ref(false)

function onRigaClick(riga) {
  if (!props.conDettaglio) return
  dettaglioId.value = riga.id
  dettaglioVisibile.value = true
}

// Scopo: applica il filtro stato e riparte dalla prima pagina.
function onStatoChange(val) {
  store.filters.stato = val
  store.filters.offset = 0
  store.fetchList()
}

onMounted(() => {
  store.fetchList()
})
</script>

<template>
  <div class="app-page">
    <Message v-if="senzaAzienda" severity="info" :closable="false" size="small">
      {{ t('core.email_storico.scegli_azienda') }}
    </Message>
    <div class="app-page-toolbar">
      <FiltriLista :store="store" :inert="perimetroBloccato">
        <template #sempre>
          <InputText v-model="searchText" class="app-filter-w-lg" :placeholder="t('common.search')" />
        </template>
        <EmailLogStatoSelect
          class="app-filter-w-sm"
          :modelValue="store.filters.stato"
          :placeholder="t('core.email_log.stato')"
          @update:modelValue="onStatoChange"
        />
        <FiltroPeriodo :periodo="periodo" />
        <FiltroToggle
          v-if="haSoloMie"
          v-model="soloMie"
          :label="t('core.email_log.solo_mie')"
          @change="onSoloMieChange"
        />
      </FiltriLista>
      <PageActionsBar :actions="pageActions">
        <template #suffix>
          <ListaConfigStatusTag :dirty="dirty" />
        </template>
      </PageActionsBar>
    </div>

    <ListaConfigurabile
      ref="listaRef"
      codice="config.email_log"
      :rows="store.items"
      :total="store.totalRecords"
      :loading="store.loading"
      :paginator-options="paginatorProps"
      :page="tablePage"
      :sort-field="paginatorProps.sortField"
      :sort-order="paginatorProps.sortOrder"
      @page="onPage"
      @sort="onSort"
      :righe-cliccabili="conDettaglio"
      @config-loaded="onConfigLoaded"
      @row-click="onRigaClick"
    >
      <!-- La data non ha slot: il seed dichiara `datetime_short` e il formatter
           di serie la rende gia' cosi'. -->
      <template #cell-errore="{ data }">
        <span v-if="data.errore" style="font-size: 0.85rem;">{{ data.errore }}</span>
      </template>
      <template #cell-stato="{ data }">
        <Tag :value="data.stato" :severity="statoEmailLogSeverity(data.stato)" />
      </template>
    </ListaConfigurabile>

    <EmailLogDettaglioDialog v-if="conDettaglio" v-model:visible="dettaglioVisibile" :log-id="dettaglioId" />
  </div>
</template>
