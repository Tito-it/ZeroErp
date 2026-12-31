<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: un evento nell'agenda. Chi l'ha creato lo modifica, ne salta una data e
//        lo elimina; gli altri lo leggono.
// Note: non e' un'attivita': niente stato, niente scadenza, e passato non e'
//       «scaduto». Chi lo puo' cambiare lo dice `mio`, dal database.
import { computed } from 'vue'
import { useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import Tag from 'primevue/tag'
import RowActionsMenu from './RowActionsMenu.vue'
import { eliminaEventoAgenda, saltaDataEventoAgenda } from '../api/agenda'
import { BERSAGLIO_TIPI } from '../bersagli'
import { azioniDaBersagli } from '../bersaglioGesto'
import { useApiHandler } from '../composables/useApiHandler'
import { useConfirmAction } from '../composables/useConfirmAction'
import { useNotify } from '../composables/useNotify'
import { useTabEvents } from '../composables/useTabEvents'
import { COLLEGATO_EVENTO, MANAGE_ICONS, TAB_ENTITIES, VISIBILITA_EVENTO } from '../constants'
import { quandoEvento, rottaVoce } from '../utils/agenda'
import { displayDate } from '../utils/date'
import { useAuthStore } from '../../stores/auth'

const props = defineProps({
  // Una riga di `pratiche.fn_agenda_eventi`: un'occorrenza.
  evento: { type: Object, required: true },
  // Si guardano piu' aziende insieme: si dice di quale e'.
  conEmittente: { type: Boolean, default: false },
})
const emit = defineEmits(['modifica'])

const { t } = useI18n()
const router = useRouter()
const auth = useAuthStore()
const notify = useNotify()
const { confirmAction, confirmDelete } = useConfirmAction()
const { execute, loading } = useApiHandler()
const { emitDataChanged } = useTabEvents()

const dettagli = computed(() => {
  const { mio, proprietario, reparto, visibilita, emittente_ragione_sociale } = props.evento
  return [
    mio ? null : t('core.agenda.evento.di', { chi: proprietario }),
    visibilita === VISIBILITA_EVENTO.REPARTO ? t('core.agenda.evento.reparto', { reparto }) : null,
    props.conEmittente ? emittente_ragione_sociale : null,
  ].filter(Boolean).join(' · ')
})

const collegato = computed(() => {
  const { collegato_tipo, collegato_leggibile, collegato_codice, collegato_descrizione } = props.evento
  if (!collegato_tipo) return ''
  if (!collegato_leggibile) return t(`core.agenda.evento.collegato_nascosto.${collegato_tipo}`)
  return [collegato_codice, collegato_descrizione].filter(Boolean).join(' · ')
})

// Scopo: un gesto che cambia la serie. Si annuncia anche su un rifiuto: di
//        solito l'evento e' stato tolto altrove, e la riga a video e' vecchia.
async function esegui(chiamata, messaggio) {
  const { evento_uid } = props.evento
  const esito = await execute(chiamata)
  if (esito !== null) notify.success(messaggio(esito))
  emitDataChanged(TAB_ENTITIES.EVENTO_AGENDA, evento_uid)
}

function salta() {
  const { evento_uid, giorno, titolo } = props.evento
  confirmAction({
    header: t('core.agenda.evento.salta'),
    message: t('core.agenda.evento.salta_conferma', { titolo, giorno: displayDate(giorno) }),
    acceptLabel: t('core.agenda.evento.salta'),
    acceptIcon: MANAGE_ICONS.SALTA_DATA,
    onAccept: () => esegui(
      () => saltaDataEventoAgenda(evento_uid, giorno),
      ({ serie_continua }) => t(`core.agenda.evento.${serie_continua ? 'saltata' : 'saltata_ultima'}`)),
  })
}

function elimina() {
  const { evento_uid, ripeti_unita, titolo } = props.evento
  const onAccept = () => esegui(() => eliminaEventoAgenda(evento_uid), () => t('core.agenda.evento.eliminato'))
  if (!ripeti_unita) {
    confirmDelete(titolo, onAccept)
    return
  }
  confirmAction({
    header: t('core.agenda.evento.elimina_serie'),
    message: t('core.agenda.evento.elimina_serie_conferma', { titolo }),
    danger: true,
    onAccept,
  })
}

// La pratica si apre com'e'; il cliente dalla scheda del suo soggetto, che non
// chiede una rotta dal conto.
const apriCollegato = computed(() => {
  const { collegato_tipo, collegato_leggibile, collegato_id, collegato_soggetto_id } = props.evento
  if (!collegato_leggibile) return []
  if (collegato_tipo === COLLEGATO_EVENTO.PRATICA) {
    return [{
      key: 'apri',
      label: t('core.agenda.evento.apri_collegato'),
      icon: MANAGE_ICONS.VAI_A,
      command: () => router.push(rottaVoce({ pratica_id: collegato_id })),
    }]
  }
  return azioniDaBersagli([{ tipo: BERSAGLIO_TIPI.SOGGETTO, id: String(collegato_soggetto_id) }], auth)
    .map(a => ({ key: 'apri', label: a.label, icon: a.icon, command: a.esegui }))
})

const azioni = computed(() => {
  if (!props.evento.mio) return apriCollegato.value
  const serie = !!props.evento.ripeti_unita
  return [
    ...apriCollegato.value,
    {
      key: 'modifica',
      label: t('common.edit'),
      icon: MANAGE_ICONS.EDIT,
      disabled: loading.value,
      command: () => emit('modifica'),
    },
    {
      key: 'salta',
      label: t('core.agenda.evento.salta'),
      icon: MANAGE_ICONS.SALTA_DATA,
      visible: serie,
      disabled: loading.value,
      command: salta,
    },
    {
      key: 'elimina',
      label: serie ? t('core.agenda.evento.elimina_serie') : t('common.delete'),
      icon: MANAGE_ICONS.DELETE,
      severity: 'danger',
      disabled: loading.value,
      command: elimina,
    },
  ]
})
</script>

<template>
  <div class="app-voce-registro app-voce-azioni">
    <div class="app-voce-azioni__testo">
      <div class="app-voce-azioni__riga">
        <Tag :value="t('core.agenda.evento.etichetta')" class="evento-etichetta" />
        <strong>{{ evento.titolo }}</strong>
        <Tag v-if="evento.ripeti_unita" :value="t('core.agenda.evento.si_ripete')" severity="secondary" />
      </div>
      <small>{{ quandoEvento(evento, t) }}</small>
      <small v-if="dettagli" class="app-text-muted">{{ dettagli }}</small>
      <small v-if="collegato" class="app-text-muted">{{ collegato }}</small>
      <span v-if="evento.note" class="evento-note">{{ evento.note }}</span>
    </div>
    <RowActionsMenu
      v-if="azioni.length > 0"
      :row="evento"
      :actions="azioni"
      :disable-when-inactive="false"
      force-compact
    />
  </div>
</template>

<style scoped>
/* Il colore degli eventi, lo stesso del calendario e del punto della settimana. */
.evento-etichetta {
  background: color-mix(in srgb, var(--app-evento-color) 16%, transparent);
  color: var(--app-evento-color);
}

.evento-note {
  white-space: pre-line;
  overflow-wrap: anywhere;
}
</style>
