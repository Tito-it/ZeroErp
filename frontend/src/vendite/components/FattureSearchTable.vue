<script setup>
// Scopo: LA LISTA DEI DOCUMENTI FISCALI — la settima del ciclo attivo, sullo
//        stampo delle sei sorelle (`<ListaConfigurabile codice="vendite.fatture">`,
//        scaffolding in `useListaConfigurabilePage`).
//
// ⭐ Perché esiste. Fino al 2026-08-24 la fattura era l'unico documento del
//    ciclo attivo SENZA la sua lista: si raggiungeva solo passando da un lotto,
//    da un cruscotto o da un collegamento. Il caso che l'ha resa urgente —
//    rilievo di Tid, nato sul campo — è una commessa di competenza giugno
//    fatturata ad agosto: il documento porta la data di agosto, e chi lo cerca
//    lo cerca per QUELLA, non per la competenza della commessa.
//
// ⚠️ SOLA LETTURA: nessun «Nuovo». La fattura si produce dalla pipeline di
//    fatturazione, non da un form — per questo `useListaConfigurabilePage` è
//    chiamato senza `onNew`, e dal 2026-07-31 il BB in quel caso il pulsante
//    non lo mette affatto.
import { computed, onMounted } from 'vue'
import { useI18n } from 'vue-i18n'
import Tag from 'primevue/tag'
import Message from 'primevue/message'
import Button from 'primevue/button'
import InputText from 'primevue/inputtext'
import Select from 'primevue/select'

import AccessoBloccatoPanel from '../../core/components/AccessoBloccatoPanel.vue'
import LookupSelect from '../../core/components/LookupSelect.vue'
import PageActionsBar from '../../core/components/PageActionsBar.vue'
import ListaConfigStatusTag from '../../core/components/ListaConfigStatusTag.vue'
import ReadonlyBadge from '../../core/components/ReadonlyBadge.vue'
import UtilityPerRuoloSelect from '../../core/components/UtilityPerRuoloSelect.vue'
import ListaConfigurabile from '../../core/components/ListaConfigurabile.vue'
import LineagePraticaCell from '../_shared/lineage/LineagePraticaCell.vue'
import LineageFaseTag from '../_shared/lineage/LineageFaseTag.vue'
import ExportDialog from '../../core/components/ExportDialog.vue'
import { useInjectBlocked } from '../../core/composables/useReadonlyMode'
import { useListaConfigurabilePage } from '../../core/composables/useListaConfigurabilePage'
import { useStoreFilterBindings } from '../../core/composables/useStoreFilterBindings'
import { useTabFreshness } from '../../core/composables/useTabFreshness'
import { useIngressoDaQuery } from '../../core/composables/useIngressoDaQuery'
import { FORME_ID, idNellaForma } from '../../core/utils/idNellaForma'
import { TAB_ENTITIES, TIPO_RUOLO, MANAGE_ICONS, STATUS_ICONS } from '../../core/constants'
import { statoDocFiscaleSeverity } from '../../core/utils/severity'
import { exportFatture } from '../api/fatture'
import { useFattureStore } from '../stores/fatture'
import FiltroPeriodo from '../../core/components/FiltroPeriodo.vue'
import FiltriLista from '../../core/components/FiltriLista.vue'
import FiltroToggle from '../../core/components/FiltroToggle.vue'

const emit = defineEmits(['row-click'])
const { t } = useI18n()
const store = useFattureStore()
const isBlocked = useInjectBlocked()

const {
  searchText, onPage, onSort, applyFilters, paginatorProps, tablePage,
  listaRef, dirty,
  exportDialogVisible, exportLoading, onExportConfirm, onConfigLoaded, pageActions,
  perimetroBloccato,
} = useListaConfigurabilePage(store, {
  exportFn: exportFatture,
  getExportParams: (fmt) => buildExportParams(fmt),
})

