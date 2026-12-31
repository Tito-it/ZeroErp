<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: le categorie del negozio, con cui il cliente filtra il catalogo
//        (guida negozio-area-clienti §3.1). Di un'azienda, oppure comuni a
//        tutte. Una categoria non si cancella: si spegne.
// ⛔ Una categoria comune la scrive il solo amministratore: agli altri si apre
//    in sola lettura, col motivo.
import { onActivated, onMounted, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import InputText from 'primevue/inputtext'
import FiltriLista from '../../core/components/FiltriLista.vue'
import FiltroToggle from '../../core/components/FiltroToggle.vue'
import ListaConfigStatusTag from '../../core/components/ListaConfigStatusTag.vue'
import ListaConfigurabile from '../../core/components/ListaConfigurabile.vue'
import PageActionsBar from '../../core/components/PageActionsBar.vue'
import ReadonlyBadge from '../../core/components/ReadonlyBadge.vue'
import RowActionsMenu from '../../core/components/RowActionsMenu.vue'
import { useAzioniAttivo } from '../../core/composables/useAzioniAttivo'
import { useListaConfigurabilePage } from '../../core/composables/useListaConfigurabilePage'
import { useReadonlyMode } from '../../core/composables/useReadonlyMode'
import { useStoreFilterBindings } from '../../core/composables/useStoreFilterBindings'
import { READONLY_DOMAINS } from '../../core/constants'
import { useAuthStore } from '../../stores/auth'
import CategoriaDrawer from '../components/CategoriaDrawer.vue'
import { useCategorieNegozioStore } from '../stores/vetrina'

const { t } = useI18n()
const auth = useAuthStore()
const store = useCategorieNegozioStore({ diCasa: true })
useReadonlyMode(READONLY_DOMAINS.NEGOZIO)

// Il drawer: `categoria` null = una categoria nuova.
const drawerAperto = ref(false)
const categoria = ref(null)
function apri(quale = null) {
  categoria.value = quale
  drawerAperto.value = true
}

const {
  searchText, applyFilters, onPage, onSort, paginatorProps, tablePage, reload,
  listaRef, dirty, onConfigLoaded, pageActions, perimetroBloccato,
} = useListaConfigurabilePage(store, {
  newTooltipKey: 'shop.categorie.nuova',
  newLabelKey: 'shop.categorie.nuova',
  onNew: () => apri(),
})

onMounted(reload)
onActivated(reload)

// «Mostra le spente»: acceso = tutte, spento = le sole accese.
const { bindToggle } = useStoreFilterBindings(store, applyFilters)
const { value: soloAccese, onChange: onSoloAcceseChange } = bindToggle('attivo', { on: true, off: null })

// Scopo: perche' chi guarda non puo' scrivere questa categoria, o null.
function motivoFermo(dati) {
  if (dati.generale && !auth.isSuperAdmin) return t('shop.categorie.comune_solo_amministratore')
  return null
}

// «Disattiva» / «Riattiva» (BB `useAzioniAttivo`): spente, col motivo, sulla
// categoria che chi guarda non puo' scrivere.
const { azioniAttivo } = useAzioniAttivo(store, { prefisso: 'shop.categorie', onDone: () => reload() })
function buildRowActions(dati) {
  const motivo = motivoFermo(dati)
  return azioniAttivo(dati).map((azione) => (motivo ? { ...azione, disabled: true, tooltip: motivo } : azione))
}
</script>

<template>
  <div class="app-page">
    <div class="app-page-toolbar">
      <FiltriLista :store="store" :inert="perimetroBloccato">
        <template #sempre>
          <InputText v-model="searchText" class="app-filter-w-lg" :placeholder="t('shop.categorie.cerca')" />
        </template>
        <FiltroToggle v-model="soloAccese" :label="t('shop.categorie.solo_accese')" @change="onSoloAcceseChange" />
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
      codice="shop.categorie"
      :rows="store.items"
      :total="store.totalRecords"
      :loading="store.loading"
      :paginator-options="paginatorProps"
      :page="tablePage"
      :sort-field="paginatorProps.sortField"
      :sort-order="paginatorProps.sortOrder"
      @page="onPage"
      @sort="onSort"
      @row-click="apri"
      @config-loaded="onConfigLoaded"
    >
      <template #actions="{ data }">
        <RowActionsMenu :row="data" :actions="buildRowActions(data)" />
      </template>
    </ListaConfigurabile>

    <CategoriaDrawer
      v-model:visible="drawerAperto" :categoria="categoria"
      :motivo-fermo="categoria ? motivoFermo(categoria) : null" @saved="reload"
    />
  </div>
</template>
