<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: una richiesta all'amministratore nell'agenda, coi suoi gesti. Chi ha
//        chiesto la ritira o segna letta la risposta; il `SUPER_ADMIN` la
//        prende in carico e risponde.
// Note: ⚠️ Per lavorare una richiesta il SUPER_ADMIN deve stare nella sua azienda
//       (lo pretende il database). Se ne ha aperta un'altra, l'unico gesto e'
//       passarci: la pagina riparte dalla home, e la richiesta e' qui.
//       Da che parte sta chi legge lo dice il tipo della voce; quali azioni sono
//       possibili, i campi della riga (`aperta`, `ritirabile`), calcolati dal
//       database.
import { computed } from 'vue'
import { useI18n } from 'vue-i18n'
import Tag from 'primevue/tag'
import RowActionsMenu from './RowActionsMenu.vue'
import { prendiInCaricoFlusso } from '../api/flussi'
import { ritiraRichiesta, segnaRispostaLetta } from '../api/richiesteAmministratore'
import { azioniDaBersagli } from '../bersaglioGesto'
import { useApiHandler } from '../composables/useApiHandler'
import { useCambioEmittente } from '../composables/useCambioEmittente'
import { useConfirmAction } from '../composables/useConfirmAction'
import { useTabEvents } from '../composables/useTabEvents'
import { MANAGE_ICONS, STATO_FLUSSO, STATO_PRATICA, TAB_ENTITIES, TIPO_VOCE_AGENDA } from '../constants'
import { displayDate } from '../utils/date'
import { labelOrCode } from '../utils/i18nLabel'
import { useAuthStore } from '../../stores/auth'

const props = defineProps({
  // Una voce di `pratiche.fn_agenda_voci` con la colonna `richiesta` piena.
  voce: { type: Object, required: true },
})
const emit = defineEmits(['rispondi'])

const { t, te } = useI18n()
const auth = useAuthStore()
const { confirmAction } = useConfirmAction()
const { chiediCambio, inCorso: cambioInCorso } = useCambioEmittente()
const { execute, loading } = useApiHandler()
const { emitDataChanged } = useTabEvents()

const riga = computed(() => props.voce.richiesta)
const daChiudere = computed(() => props.voce.tipo === TIPO_VOCE_AGENDA.RICHIESTA_DA_CHIUDERE)
const occupato = computed(() => loading.value || cambioInCorso.value)

// Scopo: un gesto sulla richiesta. La richiesta e' una pratica: l'annuncio fa
//        rileggere pannello, calendario e lista delle pratiche. Anche su un
//        rifiuto: di solito vuol dire che qualcun altro l'ha gia' lavorata.
async function esegui(chiamata, successMessage) {
  const { pratica_id } = riga.value
  await execute(chiamata, { successMessage })
  emitDataChanged(TAB_ENTITIES.PRATICA, pratica_id)
}

function nellaMiaAzienda() {
  const scelta = auth.emittenteAttivo?.emittente_fiscale_id ?? null
  return scelta === null || scelta === riga.value.emittente_fiscale_id
}

function gestiDiChiRisponde() {
  const { aperta, flusso_id, in_carico_risorsa_umana_id, stato_flusso } = riga.value
  if (!aperta) return []
  const voci = []
  if (!in_carico_risorsa_umana_id && stato_flusso === STATO_FLUSSO.DA_ESEGUIRE) {
    voci.push({
      key: 'prendi',
      label: t('core.richiesta_amministratore.prendi'),
      icon: MANAGE_ICONS.CONFIRM,
      disabled: occupato.value,
      command: () => esegui(
        () => prendiInCaricoFlusso(flusso_id), t('core.richiesta_amministratore.presa')),
    })
  }
  voci.push({
    key: 'rispondi',
    label: t('core.richiesta_amministratore.rispondi'),
    icon: MANAGE_ICONS.SEND,
    disabled: occupato.value,
    command: () => emit('rispondi', riga.value),
  })
  return voci
}