// --- Filtri (toolbar caller), legati allo store dal BB ---
const { bindSelect, bindPeriodo, bindToggle } = useStoreFilterBindings(store, applyFilters)
const { value: statoFilter, onChange: onStatoChange } = bindSelect('stato_codice_interno')
const { value: naturaFilter, onChange: onNaturaChange } = bindSelect('natura_doc_codice')
const { value: utilityFilter, onChange: onUtilityChange } = bindSelect('utility_id')
const { value: usciteDalLotto, onChange: onUsciteDalLottoChange } = bindToggle('uscite_dal_lotto')
// Il periodo e' UN filtro con due estremi: un binding, un componente.
const periodo = bindPeriodo()

// ⭐ La natura è un vocabolario CHIUSO e cortissimo (tre valori): un Select
// statico, non un lookup — un round-trip per tre voci è lavoro sprecato, e il
// vocabolario è lo stesso che il BE filtra su `natura_doc_codice`.
const opzioniNatura = [
  { value: 'FATTURA', label: t('vendite.fatture.natura_fattura') },
  { value: 'NOTA_CREDITO', label: t('vendite.fatture.natura_nota_credito') },
  { value: 'NOTA_DEBITO', label: t('vendite.fatture.natura_nota_debito') },
]

// Scopo: i parametri dell'export = QUELLI DELLA LISTA a video, dalla sede
//        unica dello store (`paramsFiltro`: ricerca, filtri di dominio col nome
//        sul filo, ordinamento). ⛔ Fino al 2026-09-18 questo blocco ricostruiva i
//        filtri a mano, e ne aveva perso uno: `id_fiscale`, il criterio del
//        collegamento dai soggetti. Un export che se li ricostruisce esporta un
//        insieme DIVERSO da quello a video appena se ne aggiunge uno, e nessuno
//        se ne accorge finche' qualcuno non confronta il file con la schermata.
function buildExportParams(format) {
  return { formato: format, ...store.paramsFiltro() }
}

// `<ListaConfigurabile>` emette `data` direttamente (non l'evento PrimeVue).
function onRowClick(data) { emit('row-click', data) }

// ------------------------------------------------- arrivo da un COLLEGAMENTO
// ⭐ Le liste SOGGETTI e CLIENTI mandano qui con una voce del kebab: la prima
//    per identificativo fiscale, la seconda per id del billing account.
//    ⚠️ Sono due criteri DIVERSI e non intercambiabili: un soggetto può avere
//    più billing account, quindi «le fatture del soggetto» è un insieme più
//    largo di «le fatture del conto».
//
// ⛔ È il PRIMO filtro da URL dell'applicazione — i quattro `route.query` che
//    esistevano aprono un drawer (`?open=`) o scelgono una scheda. Da qui il
//    banner: una lista che mostra 8 righe su 18 senza dire perché è la stessa
//    trappola che questo dominio ha già pagato più volte — un elenco filtrato e
//    uno completo si leggono uguali.
// ⭐ `useIngressoDaQuery` (2026-12-08, D15 di brief-fe-content-tab-piu-schede-
//    stessa-pagina): guard sulla rotta, `watch` e `onActivated`, query tolta in
//    una `replace`, link consumato solo dalla scheda attiva. Prima era letto a
//    mano nel solo `onMounted`: con la pagina gia' aperta il collegamento non
//    arrivava. Tolto dall'URL, un ricaricamento riparte dai filtri iniziali
//    (D9), come ogni altro filtro.
// ⭐ Il collegamento sta nello STORE (`collegamento`, `collegamentoAttivo`):
//    torna con gli ultimi filtri della pagina (D8), e il banner con lui.
// Scopo: il collegamento portato dai parametri d'arrivo, o `null`. Una sede
//        sola per il gestore del link e per il primo caricamento: se i due
//        decidessero a parte, `?ba=abc` farebbe saltare il caricamento senza
//        applicare niente (lista vuota).
// ⚠️ L'identificativo fiscale VINCE sul conto: e' l'insieme piu' largo.
function collegamentoArrivato(arrivati) {
  const idFiscale = testoArrivato(arrivati.id_fiscale)
  if (idFiscale) return { idFiscale }
  // ⛔ `idNellaForma`, non un cast nudo: `?ba=abc` diventerebbe `NaN` e
  //    finirebbe nella query come filtro illeggibile invece di essere ignorato.
  const billingAccountId = idNellaForma(arrivati.ba, FORME_ID.INTERO)
  if (billingAccountId == null) return null
  // L'etichetta viaggia nell'URL perché chi manda la conosce già: farla
  // risolvere qui costerebbe una chiamata per mostrare un nome che il
  // chiamante aveva in mano.
  return { billingAccountId, etichetta: testoArrivato(arrivati.eti) }
}

