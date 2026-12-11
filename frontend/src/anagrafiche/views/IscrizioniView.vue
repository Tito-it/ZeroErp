<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: La coda delle domande d'iscrizione per l'operatore (R-B6-1 del
//        brief-db-accessi-area-clienti; guida architettura-multi-face-auth
//        §8.2 punto 4): le domande che la conferma non decide da sola
//        arrivano qui in `RICHIESTA`, e l'operatore le approva o le rifiuta.
// ⭐ La pagina possiede la DECISIONE, dal kebab della lista e dal drawer del
//    dettaglio (che emette solo il gesto): una conferma per «Approva», il
//    `MotivoDialog` obbligatorio per «Rifiuta», l'esito dell'invito.
// ⭐ Stato e motivo si traducono dalle chiavi della vista (`stato_key`,
//    `motivo_key`), fail-visible (`labelOrCode`): il codice grezzo, mai il
//    percorso della chiave.
// ⭐ Chi puo' decidere lo dice il DB. L'azienda e lo stato: ogni riga porta il
//    primo motivo di `fn_check_decisione_iscrizione` (R-B6-2), e «Approva» e
//    «Rifiuta» si spengono con la sua frase (BB `useAzioneRiga`, dal registro
//    `config.azioni_riga`): la coda mostra le domande di tutte le aziende del
//    perimetro, e quelle di un'altra azienda non si decidono. Il livello
//    (`TUTTO` sul cliente): in consultazione i due gesti non si mostrano.
import { onActivated, onMounted, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import InputText from 'primevue/inputtext'
import Select from 'primevue/select'
import Tag from 'primevue/tag'
import AccessoBloccatoPanel from '../../core/components/AccessoBloccatoPanel.vue'
import FiltriLista from '../../core/components/FiltriLista.vue'
import ListaConfigStatusTag from '../../core/components/ListaConfigStatusTag.vue'
import ListaConfigurabile from '../../core/components/ListaConfigurabile.vue'
import MotivoDialog from '../../core/components/MotivoDialog.vue'
import PageActionsBar from '../../core/components/PageActionsBar.vue'
import ReadonlyBadge from '../../core/components/ReadonlyBadge.vue'
import RowActionsMenu from '../../core/components/RowActionsMenu.vue'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useAzioneRiga } from '../../core/composables/useAzioneRiga'
import { useConfirmAction } from '../../core/composables/useConfirmAction'
import { useEsitoInvito } from '../../core/composables/useEsitoInvito'
import { useListaConfigurabilePage } from '../../core/composables/useListaConfigurabilePage'
import { useNotify } from '../../core/composables/useNotify'
import { useReadonlyMode } from '../../core/composables/useReadonlyMode'
import { useStoreFilterBindings } from '../../core/composables/useStoreFilterBindings'
import { useTabEvents } from '../../core/composables/useTabEvents'
import {
  AZIONE_RIGA_ISCRIZIONE, MANAGE_ICONS, READONLY_DOMAINS, READONLY_MODELS, STATO_ISCRIZIONE, TAB_ENTITIES,
} from '../../core/constants'
import { labelOrCode } from '../../core/utils/i18nLabel'
import { buildOptionsConTutti } from '../../core/utils/options'
import { statoIscrizioneSeverity } from '../../core/utils/severity'
import { approvaIscrizione, rifiutaIscrizione } from '../api/anagrafiche'
import { useIscrizioniStore } from '../stores/iscrizioni'
import { useFigliSoggetto } from '../composables/useFigliSoggetto'
import IscrizioneDrawer from '../components/IscrizioneDrawer.vue'

const { t, te } = useI18n()
const notify = useNotify()
const { isReadonly, isBlocked } = useReadonlyMode(READONLY_DOMAINS.ANAGRAFICHE, READONLY_MODELS.CLIENTE)
const store = useIscrizioniStore({ diCasa: true })
const { execute, loading, campiErrati } = useApiHandler()
const { confirmAction } = useConfirmAction()
const { notificaEsitoInvito } = useEsitoInvito()
const { emitDataChanged } = useTabEvents()
const approvazione = useAzioneRiga(AZIONE_RIGA_ISCRIZIONE.APPROVA)
const rifiuto = useAzioneRiga(AZIONE_RIGA_ISCRIZIONE.RIFIUTA)
// Approvare fa nascere il soggetto col suo contatto e i suoi indirizzi: serve
// la scrittura anche su quelli, e il backend la pretende.
const { motivoNascita } = useFigliSoggetto()

const {
  searchText, applyFilters, onPage, onSort, paginatorProps, tablePage, reload,
  listaRef, dirty, onConfigLoaded, pageActions, perimetroBloccato,
} = useListaConfigurabilePage(store)

onMounted(reload)
// Una coda di lavoro al rientro nella scheda dev'essere quella di adesso
// (`feedback_keepalive_onactivated`).
onActivated(reload)

const { bindSelect } = useStoreFilterBindings(store, applyFilters)
const { value: statoFilter, onChange: onStatoChange } = bindSelect('stato')
const statoOptions = buildOptionsConTutti(t, Object.values(STATO_ISCRIZIONE).map((stato) => ({
  value: stato,
  label: t(`anagrafiche.iscrizioni.stato.${stato.toLowerCase()}`),
})))

function statoLabel(riga) {
  return labelOrCode(t, te, riga.stato_key, riga.stato)
}
function motivoLabel(riga) {
  return riga.motivo ? labelOrCode(t, te, riga.motivo_key, riga.motivo) : ''
}

// --- Il dettaglio ---
const drawerVisible = ref(false)
const drawerId = ref(null)
const drawerRef = ref(null)

function apri(riga) {
  drawerId.value = riga.id
  drawerVisible.value = true
}

// Dopo una decisione: la coda e, se aperto, il dettaglio. Il cliente e il
// soggetto nati dall'approvazione sono dati nuovi per le schede delle liste.
async function dopoDecisione() {
  await reload()
  if (drawerVisible.value) await drawerRef.value?.ricarica()
}

// --- Approva ---
function chiediApprova(riga) {
  confirmAction({
    header: t('anagrafiche.iscrizioni.approva'),
    message: t('anagrafiche.iscrizioni.approva_conferma', { nome: riga.ragione_sociale_completa }),
    onAccept: () => approva(riga),
  })
}

async function approva(riga) {
  const res = await execute(() => approvaIscrizione(riga.id))
  if (!res) return
  if (res.esito === STATO_ISCRIZIONE.RIFIUTATA) {
    // La veste della persona presso l'azienda era revocata: la domanda chiude.
    notify.warn(t('anagrafiche.iscrizioni.approvata_veste_revocata'))
  } else if (res.invito) {
    notificaEsitoInvito(res.invito, t('anagrafiche.iscrizioni.approvata_invito', { email: res.invito.email }))
  } else {
    notify.success(t('anagrafiche.iscrizioni.approvata'))
  }
  emitDataChanged(TAB_ENTITIES.CLIENTE)
  emitDataChanged(TAB_ENTITIES.SOGGETTO)
  await dopoDecisione()
}

// --- Rifiuta ---
const rifiutoVisibile = ref(false)
const rifiutoDi = ref(null)

function chiediRifiuta(riga) {
  rifiutoDi.value = riga
  rifiutoVisibile.value = true
}

// `motivo`: gia' ripulito dal BB, `null` se vuoto (il BB spegne il pulsante,
// e il DB lo rifiuterebbe comunque col campo `motivo`).
async function confermaRifiuta(motivo) {
  const res = await execute(
    () => rifiutaIscrizione(rifiutoDi.value.id, motivo),
    { successMessage: t('anagrafiche.iscrizioni.rifiutata') },
  )
  if (!res) return
  rifiutoVisibile.value = false
  await dopoDecisione()
}

function buildRowActions(riga) {
  const motivoApprova = approvazione.motivo(riga) ?? motivoNascita.value
  return [
    {
      key: 'apri', label: t('anagrafiche.iscrizioni.apri'), icon: MANAGE_ICONS.INSPECT,
      command: () => apri(riga),
    },
    {
      key: 'approva', label: t('anagrafiche.iscrizioni.approva'), icon: MANAGE_ICONS.APPROVE,
      severity: 'primary', visible: !isReadonly.value,
      disabled: !!motivoApprova, tooltip: motivoApprova,
      command: () => chiediApprova(riga),
    },
    {
      key: 'rifiuta', label: t('anagrafiche.iscrizioni.rifiuta'), icon: MANAGE_ICONS.REJECT,
      severity: 'danger', visible: !isReadonly.value,
      disabled: rifiuto.bloccata(riga), tooltip: rifiuto.motivo(riga),
      command: () => chiediRifiuta(riga),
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
              :placeholder="t('anagrafiche.iscrizioni.search_placeholder')"
            />
          </template>
          <Select
            v-model="statoFilter" class="app-filter-w-md"
            :options="statoOptions" option-label="label" option-value="value"
            :placeholder="t('anagrafiche.iscrizioni.col_stato')"
            @change="onStatoChange"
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
        codice="anagrafiche.iscrizioni"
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
        <template #cell-stato="{ data }">
          <Tag :value="statoLabel(data)" :severity="statoIscrizioneSeverity(data.stato)" />
        </template>
        <template #cell-motivo="{ data }">{{ motivoLabel(data) }}</template>
        <template #actions="{ data }">
          <RowActionsMenu :row="data" :actions="buildRowActions(data)" />
        </template>
      </ListaConfigurabile>
    </template>

    <IscrizioneDrawer
      ref="drawerRef"
      v-model:visible="drawerVisible"
      :iscrizione-id="drawerId"
      :puo-decidere="!isReadonly"
      @approva="chiediApprova"
      @rifiuta="chiediRifiuta"
    />

    <MotivoDialog
      v-model:visible="rifiutoVisibile"
      :header="t('anagrafiche.iscrizioni.rifiuta')"
      :label="t('anagrafiche.iscrizioni.col_motivo_rifiuto')"
      obbligatorio
      :loading="loading"
      :invalid="campiErrati.includes('motivo')"
      :save-label="t('anagrafiche.iscrizioni.rifiuta')"
      save-severity="danger"
      @conferma="confermaRifiuta"
    >
      <p>{{ t('anagrafiche.iscrizioni.rifiuta_spiegazione', { nome: rifiutoDi?.ragione_sociale_completa || '' }) }}</p>
    </MotivoDialog>
  </div>
</template>
