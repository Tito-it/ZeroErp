<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: Il dettaglio di una domanda d'iscrizione (R-B6-1 del
//        brief-db-accessi-area-clienti): da dove arriva, che cosa la persona
//        ha dichiarato, gli indirizzi, l'esito. In sola lettura: la domanda
//        non si corregge, si decide.
// ⭐ «Approva» e «Rifiuta» qui sono solo il GESTO: il drawer emette
//    `approva`/`rifiuta` con la domanda e la pagina, che li fa anche dal kebab
//    della lista, possiede dialog e chiamate. Una sede sola per la decisione.
//    Dopo la decisione la pagina chiama `ricarica()` (esposto).
// ⭐ Quando non si decide lo dice il DB (R-B6-2): il dettaglio porta il primo
//    motivo della check della decisione (l'azienda di lavoro, lo stato), e i
//    due gesti si spengono con la sua frase (BB `useAzioneRiga`). Il livello lo
//    sa la pagina (`puoDecidere`): senza, i gesti non ci sono.
// ⭐ Due motivi, due significati (Q-LI-1 (a)): `motivo` e' il CODICE del
//    sistema (perche' la domanda e' arrivata all'operatore), tradotto da
//    `motivo_key`; `motivo_rifiuto` e' il TESTO dell'operatore, com'e'.
import { computed, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import Tag from 'primevue/tag'
import AppDrawer from '../../core/components/AppDrawer.vue'
import DrawerActionsBar from '../../core/components/DrawerActionsBar.vue'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useAzioneRiga } from '../../core/composables/useAzioneRiga'
import { AZIONE_RIGA_ISCRIZIONE, DRAWER_WIDTH, MANAGE_ICONS, STATUS_ICONS } from '../../core/constants'
import { displayDate, displayTimestamp } from '../../core/utils/date'
import { formatCurrency } from '../../core/utils/format'
import { labelOrCode } from '../../core/utils/i18nLabel'
import { statoIscrizioneSeverity } from '../../core/utils/severity'
import { getIscrizione } from '../api/anagrafiche'
import { useFigliSoggetto } from '../composables/useFigliSoggetto'
import * as vocabolari from '../utils/vocabolariAnagrafici'

const props = defineProps({
  visible: { type: Boolean, required: true },
  iscrizioneId: { type: Number, default: null },
  // La pagina sa se l'operatore puo' decidere (livello sul cliente).
  puoDecidere: { type: Boolean, default: false },
})
const emit = defineEmits(['update:visible', 'approva', 'rifiuta'])

const { t, te } = useI18n()
const { execute, loading } = useApiHandler()
const domanda = ref(null)

async function ricarica() {
  const id = props.iscrizioneId
  if (!id) return
  const res = await execute(() => getIscrizione(id))
  // Una risposta arrivata dopo il cambio di domanda non e' la sua.
  if (id === props.iscrizioneId) domanda.value = res
}

watch(
  () => [props.visible, props.iscrizioneId],
  ([visibile, id]) => {
    if (!visibile || !id) return
    domanda.value = null
    ricarica()
  },
  { immediate: true },
)
defineExpose({ ricarica })

const approvazione = useAzioneRiga(AZIONE_RIGA_ISCRIZIONE.APPROVA)
const rifiuto = useAzioneRiga(AZIONE_RIGA_ISCRIZIONE.RIFIUTA)
// Approvare fa nascere il soggetto col suo contatto e i suoi indirizzi: serve
// la scrittura anche su quelli, e il backend la pretende.
const { motivoNascita } = useFigliSoggetto()

const azioni = computed(() => {
  const d = domanda.value
  if (!d || !props.puoDecidere) return []
  const motivoApprova = approvazione.motivo(d) ?? motivoNascita.value
  return [
    {
      key: 'approva', kind: 'state', severity: 'success',
      label: t('anagrafiche.iscrizioni.approva'), icon: MANAGE_ICONS.APPROVE,
      disabled: !!motivoApprova, tooltip: motivoApprova,
      command: () => emit('approva', d),
    },
    {
      key: 'rifiuta', kind: 'state', severity: 'danger', outlined: true,
      label: t('anagrafiche.iscrizioni.rifiuta'), icon: MANAGE_ICONS.REJECT,
      disabled: rifiuto.bloccata(d), tooltip: rifiuto.motivo(d),
      command: () => emit('rifiuta', d),
    },
  ]
})

