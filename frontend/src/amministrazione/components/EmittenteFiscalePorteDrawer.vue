<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: Le PORTE di un'azienda (brief-db-accessi-area-clienti §5.10.5,
//        punto 3): gli indirizzi — host, o host piu' percorso — da cui i suoi
//        clienti entrano nel portale. La porta dice all'accesso di QUALE azienda
//        e' la veste CLIENTE che si sta usando. Il SUPER_ADMIN ne apre una
//        nuova, corregge l'indirizzo, la spegne o la riaccende.
//        Aperto dal kebab della lista emittenti, come i tre fratelli (billing
//        account, utilities, registri).
// Note: ⛔ Una porta NON si cancella: si spegne. Un indirizzo resta occupato
//       anche da una porta spenta (il DB rifiuta con
//       `E_PORTA_INDIRIZZO_OCCUPATO`), perche' le attivazioni gia' spedite
//       portano quell'indirizzo.
//       ⭐ La forma dell'indirizzo e' del DB: si scrive com'e' («https://www.
//       x.it/clienti/») e torna canonica («x.it/clienti»). Qui non si
//       normalizza niente, si rilegge la lista dopo ogni scrittura.
//       🔴 PROVVISORIO: la `DataTable` grezza aspetta la lista a catalogo
//       `anagrafiche.emittenti_fiscali_porte`, chiesta al DB (R-PORTE-1 in
//       brief-db-accessi-area-clienti §5.10.5, decisione (c) di Tid,
//       2026-12-04). Arrivata, il drawer passa a `ListaConFormInline` +
//       `useDrawerListaConForm` come `NoteDrawer`, e `guard:datatable` torna
//       verde. Il form inline sta gia' sulla macchina unica `useFormInline`,
//       e «Disattiva/Riattiva» sul BB `useAzioniAttivo`.
import { computed, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import Column from 'primevue/column'
import DataTable from 'primevue/datatable'
import InputText from 'primevue/inputtext'
import Message from 'primevue/message'
import AppDrawer from '../../core/components/AppDrawer.vue'
import AttivoTag from '../../core/components/AttivoTag.vue'
import FormFooter from '../../core/components/FormFooter.vue'
import PageActionsBar from '../../core/components/PageActionsBar.vue'
import RowActionsMenu from '../../core/components/RowActionsMenu.vue'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useAzioniAttivo } from '../../core/composables/useAzioniAttivo'
import { useFormInline } from '../../core/composables/useFormInline'
import { useInjectReadonly } from '../../core/composables/useReadonlyMode'
import { DRAWER_WIDTH, FIELD_LENGTH, MANAGE_ICONS, STATUS_ICONS } from '../../core/constants'
import {
  createEmittentePorta,
  listEmittentePorte,
  updateEmittentePorta,
} from '../api/emittentiFiscali'

const PREFISSO = 'amministrazione.emittenti_fiscali.porte'

const { t } = useI18n()

const props = defineProps({
  visible: Boolean,
  // La PK dell'emittente: l'endpoint risolve da se' il soggetto-ruolo.
  emittenteId: { type: Number, default: null },
  emittenteRagioneSociale: { type: String, default: '' },
})

const emit = defineEmits(['update:visible', 'close'])

const isReadonly = useInjectReadonly()
// Due handler: la lettura non deve azzerare i campi in errore del form.
const lettura = useApiHandler()
const scrittura = useApiHandler()

const porte = ref([])
const indirizzo = ref('')

// Il padre del form vale solo a drawer aperto: chiudendo, il form si chiude.
const padre = computed(() => (props.visible ? props.emittenteId : null))
const {
  formMode, rigaInModifica, formAperto, nuovaRiga, apriRiga, chiudiForm, ancoraForm,
  azioneNuovaRiga,
} = useFormInline({ padre, puoModificare: () => !isReadonly.value })

const titolo = computed(() => {
  const base = t(`${PREFISSO}.drawer_title`)
  return props.emittenteRagioneSociale ? `${base} — ${props.emittenteRagioneSociale}` : base
})

const titoloForm = computed(() => (formMode.value === 'create'
  ? t(`${PREFISSO}.form_title_create`)
  : t(`${PREFISSO}.form_title_edit`)))

// Scopo: (ri)legge le porte. ⚠️ `codice` e' l'indirizzo: e' la chiave che le
//        conferme di `useAzioniAttivo` citano («Disattivare la porta {codice}?»).
async function carica() {
  if (!props.emittenteId) {
    porte.value = []
    return
  }
  const dati = await lettura.execute(() => listEmittentePorte(props.emittenteId))
  porte.value = (dati?.results || []).map(p => ({ ...p, codice: p.indirizzo }))
}

