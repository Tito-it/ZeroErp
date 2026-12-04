<script setup>
// Scopo: pagina lista emittenti fiscali (admin only), configurabile
//        (`<ListaConfigurabile codice="anagrafiche.emittenti_fiscali">`):
//        colonne, ordine e visibilita' dal catalogo `ui.lista_colonna`, con
//        ritiro dinamico e personalizzazione per utente.
// Click riga -> apre EmittenteFiscaleDrawer (anagrafica) in modifica.
// Pulsanti riga BA / Utilities / Registri / Porte -> aprono i drawer DEDICATI per la sotto-entita',
// senza passare dal drawer dati.
// Nessun export: il dominio non ha endpoint (lo scaffolding omette l'azione da
// se', non ricevendo `exportFn`).
import { onMounted } from 'vue'
import { useI18n } from 'vue-i18n'
import { useEmittentiFiscaliStore } from '../stores/emittentiFiscali'
import { useListaConfigurabilePage } from '../../core/composables/useListaConfigurabilePage'
import { useDrawerState } from '../../core/composables/useDrawerState'
import { useTabFreshness } from '../../core/composables/useTabFreshness'
import { useReadonlyMode } from '../../core/composables/useReadonlyMode'
import { READONLY_DOMAINS, TAB_ENTITIES, MANAGE_ICONS } from '../../core/constants'
import EmittenteFiscaleDrawer from '../components/EmittenteFiscaleDrawer.vue'
import EmittenteFiscaleBillingAccountDrawer from '../components/EmittenteFiscaleBillingAccountDrawer.vue'
import EmittenteFiscaleUtilitiesDrawer from '../components/EmittenteFiscaleUtilitiesDrawer.vue'
import EmittenteFiscaleRegistriDrawer from '../components/EmittenteFiscaleRegistriDrawer.vue'
import EmittenteFiscalePorteDrawer from '../components/EmittenteFiscalePorteDrawer.vue'
import InputText from 'primevue/inputtext'
import Select from 'primevue/select'
import Badge from 'primevue/badge'
import Tag from 'primevue/tag'
import RowActionsMenu from '../../core/components/RowActionsMenu.vue'
import ListaConfigurabile from '../../core/components/ListaConfigurabile.vue'
import ListaConfigStatusTag from '../../core/components/ListaConfigStatusTag.vue'
import PageActionsBar from '../../core/components/PageActionsBar.vue'
import ReadonlyBadge from '../../core/components/ReadonlyBadge.vue'
import AccessoBloccatoPanel from '../../core/components/AccessoBloccatoPanel.vue'
import FiltriLista from '../../core/components/FiltriLista.vue'
import { useStoreFilterBindings } from '../../core/composables/useStoreFilterBindings'
import { buildAttivoOptions } from '../../core/utils/options'
import { displayDate } from '../../core/utils/date'

const { t } = useI18n()
const store = useEmittentiFiscaliStore()
const {
  searchText, applyFilters, paginatorProps, onPage, onSort, tablePage,
  listaRef, dirty, onConfigLoaded, pageActions, perimetroBloccato,
} = useListaConfigurabilePage(store, {
  newTooltipKey: 'amministrazione.emittenti_fiscali.new',
  onNew: () => openCreate(),
})

// Tre drawer indipendenti: anagrafica, BA mapping, utility matrix.
const drawer = useDrawerState()
const baDrawer = useDrawerState()
const utDrawer = useDrawerState()
// Registri di numerazione (2026-09-01, brief-be-fe-crud-registri-di-numerazione).
const regDrawer = useDrawerState()
// Porte del portale dei clienti (2026-12-04, brief-db-accessi-area-clienti §5.10.5).
const porteDrawer = useDrawerState()

// Provider readonly: livello LETTURA disabilita i pulsanti di scrittura nei drawer figli.
const { isReadonly, isBlocked } = useReadonlyMode(READONLY_DOMAINS.AMM_SOFTWARE)

useTabFreshness(store, TAB_ENTITIES.EMITTENTE_FISCALE)