const statoLabel = computed(() =>
  domanda.value ? labelOrCode(t, te, domanda.value.stato_key, domanda.value.stato) : '')
const motivoLabel = computed(() =>
  domanda.value?.motivo ? labelOrCode(t, te, domanda.value.motivo_key, domanda.value.motivo) : '')

// Le righe di una sezione: etichetta e valore, solo quelle che hanno un valore
// (una persona fisica non ha forma giuridica: una riga vuota non dice niente).
function righe(voci) {
  return voci.filter(([, valore]) => valore !== null && valore !== undefined && valore !== '')
}

const datiDomanda = computed(() => {
  const d = domanda.value
  if (!d) return []
  return righe([
    [t('anagrafiche.iscrizioni.col_data_insert'), displayTimestamp(d.data_insert)],
    [t('anagrafiche.iscrizioni.col_emittente_fiscale'), d.emittente_ragione_sociale],
    [t('anagrafiche.iscrizioni.col_porta_url'), d.porta_url],
    [t('anagrafiche.iscrizioni.col_utility'), d.utility_descrizione],
    [t('anagrafiche.iscrizioni.col_email'), d.email],
  ])
})

const datiSoggetto = computed(() => {
  const d = domanda.value
  if (!d) return []
  return righe([
    [t('anagrafiche.iscrizioni.col_natura'), d.natura_descrizione],
    [t('anagrafiche.iscrizioni.stato_nazione'), d.stato_nazione_descrizione],
    [t('anagrafiche.iscrizioni.ragione_sociale'), d.ragione_sociale],
    [t('anagrafiche.iscrizioni.cognome'), d.cognome],
    [t('anagrafiche.iscrizioni.nome'), d.nome],
    [t('anagrafiche.iscrizioni.sesso'), vocabolari.etichettaCodice(vocabolari.sessoOptions(t), d.sesso)],
    [t('anagrafiche.iscrizioni.data_nascita'), d.data_nascita ? displayDate(d.data_nascita) : null],
    [t('anagrafiche.iscrizioni.comune_nascita'), d.comune_nascita_descrizione],
    [t('anagrafiche.iscrizioni.codice_fiscale'), d.codice_fiscale],
    [t('anagrafiche.iscrizioni.partita_iva'), d.partita_iva],
    [t('anagrafiche.iscrizioni.referente'), d.referente],
  ])
})

const datiSocietari = computed(() => {
  const d = domanda.value
  if (!d) return []
  const provincia = d.provincia_rea_sigla
    ? `${d.provincia_rea_descrizione} (${d.provincia_rea_sigla})`
    : null
  return righe([
    [t('anagrafiche.iscrizioni.forma_giuridica'), d.forma_giuridica_descrizione],
    [t('anagrafiche.iscrizioni.provincia_rea'), provincia],
    [t('anagrafiche.iscrizioni.iscrizione_rea'), d.iscrizione_rea],
    [t('anagrafiche.iscrizioni.capitale_sociale'), d.capitale_sociale == null ? null : formatCurrency(d.capitale_sociale)],
    [t('anagrafiche.iscrizioni.socio_unico'), vocabolari.etichettaCodice(vocabolari.socioUnicoOptions(t), d.socio_unico)],
    [t('anagrafiche.iscrizioni.liquidazione'), vocabolari.etichettaCodice(vocabolari.liquidazioneOptions(t), d.liquidazione)],
    [t('anagrafiche.iscrizioni.data_costituzione'), d.data_costituzione ? displayDate(d.data_costituzione) : null],
    [t('anagrafiche.iscrizioni.destinatario_fe'), vocabolari.etichettaCodice(vocabolari.destinatarioFeOptions(t), d.destinatario_fe)],
    [t('anagrafiche.iscrizioni.codice_sdi'), d.codice_sdi],
    [t('anagrafiche.iscrizioni.pec_fatturazione'), d.pec_fatturazione],
  ])
})

// Un indirizzo dichiarato in una riga: via o testo libero, civico, CAP,
// comune (o localita' estera), stato.
function indirizzoInRiga(ind) {
  const via = ind.descrizione_via || ind.indirizzo_libero || ''
  const civico = [ind.civico, ind.estensione_civico].filter(Boolean).join('')
  const luogo = ind.comune_descrizione || ind.locality || ''
  return [
    [via, civico].filter(Boolean).join(' '),
    [ind.postal_code, luogo].filter(Boolean).join(' '),
    ind.stato_descrizione,
  ].filter(Boolean).join(', ')
}
</script>