function testoArrivato(grezzo) {
  return typeof grezzo === 'string' ? grezzo.trim() : ''
}

function collega(arrivati) {
  const c = collegamentoArrivato(arrivati)
  if (c) store.applicaCollegamento(c)
}

// ⚠️ UN'applicazione per link: la fa `id_fiscale` quando c'e', altrimenti `ba`
//    (gli arrivati contengono solo i parametri presenti). `eti` serve solo a
//    `ba`: dichiarata col gestore vuoto perche' esca dalla query con gli altri.
const { arrivatiAlMontaggio } = useIngressoDaQuery({
  nomeRotta: 'vendite-fatture',
  gestori: {
    id_fiscale: (_, arrivati) => collega(arrivati),
    ba: (_, arrivati) => { if (!('id_fiscale' in arrivati)) collega(arrivati) },
    eti: () => {},
  },
})

const etichettaCollegamento = computed(() => {
  const c = store.collegamentoAttivo
  if (!c) return ''
  // Con un filtro data rimesso dall'operatore la frase sulle date si toglie
  // (`collegamentoSenzaLimiteData`): direbbe il falso.
  const senzaData = store.collegamentoSenzaLimiteData
  if (c.idFiscale) {
    return senzaData
      ? t('vendite.fatture.collegamento_soggetto', { valore: c.idFiscale })
      : t('vendite.fatture.collegamento_soggetto_con_data', { valore: c.idFiscale })
  }
  return senzaData
    ? t('vendite.fatture.collegamento_cliente', { valore: c.etichetta })
    : t('vendite.fatture.collegamento_cliente_con_data', { valore: c.etichetta })
})

useTabFreshness(store, TAB_ENTITIES.FATTURA)
// Il primo caricamento, se non lo fa il collegamento in arrivo. Il link lo dice
// il building block (`arrivatiAlMontaggio`, 2026-12-08), non `route.query`:
// e' lo stesso link che ricevono i gestori, col guard sulla rotta e sulla
// scheda attiva.
onMounted(() => {
  if (collegamentoArrivato(arrivatiAlMontaggio)) return
  store.fetchList()
})
</script>