// ⭐ I FILTRI PASSANO DAI BINDER, e non e' una preferenza di stile: `bindSelect`
//    porta con se' il `watch` store → widget, cioe' l'unico modo perche' la
//    casella dica la verita' quando il filtro viene cambiato da FUORI —
//    «Pulisci filtri» del drawer, un deep-link, un reset. Scritti a mano (un
//    `ref` che spinge nello store e basta) il filtro si pulisce e la combo
//    continua a mostrare il valore di prima, senza nessun errore.
const { bindSelect } = useStoreFilterBindings(store, applyFilters)
const { value: attivoFilter, onChange: onAttivoChange } = bindSelect('attivo')
// ⭐ Dal BB (regola del 2, ok Tid 2026-09-23): la stessa terna era scritta a
//    mano in cinque sedi, e ognuna poteva divergere da sola.
const attivoOptions = buildAttivoOptions(t)
onMounted(() => { store.fetchList() })

// Scopo: dopo il salvataggio dell'anagrafica. ⭐ Alla NASCITA di un'azienda
//        si apre subito il drawer delle sue utility (D-U-8 di
//        brief-db-utility-gestite-dall-emittente): un'azienda senza righe non
//        gestisce niente, e il drawer le propone tutte da attivare. Attivarle
//        resta un gesto esplicito del SUPER_ADMIN. Della riga nuova si conosce
//        solo l'id: ragione sociale e `attivo` il drawer non li riceve, e
//        l'«Attiva» lo accende comunque la capability del BE.
function onDrawerSaved(result) {
  const creata = drawer.state.mode === 'create' && result?.id != null
  drawer.close()
  store.fetchList()
  if (creata) utDrawer.editRow({ id: result.id }, 'id')
}

function openCreate() {
  drawer.openCreate()
}

function openEdit(row) {
  drawer.editRow(row, 'id')
}

// Scopo: azioni di riga emittente fiscale (sub-drawer BA + utilities).
function buildRowActions(data) {
  return [
    {
      key: 'ba',
      label: t('amministrazione.emittenti_fiscali.action_ba'),
      icon: MANAGE_ICONS.BILLING_ACCOUNT,
      command: () => baDrawer.editRow(data, 'id'),
    },
    {
      key: 'utilities',
      label: t('amministrazione.emittenti_fiscali.action_utilities'),
      icon: MANAGE_ICONS.UTILITY,
      command: () => utDrawer.editRow(data, 'id'),
    },
    // ⭐ La forma del numero dei documenti di questo emittente — prefisso,
    //    suffisso, cifre — vive sui registri, e fino al 2026-09-01 non aveva
    //    nessuna schermata da cui leggerla o correggerla.
    {
      key: 'registri',
      label: t('amministrazione.emittenti_fiscali.action_registri'),
      icon: MANAGE_ICONS.NUMERAZIONE,
      command: () => regDrawer.editRow(data, 'id'),
    },
    // Gli indirizzi da cui i clienti dell'azienda entrano nel portale: la
    // porta dice di quale azienda e' la veste CLIENTE che si usa.
    {
      key: 'porte',
      label: t('amministrazione.emittenti_fiscali.action_porte'),
      icon: MANAGE_ICONS.ACCESSI_WEB,
      command: () => porteDrawer.editRow(data, 'id'),
    },
  ]
}
</script>