<template>
  <AppDrawer
    :visible="props.visible"
    :title="t('anagrafiche.iscrizioni.drawer_title')"
    :icon="MANAGE_ICONS.INSPECT"
    :action="domanda?.ragione_sociale_completa || ''"
    :width="DRAWER_WIDTH.STANDARD"
    :proteggi-corpo="false"
    footer="chiudi"
    @update:visible="(v) => emit('update:visible', v)"
  >
    <div v-if="loading && !domanda" class="app-loading"><i :class="STATUS_ICONS.CARICAMENTO" /></div>

    <template v-if="domanda">
      <div class="app-drawer-header-row">
        <div class="app-drawer-header-status">
          <Tag :value="statoLabel" :severity="statoIscrizioneSeverity(domanda.stato)" />
          <span v-if="domanda.esito_at" class="app-drawer-header-muted">
            {{ t('anagrafiche.iscrizioni.col_esito_at') }} {{ displayTimestamp(domanda.esito_at) }}
          </span>
        </div>
      </div>

      <DrawerActionsBar v-if="azioni.length" :actions="azioni" />

      <div v-if="motivoLabel || domanda.motivo_rifiuto" class="app-drawer-section">
        <h4>{{ t('anagrafiche.iscrizioni.sezione_esito') }}</h4>
        <div class="app-riepilogo-list">
          <div v-if="motivoLabel" class="app-riepilogo-item">
            <span class="app-riepilogo-detail">{{ t('anagrafiche.iscrizioni.col_motivo') }}</span>
            <span>{{ motivoLabel }}</span>
          </div>
          <div v-if="domanda.motivo_rifiuto" class="app-riepilogo-item">
            <span class="app-riepilogo-detail">{{ t('anagrafiche.iscrizioni.col_motivo_rifiuto') }}</span>
            <span>{{ domanda.motivo_rifiuto }}</span>
          </div>
        </div>
      </div>

      <div class="app-drawer-section">
        <h4>{{ t('anagrafiche.iscrizioni.sezione_domanda') }}</h4>
        <div class="app-riepilogo-list">
          <div v-for="[etichetta, valore] in datiDomanda" :key="etichetta" class="app-riepilogo-item">
            <span class="app-riepilogo-detail">{{ etichetta }}</span>
            <span>{{ valore }}</span>
          </div>
        </div>
      </div>

      <div class="app-drawer-section">
        <h4>{{ t('anagrafiche.iscrizioni.sezione_soggetto') }}</h4>
        <div class="app-riepilogo-list">
          <div v-for="[etichetta, valore] in datiSoggetto" :key="etichetta" class="app-riepilogo-item">
            <span class="app-riepilogo-detail">{{ etichetta }}</span>
            <span>{{ valore }}</span>
          </div>
        </div>
      </div>

      <div v-if="datiSocietari.length" class="app-drawer-section">
        <h4>{{ t('anagrafiche.iscrizioni.sezione_dati_societari') }}</h4>
        <div class="app-riepilogo-list">
          <div v-for="[etichetta, valore] in datiSocietari" :key="etichetta" class="app-riepilogo-item">
            <span class="app-riepilogo-detail">{{ etichetta }}</span>
            <span>{{ valore }}</span>
          </div>
        </div>
      </div>

      <div class="app-drawer-section">
        <h4>{{ t('anagrafiche.iscrizioni.sezione_indirizzi') }}</h4>
        <p v-if="!domanda.indirizzi?.length" class="app-riepilogo-empty">
          {{ t('anagrafiche.iscrizioni.nessun_indirizzo') }}
        </p>
        <div v-else class="app-riepilogo-list">
          <div v-for="(ind, i) in domanda.indirizzi" :key="i" class="app-riepilogo-item">
            <span class="app-riepilogo-detail">{{ ind.tipo_indirizzo_descrizione || ind.tipo_indirizzo_codice_interno }}</span>
            <span>{{ indirizzoInRiga(ind) }}</span>
          </div>
        </div>
      </div>
    </template>
  </AppDrawer>
</template>
