<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: la shell «lista configurabile + form della voce sotto», cieca sul
//        dominio (2026-10-31, regola del 2, ok Tid — brief-db-liste-datatable-
//        grezze-secondo-giro righe 3 e 4). Possiede la lista a catalogo
//        (`useDrawerTabLista` + `<DrawerTabLista>`), la ricerca, «Nuovo» fra le
//        azioni della lista, il clic che apre la voce, la macchina del form
//        (`useFormInline`) e la sua fotografia. Il form e le celle speciali
//        sono del chiamante (slot).
//        ⭐ Nata alla 2ª e 3ª copia della stessa forma: le note (`NoteDrawer`,
//        liste `vendite.note` e `catalogo.note`) e le UoM di un articolo
//        (`ArticoloUomDrawer`, `catalogo.articolo_uom`). La prima copia e'
//        `RigheMasterDetailTable`, che resta sua: e' legata alle righe di un
//        documento di vendita (componenti BoM, export obbligatorio, testata).
//
// ⭐ IL PADRE. `parentId` e' l'id nel PATH (puo' essere un uuid o un percorso:
//    lo store sa che farne). Con `emittenteFiscaleId` dichiarato
//    (`conEmittente`) il padre e' COMPOSTO: l'emittente scioglie il cancello
//    di perimetro, e finche' non arriva la lista aspetta (`useListaStoreCore`).
//    ⚠️ Lo store lo chiama `padreId`: `createListaStore(id, { fetchPage,
//    parentField: 'padreId' })`, con `emittenteParam` se il padre e' composto.
// ⭐ PADRE A PIU' PARTI NEL PATH (2026-12-14, R-C2 di piano-migrazione-
//    primevue-5, ok Tid). `parentId` puo' essere un OGGETTO, una parte per
//    chiave — `{ definizioneId, stepId }` —, e le chiavi sono i nomi delle
//    parti nello store (`parentField: ['definizioneId', 'stepId']`). La forma
//    (valore o oggetto) si decide alla nascita della shell.
// ⭐ IL PADRE SENZA EMITTENTE (stessa data). Con `conEmittente`, un padre che
//    un emittente suo non ce l'ha (l'edizione preset di un workflow) passa
//    `PADRE_SENZA_EMITTENTE` (`useListaStoreCore`): al posto dell'emittente
//    viaggia il segnale del padre senza emittente, sui dati e sulla config, e
//    il cancello di perimetro non chiede una scelta che non filtrerebbe niente.
// ⭐ LA SELEZIONE (stessa data). Con `selezionabile` il clic su una voce la
//    SELEZIONA (`v-model:selezionata`) invece di aprirne il form, anche in sola
//    lettura: e' la lista che guida un dettaglio sotto (gli step di
//    un'edizione, i cui figli seguono lo step scelto). La modifica passa allora
//    dalle azioni di riga, con `apriRiga` dell'expose.
//
// Slot:
//   #form="{ riga, mode, onSaved, onCancel, registra }" → il form della voce
//     (`registra` va su `:ref` del form: la sua fotografia, D-13; `riga` e'
//     null in creazione)
//   #filtri                         → filtri oltre la ricerca (inoltrato)
//   #cell-<codice>="{ data, value }"→ celle (inoltrate alla lista)
//   ⚠️ `#actions` e `#filtri-sempre` sono del BB: le azioni di riga arrivano da
//      `rowActions(riga)`, la ricerca la mette lui.
//
// Eventi: `changed` (dopo un salvataggio o un'azione che lo chiede col
// `cambiata()` esposto), `form-aperto` (il drawer nasconde il suo footer).
import { computed, onBeforeUnmount, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import InputText from 'primevue/inputtext'
import { useDrawerTabLista } from '../composables/useDrawerTabLista'
import { PADRE_SENZA_EMITTENTE } from '../composables/useListaStoreCore'
import { useFormInline } from '../composables/useFormInline'
import { unisciFotografie } from '../composables/useDrawerFormPreserve'
import DrawerTabLista from './DrawerTabLista.vue'
import RowActionsMenu from './RowActionsMenu.vue'

const { t } = useI18n()

const SLOT_PROPRI = ['form', 'actions', 'filtri-sempre']

const props = defineProps({
  // La lista a catalogo (`catalogo.articolo_uom`).
  codice: { type: String, required: true },
  // Lo store-lista della voce, con `parentField` (uno per istanza o per sede).
  store: { type: Object, required: true },
  // L'id del padre nel path. `null` = nessun padre (la lista si azzera).
  // Un oggetto = padre a piu' parti nel path (vedi la testata).
  parentId: { type: [Number, String, Object], default: null },
  // Il padre e' composto (lista col perimetro dell'emittente).
  conEmittente: { type: Boolean, default: false },
  // L'emittente del padre (PK): lasciapassare del cancello di perimetro.
  // `PADRE_SENZA_EMITTENTE` = il padre un emittente suo non ce l'ha.
  emittenteFiscaleId: { type: [Number, Symbol], default: null },
  // Le voci si scrivono: governa «Nuovo» e il clic che apre la modifica.
  isModificabile: { type: Boolean, default: true },
  // (riga) => boolean: QUESTA voce si scrive? Su una lista che si modifica puo'
  // esserci una voce ferma (la nota che scrive il programma): il clic non la
  // apre. ⚠️ Il perche' lo mostra il chiamante, in una cella, e le sue
  // `rowActions` la trattano allo stesso modo.
  rigaModificabile: { type: Function, default: () => true },
  newTooltipKey: { type: String, required: true },
  newLabelKey: { type: String, required: true },
  editLabelKey: { type: String, required: true },
  dataKey: { type: String, default: 'id' },
  // (riga) => actions[]: le azioni di riga del dominio (kebab).
  rowActions: { type: Function, default: () => [] },
  // Il clic seleziona la voce (`v-model:selezionata`) invece di aprirla.
  selezionabile: { type: Boolean, default: false },
  selezionata: { type: Object, default: null },
})
const emit = defineEmits(['changed', 'form-aperto', 'update:selezionata'])

// Il padre a piu' parti: la forma si legge alla nascita (vedi la testata).
const padreAPezzi = props.parentId !== null && typeof props.parentId === 'object'
// La chiave del padre per la macchina del form: un primitivo, perche' un
// oggetto nuovo a ogni render chiuderebbe il form a ogni render.
function chiavePadre() {
  if (!padreAPezzi) return props.parentId
  const parti = Object.values(props.parentId ?? {})
  return parti.every((v) => v != null) ? parti.join('/') : null
}
// Le parti del padre per lo scaffolding: una per chiave, piu' l'emittente.
function partiDelPadre() {
  const parti = padreAPezzi
    ? Object.fromEntries(Object.keys(props.parentId).map((k) => [k, () => props.parentId?.[k] ?? null]))
    : { padreId: () => props.parentId }
  if (props.conEmittente) parti.emittenteId = () => props.emittenteFiscaleId
  return parti
}
// Il lasciapassare della configurazione: un emittente vero, oppure
// `PADRE_SENZA_EMITTENTE`, che la config traduce nel segnale del padre senza
// emittente (`getListaConfig`). Ogni altro valore (l'attesa) non passa niente.
const emittenteEsplicito = computed(() => {
  if (!props.conEmittente) return null
  const e = props.emittenteFiscaleId
  return typeof e === 'number' || e === PADRE_SENZA_EMITTENTE ? e : null
})

// La fotografia del form della voce: il form si registra con `:ref`.
const formVoce = ref(null)
function registraForm(el) {
  formVoce.value = el
}
const fotografia = unisciFotografie(() => formVoce.value)

const {
  formMode, rigaInModifica, formAperto,
  apriRiga, chiudiForm, ancoraForm, azioneNuovaRiga,
} = useFormInline({
  padre: chiavePadre,
  puoModificare: () => props.isModificabile,
  confermaCambio: (procedi) => fotografia.chiudiConConferma(procedi),
})
// Le voci che il clic apre: nessuna in sola lettura, altrimenti quelle non
// ferme. Una voce ferma non deve nemmeno sembrare cliccabile. Con la selezione
// il clic vale su ogni voce, anche in sola lettura.
const righeCliccabili = computed(() => {
  if (props.selezionabile) return true
  return props.isModificabile ? props.rigaModificabile : false
})
// Scopo: il clic su una voce: la seleziona, oppure apre il form se si scrive.
function onRowClick(riga) {
  if (props.selezionabile) {
    emit('update:selezionata', riga)
    return
  }
  if (props.rigaModificabile(riga)) apriRiga(riga)
}
// La voce evidenziata: quella nel form, altrimenti quella selezionata.
const rigaAttiva = computed(
  () => rigaInModifica.value?.[props.dataKey]
    ?? (props.selezionabile ? props.selezionata?.[props.dataKey] ?? null : null),
)
watch(formAperto, (aperto) => emit('form-aperto', aperto))
// ⚠️ Smontata a form aperto il watch non scatta piu': il drawer resterebbe
//    col suo footer nascosto alla riapertura.
onBeforeUnmount(() => {
  if (formAperto.value) emit('form-aperto', false)
})

const {
  searchText, onPage, onSort, paginatorProps, tablePage,
  listaRef, dirty, onConfigLoaded, pageActions, perimetroBloccato, reloadAll,
} = useDrawerTabLista(props.store, {
  parentId: partiDelPadre(),
  // «Nuovo» fra le azioni della lista: sparisce a form aperto (BB).
  extraActions: () => [
    azioneNuovaRiga({
      key: 'new',
      label: t('common.new'),
      tooltip: t(props.newTooltipKey),
      visible: () => props.isModificabile,
    }),
  ],
})

// Scopo: la voce e' stata scritta: si chiude il form, si rilegge la lista e lo
//        si dice al drawer.
function onSaved() {
  chiudiForm()
  cambiata()
}

// Scopo: la lista e' cambiata da un'azione del chiamante (elimina, attiva):
//        si rilegge e lo si dice. ⚠️ `reloadAll()` non e' awaitable.
function cambiata() {
  reloadAll()
  emit('changed')
}

// ⚠️ Conta le azioni VISIBILI: in sola lettura i chiamanti le spengono con
//    `visible: false`, e la colonna resterebbe con un kebab vuoto.
const haColonnaAzioni = computed(
  () => (props.store.items || []).some(
    (r) => props.rowActions(r).some((a) => a.visible !== false),
  ),
)

// ⛔ Una funzione e non una `computed`: l'oggetto degli slot non e' reattivo.
function slotInoltrati(slots) {
  return Object.keys(slots).filter((n) => !SLOT_PROPRI.includes(n))
}

defineExpose({
  reload: () => reloadAll(),
  cambiata,
  chiudiForm,
  formAperto,
  // Per chi apre una voce da fuori (le azioni di riga di una lista con la
  // selezione) e per chi lega il suo form alla macchina della shell
  // (`useEditableCollection`, attraverso `CollectionEditorPanel`).
  apriRiga,
  formMode,
  rigaInModifica,
  // D-13: le modifiche della voce aperta, per l'uscita dal drawer.
  modificato: fotografia.modificato,
  chiudiConConferma: fotografia.chiudiConConferma,
})
</script>

<template>
  <div>
    <DrawerTabLista
      ref="listaRef"
      :codice="codice"
      :store="store"
      :data-key="dataKey"
      :emittente-esplicito="emittenteEsplicito"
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
      :riga-attiva="rigaAttiva"
      :righe-cliccabili="righeCliccabili"
      @page="onPage"
      @sort="onSort"
      @row-click="onRowClick"
      @config-loaded="onConfigLoaded"
    >
      <template #filtri-sempre>
        <InputText v-model="searchText" class="app-filter-w-lg" :placeholder="t('common.search')" />
      </template>

      <template v-for="nome in slotInoltrati($slots)" #[nome]="scope" :key="nome">
        <slot :name="nome" v-bind="scope ?? {}" />
      </template>

      <template v-if="haColonnaAzioni" #actions="{ data }">
        <RowActionsMenu :row="data" :actions="rowActions(data)" />
      </template>
    </DrawerTabLista>

    <!-- Il form della voce: visibile SOLO quando aperto. I suoi Salva/Annulla
         sono del form (e' una sezione, non un FormFooter del drawer).
         ⛔ La `key` per voce e' necessaria: il clic su un'altra riga a form
         aperto cambia `riga` senza smontare il form, e i form leggono `riga`
         solo alla nascita — senza `key` salverebbero i dati della voce
         precedente sopra quella nuova.
         Lo stacco dalla lista e' di `app-drawer-section` (margin-top). -->
    <div
      v-if="formAperto"
      :key="rigaInModifica?.[dataKey] ?? '__nuova__'"
      :ref="ancoraForm" class="app-drawer-section">
      <h4>{{ formMode === 'edit' ? t(editLabelKey) : t(newLabelKey) }}</h4>
      <slot
        name="form"
        :riga="rigaInModifica"
        :mode="formMode"
        :on-saved="onSaved"
        :on-cancel="chiudiForm"
        :registra="registraForm"
      />
    </div>
  </div>
</template>