<template>
  <div class="app-page">
    <AccessoBloccatoPanel v-if="isBlocked" />

    <template v-else>
    <div class="app-page-toolbar">
      <FiltriLista :store="store" :inert="perimetroBloccato">
        <template #sempre>
          <InputText
            v-model="searchText"
            class="app-filter-w-lg"
            :placeholder="t('amministrazione.emittenti_fiscali.search_placeholder')"
          />
        </template>
        <Select
          v-model="attivoFilter"
          class="app-filter-w-sm"
          :options="attivoOptions"
          option-label="label"
          option-value="value"
          :placeholder="t('amministrazione.stato_all')"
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

    <ListaConfigurabile
      ref="listaRef"
      codice="anagrafiche.emittenti_fiscali"
      :rows="store.items"
      :total="store.totalRecords"
      :loading="store.loading"
      :paginator-options="paginatorProps"
      :page="tablePage"
      :sort-field="paginatorProps.sortField"
      :sort-order="paginatorProps.sortOrder"
      @page="onPage"
      @sort="onSort"
      @row-click="openEdit"
      @config-loaded="onConfigLoaded"
    >
      <!-- Il ritiro (T12): la data, e il tag «Ritirata» quando il DB dice che
           e' ritirata oggi (`ritirato`, alla data operativa). Una data futura
           e' un ritiro programmato: la data senza tag. Vuota = in uso, il
           trattino lo dice. Lo slot riceve il valore GREZZO: la data si
           formatta qui. -->
      <template #cell-obsoleto_dal="{ data }">
        <span>{{ displayDate(data.obsoleto_dal) || '—' }}</span>
        <Tag v-if="data.ritirato" class="ml-05"
          :value="t('amministrazione.emittenti_fiscali.tag_ritirata')" severity="warn" />
      </template>
      <template #cell-attivo="{ data }">
        <Badge
          :value="data.attivo ? t('amministrazione.stato_attivo') : t('amministrazione.stato_inattivo')"
          :severity="data.attivo ? 'success' : 'danger'"
        />
      </template>

      <!-- v-if sul TEMPLATE dello slot, non sul menu: senza slot `actions` la
           BB non monta proprio la colonna (haAzioni), come la <Column v-if>
           pre-conversione. Il v-if interno lascerebbe una colonna vuota. -->
      <template v-if="!isReadonly" #actions="{ data }">
        <RowActionsMenu :row="data" :actions="buildRowActions(data)" />
      </template>
    </ListaConfigurabile>
    </template>

    <EmittenteFiscaleDrawer
      :visible="drawer.state.visible"
      @update:visible="v => drawer.state.visible = v"
      :mode="drawer.state.mode"
      :emittente-id="drawer.state.itemId"
      @saved="onDrawerSaved"
      @cancelled="drawer.close"
    />

    <EmittenteFiscaleBillingAccountDrawer
      :visible="baDrawer.state.visible"
      @update:visible="v => baDrawer.state.visible = v"
      :emittente-id="baDrawer.state.itemId"
      :emittente-codice="baDrawer.state.itemData?.codice || ''"
      :emittente-ragione-sociale="baDrawer.state.itemData?.ragione_sociale_completa || ''"
      @close="baDrawer.close"
    />

    <EmittenteFiscaleUtilitiesDrawer
      :visible="utDrawer.state.visible"
      @update:visible="v => utDrawer.state.visible = v"
      :emittente-id="utDrawer.state.itemId"
      :emittente-codice="utDrawer.state.itemData?.codice || ''"
      :emittente-ragione-sociale="utDrawer.state.itemData?.ragione_sociale_completa || ''"
      :emittente-attivo="utDrawer.state.itemData?.attivo ?? true"
      :emittente-ritirato="!!utDrawer.state.itemData?.ritirato"
      @close="utDrawer.close"
    />

    <!-- ⚠️ Qui passa il SOGGETTO-RUOLO e non `itemId` (la PK): e' la colonna
         su cui `vendite.registri_fatturazione` si aggancia, e la lista la
         porta gia' in riga. Con la PK la lista uscirebbe vuota senza errori. -->
    <EmittenteFiscaleRegistriDrawer
      :visible="regDrawer.state.visible"
      @update:visible="v => regDrawer.state.visible = v"
      :emittente-soggetto-ruolo-id="regDrawer.state.itemData?.soggetto_ruolo_id || null"
      :emittente-ragione-sociale="regDrawer.state.itemData?.ragione_sociale_completa || ''"
      @close="regDrawer.close"
    />

    <EmittenteFiscalePorteDrawer
      :visible="porteDrawer.state.visible"
      @update:visible="v => porteDrawer.state.visible = v"
      :emittente-id="porteDrawer.state.itemId"
      :emittente-ragione-sociale="porteDrawer.state.itemData?.ragione_sociale_completa || ''"
      @close="porteDrawer.close"
    />
  </div>
</template>