function gestiDiChiHaChiesto() {
  const { pratica_id, risposta_da_leggere, ritirabile } = riga.value
  const voci = []
  if (risposta_da_leggere) {
    voci.push({
      key: 'letta',
      label: t('core.richiesta_amministratore.segna_letta'),
      icon: MANAGE_ICONS.CONFIRM,
      disabled: occupato.value,
      command: () => esegui(() => segnaRispostaLetta(pratica_id)),
    })
  }
  if (ritirabile) {
    voci.push({
      key: 'ritira',
      label: t('core.richiesta_amministratore.ritira'),
      icon: MANAGE_ICONS.ANNULLA,
      severity: 'danger',
      disabled: occupato.value,
      command: () => confirmAction({
        header: t('core.richiesta_amministratore.ritira'),
        message: t('core.richiesta_amministratore.ritira_conferma'),
        acceptLabel: t('core.richiesta_amministratore.ritira'),
        danger: true,
        onAccept: () => esegui(
          () => ritiraRichiesta(pratica_id), t('core.richiesta_amministratore.ritirata')),
      }),
    })
  }
  return voci
}

const azioni = computed(() => {
  const { emittente_fiscale_id, emittente_ragione_sociale, target_chiave, target_tipo } = riga.value
  if (daChiudere.value && !nellaMiaAzienda()) {
    return [{
      key: 'passa',
      label: t('core.richiesta_amministratore.passa_azienda', { nome: emittente_ragione_sociale }),
      icon: MANAGE_ICONS.VAI_A,
      disabled: occupato.value,
      command: () => chiediCambio(emittente_fiscale_id, emittente_ragione_sociale),
    }]
  }
  const apri = azioniDaBersagli([{ tipo: target_tipo, id: target_chiave }], auth)
    .map(a => ({ key: 'apri', label: a.label, icon: a.icon, command: a.esegui }))
  return [...apri, ...(daChiudere.value ? gestiDiChiRisponde() : gestiDiChiHaChiesto())]
})

// Lo stato della richiesta in un tag, dal punto di vista di chi legge.
const stato = computed(() => {
  const { esito, in_carico_risorsa_umana_id, risposta_da_leggere, stato_flusso, stato_pratica } = riga.value
  if (risposta_da_leggere) {
    return { label: t(`core.richiesta_amministratore.esiti.${esito}`), severity: 'info' }
  }
  // Sospesa e' la pratica o il suo passo, come nella fascia dell'agenda.
  if (stato_pratica === STATO_PRATICA.SOSPESA || stato_flusso === STATO_FLUSSO.SOSPESO) {
    return { label: t('core.richiesta_amministratore.sospesa'), severity: 'secondary' }
  }
  if (in_carico_risorsa_umana_id) {
    return { label: t('core.richiesta_amministratore.in_carico'), severity: 'info' }
  }
  return { label: t('core.richiesta_amministratore.in_attesa'), severity: 'warn' }
})
</script>

<template>
  <div class="app-voce-registro app-voce-azioni">
    <div class="app-voce-azioni__testo">
      <div class="app-voce-azioni__riga">
        <Tag :value="t(`core.agenda.tipi.${voce.tipo}`)" severity="secondary" />
        <strong>{{ labelOrCode(t, te, riga.target_etichetta_key, riga.target_tipo) }}</strong>
        <Tag :value="stato.label" :severity="stato.severity" />
        <small class="app-text-muted">{{ riga.pratica_codice }}</small>
      </div>
      <small v-if="daChiudere" class="app-text-muted">
        {{ t('core.richiesta_amministratore.da_chi', {
          chi: riga.richiedente || '—', azienda: riga.emittente_ragione_sociale }) }}
      </small>
      <small v-if="riga.aperta && riga.data_scadenza" class="app-text-muted">
        {{ t('core.richiesta_amministratore.entro', { data: displayDate(riga.data_scadenza) }) }}
      </small>
      <span v-if="riga.nota" class="richiesta-libero">{{ riga.nota }}</span>
      <span v-if="riga.risposta" class="richiesta-libero">
        <strong>{{ t('core.richiesta_amministratore.risposta') }}:</strong> {{ riga.risposta }}
      </span>
    </div>
    <RowActionsMenu
      :row="riga"
      :actions="azioni"
      :disable-when-inactive="false"
      force-compact
    />
  </div>
</template>

<style scoped>
.richiesta-libero {
  white-space: pre-line;
  overflow-wrap: anywhere;
}
</style>