<template>
  <div class="app-tab-content">
    <AccessoBloccatoPanel v-if="isBlocked" />

    <template v-else>
      <!-- ⛔ IL BANNER NON È DECORAZIONE. Arrivando da un collegamento la lista
           mostra un sottoinsieme, e senza dirlo si legge come l'elenco intero:
           «questo cliente ha 8 fatture» invece di «ne sto mostrando 8 delle
           18 che ci sono». È lo stesso difetto — l'elenco filtrato che sembra
           completo — che questo dominio ha già pagato sulle segnalazioni e
           sulle righe di routine del giornale.
           ⭐ E dichiara anche ciò che il collegamento TOGLIE: il pavimento
           temporale, senza il quale un soggetto con documenti vecchi
           riceverebbe «Nessuna fattura». -->
      <Message
        v-if="store.collegamentoAttivo"
        severity="info"
        class="app-mb-1"
        :closable="false"
      >
        <div class="app-msg-riga">
          <span>{{ etichettaCollegamento }}</span>
          <Button
            text
            size="small"
            :label="t('vendite.fatture.collegamento_rimuovi')"
            :icon="MANAGE_ICONS.FILTRI_PULISCI"
            @click="store.rimuoviCollegamento()"
          />
        </div>
      </Message>

      <!-- Toolbar UNICA esterna (pattern lista standard). -->
      <div class="app-page-toolbar">
        <FiltriLista :store="store" :inert="perimetroBloccato">
          <template #sempre>
            <InputText
              v-model="searchText"
              class="app-filter-w-lg"
              :placeholder="t('vendite.fatture.search_placeholder')"
            />
          </template>
          <LookupSelect
            v-model="statoFilter"
            class="app-filter-w-md"
            rel="config.stati_doc_fiscale"
            value-field="codice_interno"
            :placeholder="t('vendite.fatture.filtro_stato')"
            show-clear
            @change="onStatoChange"
          />
          <Select
            v-model="naturaFilter"
            class="app-filter-w-md"
            :options="opzioniNatura"
            option-label="label"
            option-value="value"
            :placeholder="t('vendite.fatture.filtro_natura')"
            show-clear
            @update:model-value="onNaturaChange"
          />
          <UtilityPerRuoloSelect
            v-model="utilityFilter"
            class="app-filter-w-md"
            :tipo-ruolo-codice="TIPO_RUOLO.CLIENTE"
            :placeholder="t('vendite.fatture.filtro_utility')"
            show-clear
            apply-default
            @change="onUtilityChange"
          />
          <!-- ⚠️ È la data del DOCUMENTO, non la competenza della commessa:
               è la ragione per cui questa lista esiste. -->
          <FiltroPeriodo :periodo="periodo" />
          <FiltroToggle
            v-model="usciteDalLotto"
            :label="t('vendite.fatture.filtro_uscite_dal_lotto')"
            :hint="t('vendite.fatture.filtro_uscite_dal_lotto_hint')"
            :count="store.usciteDalLottoCount"
            @change="onUsciteDalLottoChange"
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
        codice="vendite.fatture"
        :rows="store.items"
        :total="store.totalRecords"
        :loading="store.loading"
        :paginator-options="paginatorProps"
        :page="tablePage"
        :sort-field="paginatorProps.sortField"
        :sort-order="paginatorProps.sortOrder"
        @page="onPage"
        @sort="onSort"
        @row-click="onRowClick"
        @config-loaded="onConfigLoaded"
      >
        <!-- ⚠️ I nomi degli slot sono i `codice` di QUESTA lista a catalogo, e
             NON coincidono con quelli delle sorelle: qui il DB ha chiamato le
             colonne `natura_doc_descrizione` / `stato_descrizione` /
             `pratica_numero`, sui contratti si chiamano `natura` / `stato` /
             `pratica`. Uno slot col nome sbagliato non dà nessun errore: la
             cella ripiega sul valore grezzo e i Tag colorati spariscono in
             silenzio. Il nome si legge dal seed, mai dalla lista sorella.

             Numero: NULL finché il documento non è numerato. Mai una cella
             vuota — su un documento fiscale un vuoto si legge come dato perso
             invece che come stato del processo. -->
        <template #cell-numero="{ data }">{{ data.numero || '—' }}</template>

        <!-- ⚠️ La natura NON ha slot: il seed dichiara `formato = natura_doc` e
             `CellaConfigurabile` la rende con `NaturaDocTag` (dal 18/09, come
             `yesno`). La nota di credito non è un'anomalia: severity neutra, mai
             `danger` — e il totale negativo si mostra com'è, perché è il
             documento a essere di segno opposto. -->

        <template #cell-stato_descrizione="{ data }">
          <Tag
            :value="data.stato_descrizione"
            :severity="statoDocFiscaleSeverity(data.stato_codice_interno)"
          />
          <Tag v-if="data.in_correzione" severity="warn" class="ml-05" :value="t('vendite.fatture.correzione.segno')" />
          <Tag v-if="data.uscita_dal_lotto" severity="secondary" class="ml-05" :value="t('vendite.fatture.col_uscita_dal_lotto')" />
        </template>

        <!-- Colonne lineage, come sulle sorelle. -->
        <template #cell-pratica_numero="{ data }">
          <LineagePraticaCell
            :pratica-id="data.pratica_id"
            :pratica-numero="data.pratica_numero"
            :n-pratiche="data.n_pratiche"
          />
        </template>
        <template #cell-fase="{ data }">
          <LineageFaseTag :fase="data.fase" />
        </template>

        <template #empty>
          <div class="app-empty-state">
            <i :class="STATUS_ICONS.VUOTO" />
            <p>{{ t('vendite.fatture.nessuna_fattura') }}</p>
          </div>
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
