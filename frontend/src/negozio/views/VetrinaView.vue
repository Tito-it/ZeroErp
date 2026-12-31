<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: la vetrina del negozio: quali articoli sono in vendita, per quale
//        azienda, in quali categorie (guida negozio-area-clienti §3). Una riga
//        per articolo e azienda, piu' quelle comuni a tutte le aziende.
// ⭐ Mettere in vendita e togliere sono lo stesso gesto: scrivono lo stato
//    finale della riga, e le regole le applica il DB (solo merce, l'omaggio
//    solo sull'azienda, la categoria della stessa azienda o comune).
// ⛔ Una riga comune a tutte le aziende la scrive il solo amministratore: agli
//    altri il gesto si vede spento, col motivo.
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
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useListaConfigurabilePage } from '../../core/composables/useListaConfigurabilePage'
import { useReadonlyMode } from '../../core/composables/useReadonlyMode'
import { useStoreFilterBindings } from '../../core/composables/useStoreFilterBindings'
import { MANAGE_ICONS, READONLY_DOMAINS } from '../../core/constants'
import { useAuthStore } from '../../stores/auth'
import { scriviVendibile } from '../api'
import VendibileDrawer from '../components/VendibileDrawer.vue'
import { useVetrinaStore } from '../stores/vetrina'

const { t } = useI18n()
const auth = useAuthStore()
const store = useVetrinaStore({ diCasa: true })
const { isReadonly } = useReadonlyMode(READONLY_DOMAINS.NEGOZIO)
const { execute } = useApiHandler()

// Il drawer: `riga` null = una riga nuova.
const drawerAperto = ref(false)
const riga = ref(null)
function apri(quale = null) {
  riga.value = quale
  drawerAperto.value = true
}

const {
  searchText, applyFilters, onPage, onSort, paginatorProps, tablePage, reload,
  listaRef, dirty, onConfigLoaded, pageActions, perimetroBloccato,
} = useListaConfigurabilePage(store, {
  newTooltipKey: 'shop.vetrina.nuovo',
  newLabelKey: 'shop.vetrina.nuovo',
  onNew: () => apri(),
})

onMounted(reload)
// Al rientro nella scheda la vetrina dev'essere quella di adesso.
onActivated(reload)

// «Solo in vendita»: acceso = le sole righe in vendita, spento = tutte.
const { bindToggle } = useStoreFilterBindings(store, applyFilters)
const { value: soloInVendita, onChange: onSoloInVenditaChange } = bindToggle('vendibile', { on: true, off: null })

// Scopo: perche' chi guarda non puo' scrivere questa riga, o null.
function motivoFermo(dati) {
  if (dati.generale && !auth.isSuperAdmin) return t('shop.vetrina.comune_solo_amministratore')
  return null
}

// Scopo: toglie dalla vendita, o rimette, senza toccare omaggio e categorie.
async function cambiaVendita(dati) {
  const fatto = await execute(() => scriviVendibile({
    articolo_id: dati.articolo_id,
    generale: dati.generale,
    emittente_soggetto_ruolo_id: dati.emittente_soggetto_ruolo_id,
    vendibile: !dati.vendibile,
    omaggio: dati.omaggio,
  }), { successMessage: t(dati.vendibile ? 'shop.vetrina.tolto' : 'shop.vetrina.messo') })
  if (fatto !== null) await reload()
}

function buildRowActions(dati) {
  const motivo = motivoFermo(dati)
  return [
    {
      key: 'vendita',
      label: t(dati.vendibile ? 'shop.vetrina.togli' : 'shop.vetrina.metti'),
      icon: dati.vendibile ? MANAGE_ICONS.REJECT : MANAGE_ICONS.APPROVE,
      severity: dati.vendibile ? 'danger' : 'primary',
      visible: !isReadonly.value,
      disabled: motivo !== null, tooltip: motivo,
      command: () => cambiaVendita(dati),
    },
  ]
}
</script>

<template>
  <div class="app-page">
    <div class="app-page-toolbar">
      <FiltriLista :store="store" :inert="perimetroBloccato">
        <template #sempre>
          <InputText v-model="searchText" class="app-filter-w-lg" :placeholder="t('shop.vetrina.cerca')" />
        </template>
        <FiltroToggle v-model="soloInVendita" :label="t('shop.vetrina.solo_in_vendita')" @change="onSoloInVenditaChange" />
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
      codice="shop.articoli_vendibili"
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

    <VendibileDrawer v-model:visible="drawerAperto" :riga="riga" :motivo-fermo="riga ? motivoFermo(riga) : null" @saved="reload" />
  </div>
</template>
