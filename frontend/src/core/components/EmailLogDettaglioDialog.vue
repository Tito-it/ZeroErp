<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: Il dettaglio di UNA mail del registro, per lo storico: a chi e'
//        partita, quando, con quale esito, il testo inviato e gli allegati
//        scaricabili (`GET /core/email/log/{id}/`, brief-db-email-documenti-
//        stampati giro FE).
// ⭐ La riga la decide la RLS, come la lista: fuori perimetro e' «non trovata»,
//    e il toast lo dice (`execute`).
// ⭐ Il testo si mostra come TESTO (dall'HTML inviato, `testoDaHtml`): mai
//    `v-html` di un corpo che e' passato per le mani di un operatore.
// ⭐ Gli allegati sono quelli PARTITI con questa riga (D-20, la storia della
//    mail): il download passa dalla rotta dell'allegato, aperta a chi legge.
import { computed, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import Tag from 'primevue/tag'
import AppDialog from './AppDialog.vue'
import AnteprimaFileDialog from './AnteprimaFileDialog.vue'
import ScaricaFileButton from './ScaricaFileButton.vue'
import VediFileButton from './VediFileButton.vue'
import { useApiHandler } from '../composables/useApiHandler'
import { useFileDownload } from '../composables/useFileDownload'
import { downloadEmailAllegato, getEmailLog } from '../api/email'
import { testoDaHtml } from '../utils/corpoEmail'
import { displayTimestamp } from '../utils/date'
import { formatSize } from '../utils/format'
import { statoEmailLogSeverity } from '../utils/severity'
import { STATUS_ICONS } from '../constants'

const props = defineProps({
  visible: { type: Boolean, default: false },
  logId: { type: [Number, null], default: null },
})
const emit = defineEmits(['update:visible'])

const { t } = useI18n()
const { execute } = useApiHandler()
const { download } = useFileDownload()

const mail = ref(null)
const caricamento = ref(false)

const testo = computed(
  () => testoDaHtml(mail.value?.corpo_inviato_html) || mail.value?.corpo_inviato_testo || '',
)

// Il numero dell'ultima lettura chiesta: due mail aperte una dopo l'altra
// possono rispondere in ordine inverso, e la risposta della prima non deve
// finire sotto il titolo della seconda (ne' chiudere il dialog al suo posto).
let lettura = 0

async function carica() {
  if (props.logId == null) return
  const mia = ++lettura
  caricamento.value = true
  mail.value = null
  try {
    const data = await execute(() => getEmailLog(props.logId))
    if (mia !== lettura) return
    if (!data) {
      emit('update:visible', false)
      return
    }
    mail.value = data
  } finally {
    if (mia === lettura) caricamento.value = false
  }
}

watch(
  () => [props.visible, props.logId],
  ([aperto]) => {
    if (aperto) carica()
    // Chiuso: una lettura ancora in volo non e' piu' di nessuno.
    else {
      lettura += 1
      caricamento.value = false
    }
  },
  { immediate: true },
)

// L'allegato da vedere (`AnteprimaFileDialog`); `null` = dialog chiuso.
const fileDaVedere = ref(null)
function vedi(allegato) {
  fileDaVedere.value = {
    nome: allegato.nome_file,
    carica: async () => (await downloadEmailAllegato(allegato.id)).data,
  }
}

function scarica(allegato) {
  download(() => downloadEmailAllegato(allegato.id), { fallbackFilename: allegato.nome_file })
}
</script>

<template>
  <AppDialog
    :visible="visible"
    @update:visible="(v) => emit('update:visible', v)"
    :header="mail?.oggetto || t('core.email_storico.dettaglio_titolo')"
    width="lg"
    close-only
  >
    <div v-if="caricamento" class="app-loading">
      <i class="app-spinner-in-corso" :class="STATUS_ICONS.CARICAMENTO" />
    </div>
    <div v-else-if="mail" class="email-dettaglio">
      <dl class="email-dettaglio__dati">
        <dt>{{ t('core.email_log.stato') }}</dt>
        <dd><Tag :value="mail.stato" :severity="statoEmailLogSeverity(mail.stato)" /></dd>
        <dt>{{ t('core.email_storico.inviata_il') }}</dt>
        <dd>{{ displayTimestamp(mail.inviato_at || mail.data_insert) }}</dd>
        <dt>{{ t('core.email_storico.destinatario') }}</dt>
        <dd>{{ mail.destinatario }}</dd>
        <template v-if="mail.destinatari_cc?.length">
          <dt>{{ t('core.email_storico.cc') }}</dt>
          <dd>{{ mail.destinatari_cc.join(', ') }}</dd>
        </template>
        <!-- Solo la mail d'azienda lo porta: a chi scrive il cliente che risponde. -->
        <template v-if="mail.rispondi_a">
          <dt>{{ t('core.email_storico.rispondi_a') }}</dt>
          <dd>{{ mail.rispondi_a }}</dd>
        </template>
        <dt>{{ t('core.email_storico.tentativi') }}</dt>
        <dd>{{ mail.tentativi }} / {{ mail.max_tentativi }}</dd>
        <template v-if="mail.errore">
          <dt>{{ t('core.email_storico.errore') }}</dt>
          <dd class="app-text-warn">{{ mail.errore }}</dd>
        </template>
      </dl>

      <div class="app-preview-box email-dettaglio__testo">{{ testo }}</div>

      <h4>{{ t('core.email_storico.allegati') }}</h4>
      <ul v-if="mail.allegati?.length" class="app-elenco-voci">
        <li v-for="a in mail.allegati" :key="a.id" class="app-elenco-voce">
          <span class="app-elenco-voce__nome">{{ a.nome_file }}</span>
          <span class="app-text-muted">{{ formatSize(a.dimensione_bytes) }}</span>
          <VediFileButton :nome="a.nome_file" :mime="a.mime_type" @click="vedi(a)" />
          <ScaricaFileButton @click="scarica(a)" />
        </li>
      </ul>
      <div v-else class="app-text-muted">{{ t('core.email_storico.nessun_allegato') }}</div>
    </div>

    <AnteprimaFileDialog v-model:file="fileDaVedere" />
  </AppDialog>
</template>

<style scoped>
.email-dettaglio {
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
}
.email-dettaglio__dati {
  display: grid;
  grid-template-columns: max-content 1fr;
  gap: 0.25rem 1rem;
  margin: 0;
}
.email-dettaglio__dati dt {
  color: var(--app-text-muted);
}
.email-dettaglio__dati dd {
  margin: 0;
  overflow-wrap: anywhere;
}
.email-dettaglio__testo {
  white-space: pre-wrap;
}
.email-dettaglio h4 {
  margin: 0;
}
</style>
