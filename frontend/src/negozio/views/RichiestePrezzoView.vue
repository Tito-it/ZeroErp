<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: le richieste di prezzo che i clienti fanno dal carrello del negozio:
//        l'operatore da' un prezzo con la sua scadenza, o rifiuta col motivo
//        (guida negozio-area-clienti §7). Finche' non lo fa, il carrello del
//        cliente non si conferma.
// ⭐ Se una richiesta si puo' ancora decidere, e se l'avviso si puo' far
//    ripartire, lo dice il DB sulla riga (BB `useAzioneRiga`). Chi puo' farlo
//    lo dice l'azione `rispondi_prezzo_negozio`, dell'area del negozio: senza,
//    la lista si legge e i gesti non ci sono.
import { onActivated, onMounted, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import InputText from 'primevue/inputtext'
import Select from 'primevue/select'
import Tag from 'primevue/tag'
import FiltriLista from '../../core/components/FiltriLista.vue'
import ListaConfigStatusTag from '../../core/components/ListaConfigStatusTag.vue'
import ListaConfigurabile from '../../core/components/ListaConfigurabile.vue'
import MotivoDialog from '../../core/components/MotivoDialog.vue'
import PageActionsBar from '../../core/components/PageActionsBar.vue'
import RowActionsMenu from '../../core/components/RowActionsMenu.vue'
import { useActionPermission } from '../../core/composables/useActionPermission'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useAzioneRiga } from '../../core/composables/useAzioneRiga'
import { useListaConfigurabilePage } from '../../core/composables/useListaConfigurabilePage'
import { useStoreFilterBindings } from '../../core/composables/useStoreFilterBindings'
import {
  AZIONE_RIGA_RICHIESTA_PREZZO, MANAGE_ICONS, STATO_INVIO_NEGOZIO, STATO_RICHIESTA_PREZZO,
} from '../../core/constants'
import { formatCurrency } from '../../core/utils/format'
import { labelOrCode } from '../../core/utils/i18nLabel'
import { buildOptionsConTutti } from '../../core/utils/options'
import { statoInvioNegozioSeverity, statoRichiestaPrezzoSeverity } from '../../core/utils/severity'
import { rifiutaRichiestaPrezzo, ripartiAvvisoPrezzo, rispondiRichiestaPrezzo } from '../api'
import RispondiPrezzoDialog from '../components/RispondiPrezzoDialog.vue'
import { NEGOZIO_ACTIONS } from '../constants'
import { useNegozioRichiestePrezzoStore } from '../stores/richiestePrezzo'

const { t, te } = useI18n()
const store = useNegozioRichiestePrezzoStore({ diCasa: true })
const { isAllowed: puoDecidere } = useActionPermission(NEGOZIO_ACTIONS.RISPONDI_PREZZO)
const { execute, loading, campiErrati } = useApiHandler()
const risposta = useAzioneRiga(AZIONE_RIGA_RICHIESTA_PREZZO.RISPONDI)
const rifiuto = useAzioneRiga(AZIONE_RIGA_RICHIESTA_PREZZO.RIFIUTA)
const ripartenza = useAzioneRiga(AZIONE_RIGA_RICHIESTA_PREZZO.RIPARTI_AVVISO)

const {
  searchText, applyFilters, onPage, onSort, paginatorProps, tablePage, reload,
  listaRef, dirty, onConfigLoaded, pageActions, perimetroBloccato,
} = useListaConfigurabilePage(store)

onMounted(reload)
// Al rientro nella scheda la coda dev'essere quella di adesso.
onActivated(reload)

const statoLabel = (stato) => labelOrCode(t, te, `shop.richieste_prezzo.stato.${stato}`, stato)
const avvisoLabel = (stato) => labelOrCode(t, te, `shop.stato_invio.${stato}`, stato)

const { bindSelect } = useStoreFilterBindings(store, applyFilters)
const { value: statoFilter, onChange: onStatoChange } = bindSelect('stato')
const statoOptions = buildOptionsConTutti(t, Object.values(STATO_RICHIESTA_PREZZO).map((stato) => ({
  value: stato, label: statoLabel(stato),
})))

// Un gesto per volta: 'rispondi' | 'rifiuta', sulla riga scelta.
const gesto = ref(null)
const scelta = ref(null)

function apri(quale, riga) {
  scelta.value = riga
  gesto.value = quale
}
const chiudi = (visibile) => { if (!visibile) gesto.value = null }

// Il dialog si chiude solo a gesto riuscito. ⚠️ La lista si rilegge anche a
// gesto rifiutato: la richiesta puo' essere appena stata decisa da un collega.
async function esegui(chiamata, messaggio) {
  const esito = await execute(chiamata, { successMessage: messaggio })
  if (esito !== null) gesto.value = null
  await reload()
}