watch(() => [props.visible, props.emittenteId], ([aperto]) => {
  if (aperto) carica()
  else porte.value = []
}, { immediate: true })

// Spegnere e riaccendere passano dal verbo di modifica, con la sola chiave
// `attivo`: l'indirizzo resta com'e'.
const { azioniAttivo } = useAzioniAttivo(
  { update: (id, payload) => updateEmittentePorta(props.emittenteId, id, payload) },
  { prefisso: PREFISSO, onDone: () => carica() },
)

function nuova() {
  indirizzo.value = ''
  scrittura.campiErrati.value = []
  nuovaRiga()
}

function modifica(riga) {
  apriRiga(riga, (r) => {
    indirizzo.value = r.indirizzo
    scrittura.campiErrati.value = []
  })
}

const pageActions = computed(() => [
  azioneNuovaRiga({
    label: t(`${PREFISSO}.new`),
    tooltip: t(`${PREFISSO}.new`),
    command: nuova,
  }),
])

function buildRowActions(riga) {
  return [
    {
      key: 'modifica',
      label: t(`${PREFISSO}.action_modifica`),
      icon: MANAGE_ICONS.EDIT,
      visible: !isReadonly.value,
      allowWhenInactive: true,
      command: () => modifica(riga),
    },
    ...azioniAttivo(riga),
  ]
}

const salvabile = computed(() => indirizzo.value.trim() !== '')

// Scopo: apre la porta o ne corregge l'indirizzo. Il rifiuto (non valido,
//        occupato) arriva dal DB con la sua frase e il campo `indirizzo`.
async function salva() {
  if (!salvabile.value) return
  const payload = { indirizzo: indirizzo.value.trim() }
  const creando = formMode.value === 'create'
  const esito = await scrittura.execute(
    () => (creando
      ? createEmittentePorta(props.emittenteId, payload)
      : updateEmittentePorta(props.emittenteId, rigaInModifica.value.id, payload)),
    { successMessage: t(creando ? `${PREFISSO}.esito_crea` : `${PREFISSO}.esito_modifica`) },
  )
  if (esito === null) return
  chiudiForm()
  await carica()
}
</script>

<template>
  <AppDrawer
    :visible="visible"
    :title="titolo"
    :icon="MANAGE_ICONS.ACCESSI_WEB"
    :width="DRAWER_WIDTH.STANDARD"
    :footer="formAperto ? 'nessuno' : 'chiudi'"
    @update:visible="(v) => emit('update:visible', v)"
    @cancel="emit('close')"
  >
    <div class="app-drawer-content">
      <Message severity="info" :closable="false">{{ t(`${PREFISSO}.help`) }}</Message>

      <PageActionsBar :actions="pageActions" />

      <DataTable
        :value="porte"
        data-key="id"
        :loading="lettura.loading.value"
        class="app-datatable app-datatable--inner"
        @row-click="(e) => modifica(e.data)"
      >
        <Column field="indirizzo" :header="t(`${PREFISSO}.col_indirizzo`)">
          <template #body="{ data }"><span class="app-mono">{{ data.indirizzo }}</span></template>
        </Column>
        <Column :header="t(`${PREFISSO}.col_stato`)" style="width: 8rem">
          <template #body="{ data }"><AttivoTag :active="data.attivo" /></template>
        </Column>
        <Column style="width: 3rem">
          <template #body="{ data }">
            <RowActionsMenu :row="data" :actions="buildRowActions(data)" />
          </template>
        </Column>
        <template #empty>
          <div class="app-empty-state">
            <i :class="STATUS_ICONS.VUOTO" />
            <div>{{ t(`${PREFISSO}.empty`) }}</div>
          </div>
        </template>
      </DataTable>

      <section v-if="formAperto" :ref="ancoraForm" class="app-drawer-section">
        <h4>{{ titoloForm }}</h4>
        <div class="form-field">
          <label for="porta-indirizzo">{{ t(`${PREFISSO}.campo_indirizzo`) }}</label>
          <InputText
            id="porta-indirizzo"
            v-model="indirizzo"
            :maxlength="FIELD_LENGTH.PORTA_INDIRIZZO_MAX"
            :invalid="scrittura.campiErrati.value.includes('indirizzo')"
            :placeholder="t(`${PREFISSO}.campo_indirizzo_placeholder`)"
            fluid
            @keyup.enter="salva"
          />
          <small class="app-text-muted">{{ t(`${PREFISSO}.campo_indirizzo_hint`) }}</small>
        </div>
        <FormFooter
          :loading="scrittura.loading.value"
          :disabled="!salvabile"
          @save="salva"
          @cancel="chiudiForm"
        />
      </section>
    </div>
  </AppDrawer>
</template>