const confermaRisposta = (payload) => esegui(
  () => rispondiRichiestaPrezzo(scelta.value.riga_id, payload), t('shop.richieste_prezzo.risposta_data'),
)
const confermaRifiuto = (motivo) => esegui(
  () => rifiutaRichiestaPrezzo(scelta.value.riga_id, motivo), t('shop.richieste_prezzo.rifiutata'),
)
const riparti = (riga) => esegui(
  () => ripartiAvvisoPrezzo(riga.riga_id), t('shop.richieste_prezzo.avviso_ripartito'),
)

function buildRowActions(riga) {
  return [
    {
      key: 'rispondi', label: t('shop.richieste_prezzo.rispondi'), icon: MANAGE_ICONS.APPROVE,
      severity: 'primary', visible: puoDecidere.value,
      disabled: risposta.bloccata(riga), tooltip: risposta.motivo(riga),
      command: () => apri('rispondi', riga),
    },
    {
      key: 'rifiuta', label: t('shop.richieste_prezzo.rifiuta'), icon: MANAGE_ICONS.REJECT,
      severity: 'danger', visible: puoDecidere.value,
      disabled: rifiuto.bloccata(riga), tooltip: rifiuto.motivo(riga),
      command: () => apri('rifiuta', riga),
    },
    {
      // Solo sull'avviso fallito: sulle altre righe non e' un gesto da spiegare.
      key: 'riparti', label: t('shop.richieste_prezzo.riparti_avviso'), icon: MANAGE_ICONS.RIPROVA,
      visible: puoDecidere.value && riga.avviso_stato === STATO_INVIO_NEGOZIO.FALLITA,
      disabled: ripartenza.bloccata(riga), tooltip: ripartenza.motivo(riga),
      command: () => riparti(riga),
    },
  ]
}
</script>

<template>
  <div class="app-page">
    <div class="app-page-toolbar">
      <FiltriLista :store="store" :inert="perimetroBloccato">
        <template #sempre>
          <InputText
            v-model="searchText"
            class="app-filter-w-lg"
            :placeholder="t('shop.richieste_prezzo.cerca')"
          />
        </template>
        <Select
          v-model="statoFilter" class="app-filter-w-md"
          :options="statoOptions" option-label="label" option-value="value"
          :placeholder="t('shop.richieste_prezzo.col_stato')"
          @change="onStatoChange"
        />
      </FiltriLista>
      <PageActionsBar :actions="pageActions">
        <template #suffix><ListaConfigStatusTag :dirty="dirty" /></template>
      </PageActionsBar>
    </div>

    <ListaConfigurabile
      ref="listaRef"
      codice="shop.richieste_prezzo"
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
      <template #cell-stato="{ data }">
        <Tag :value="statoLabel(data.stato)" :severity="statoRichiestaPrezzoSeverity(data.stato)" />
      </template>
      <!-- Un prezzo unitario puo' avere piu' di due decimali. -->
      <template #cell-risposta_prezzo="{ data }">
        {{ formatCurrency(data.risposta_prezzo, { maximumFractionDigits: 6, placeholder: '' }) }}
      </template>
      <template #cell-avviso_stato="{ data }">
        <Tag
          v-if="data.avviso_stato" v-tooltip.bottom="data.avviso_ultimo_errore || undefined"
          :value="avvisoLabel(data.avviso_stato)" :severity="statoInvioNegozioSeverity(data.avviso_stato)"
        />
      </template>
      <template #actions="{ data }">
        <RowActionsMenu :row="data" :actions="buildRowActions(data)" />
      </template>
    </ListaConfigurabile>

    <RispondiPrezzoDialog
      :visible="gesto === 'rispondi'"
      :richiesta="scelta"
      :loading="loading"
      :campi-errati="campiErrati"
      @update:visible="chiudi"
      @conferma="confermaRisposta"
    />
    <MotivoDialog
      :visible="gesto === 'rifiuta'"
      :header="t('shop.richieste_prezzo.rifiuta')"
      :label="t('shop.richieste_prezzo.col_rifiuto_motivo')"
      obbligatorio
      :loading="loading"
      :invalid="campiErrati.includes('motivo')"
      :save-label="t('shop.richieste_prezzo.rifiuta')"
      save-severity="danger"
      @update:visible="chiudi"
      @conferma="confermaRifiuto"
    >
      <p>{{ t('shop.richieste_prezzo.rifiuta_spiegazione', { cliente: scelta?.cliente_ragione_sociale ?? '' }) }}</p>
    </MotivoDialog>
  </div>
</template>
