<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: il contenuto dell'agenda, nel pannello laterale o nel suo drawer
//        (`AgendaLaterale`). In testa quante cose sono scadute, scadono oggi o fra
//        poco; poi la settimana; sotto, le risposte da leggere, le scadute e le
//        voci del giorno scelto, coi suoi eventi, oppure la sola fascia scelta fra
//        i numeri.
// Note: voci, fasce, ordine e giorni di ritardo li calcola il database
//       (`pratiche.fn_agenda_voci`). Lo stato e le letture stanno nello store:
//       qui si mostra.
import { computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import Badge from 'primevue/badge'
import Button from 'primevue/button'
import Message from 'primevue/message'
import SelectButton from 'primevue/selectbutton'
import Tag from 'primevue/tag'
import AgendaElenco from './AgendaElenco.vue'
import AgendaSettimana from './AgendaSettimana.vue'
import DialogAllaPrimaApertura from './DialogAllaPrimaApertura.vue'
import RispostaAmministratoreDialog from './RispostaAmministratoreDialog.vue'
import { useEventoAgenda } from '../composables/useEventoAgenda'
import { useRispostaRichiesta } from '../composables/useRispostaRichiesta'
import { FASCIA_AGENDA, MANAGE_ICONS, STATUS_ICONS, VISTA_AGENDA } from '../constants'
import { TETTO_AGENDA, useAgendaStore } from '../stores/agenda'
import { eventiDelGiorno, severityFascia } from '../utils/agenda'
import { displayGiornoEsteso } from '../utils/date'
import { intlLocale } from '../i18n'
import { useAuthStore } from '../../stores/auth'

const { t, te, locale } = useI18n()
const route = useRoute()
const router = useRouter()
const auth = useAuthStore()
const store = useAgendaStore()

// Le fasce che restano in testa qualunque giorno si guardi.
const FASCE_IN_TESTA = [FASCIA_AGENDA.RISPOSTA, FASCIA_AGENDA.SCADUTA]

const agenda = computed(() => store.agenda)
const opzioniVista = computed(() => Object.values(VISTA_AGENDA)
  .map(value => ({ value, label: t(`core.agenda.viste.${value}`) })))
const diReparto = computed(() => agenda.value?.vista === VISTA_AGENDA.REPARTO)

// Scopo: il nome di una fascia; quelle con una soglia dicono la loro («Entro 5
//        giorni»). Una fascia che il frontend non conosce mostra il codice.
function nomeFascia({ fascia, giorni }) {
  const chiave = `core.agenda.fasce.${fascia}`
  return te(chiave) ? t(chiave, { n: giorni ?? 0 }, giorni ?? 0) : fascia
}

const avvisi = computed(() => (agenda.value?.conteggi ?? [])
  .filter(c => c.fascia !== FASCIA_AGENDA.DA_PRENDERE && (c.numero > 0 || c.fascia === store.fascia))
  .map(c => ({ ...c, nome: nomeFascia(c), severity: severityFascia(c.fascia) })))

const daPrendere = computed(() => store.numeroDi(FASCIA_AGENDA.DA_PRENDERE))

// «Le mie attivita'» mostra la coda solo a chi ha un emittente suo
// (`PraticheHome`) o a chi ne ha scelto uno. Il SUPER_ADMIN su «Tutti gli
// emittenti» legge il numero, senza un rimando che non porterebbe a niente.
const codaApribile = computed(() => !!auth.emittenteScritturaId)

// ⚠️ `count` segue la fascia scelta: «agenda vuota» si dice solo senza.
// Un evento del giorno si vede anche con l'agenda vuota di lavoro.
const vuota = computed(() => !store.fascia && agenda.value?.count === 0 && eventi.value.length === 0)

// Le voci lette, nell'ordine in cui arrivano, sotto la loro fascia. Senza una
// fascia scelta l'elenco parte da risposte e scadute, e qui si tengono quelle.
const daMostrare = computed(() => avvisi.value
  .filter(a => (store.fascia ? a.fascia === store.fascia : FASCE_IN_TESTA.includes(a.fascia))))
const sezioni = computed(() => daMostrare.value
  .map(a => ({ ...a, voci: agenda.value.results.filter(v => v.fascia === a.fascia) }))
  .filter(s => s.voci.length > 0))

// ⚠️ Si conta su `daMostrare`, non su `sezioni`: una fascia di cui non si e' letta
//    ancora nessuna voce non ha una sezione, ma manca lo stesso.
const altre = computed(() =>
  daMostrare.value.reduce((n, a) => n + a.numero, 0)
  - sezioni.value.reduce((n, s) => n + s.voci.length, 0))

const nomeGiorno = computed(() => displayGiornoEsteso(store.giorno, intlLocale(locale.value)))
const vociDelGiorno = computed(() => store.settimana.results.filter(v => v.data_scadenza === store.giorno))
const eventi = computed(() => eventiDelGiorno(store.eventi, store.giorno))
const settimanaTagliata = computed(() => store.settimana.count - store.settimana.results.length)

const { rispondi, dialogRisposta } = useRispostaRichiesta()
const { nuovo, modifica, dialogEvento } = useEventoAgenda()
// Il pannello sta nel layout: importato in modo statico, il dialog porterebbe nel
// bundle d'avvio il calendario e l'autocomplete di PrimeVue.
const caricaDialogEvento = () => import('./EventoAgendaDialog.vue')

function apriCalendario() {
  store.vaiNelCalendario({ giorno: store.giorno })
  store.drawerVisibile = false
  router.push({ name: 'agenda' })
}
</script>

<template>
  <div class="agenda-panel">
    <Message v-if="store.erroreLettura" severity="warn" :closable="false" size="small">
      {{ t('core.agenda.errore_lettura') }}
    </Message>

    <template v-if="agenda">
      <SelectButton
        v-if="agenda.vista_reparto_disponibile || diReparto"
        :model-value="store.vista"
        :options="opzioniVista"
        option-label="label"
        option-value="value"
        :allow-empty="false"
        :disabled="store.loading"
        :aria-label="t('core.agenda.scegli_vista')"
        size="small"
        @update:model-value="store.cambiaVista"
      />

      <!-- Gli avvisi: ognuno apre l'elenco della sua fascia, e un secondo clic
           torna al giorno. -->
      <div v-if="avvisi.length > 0 || daPrendere > 0" class="agenda-avvisi">
        <button
          v-for="a in avvisi"
          :key="a.fascia"
          type="button"
          class="agenda-avviso"
          :class="{ scelto: a.fascia === store.fascia }"
          :aria-pressed="a.fascia === store.fascia"
          @click="store.scegliFascia(a.fascia)"
        >
          <Tag :value="`${a.nome}: ${a.numero}`" :severity="a.severity" />
        </button>
        <Button
          v-if="daPrendere > 0 && codaApribile"
          :label="t('core.agenda.da_prendere', { n: daPrendere }, daPrendere)"
          :icon="MANAGE_ICONS.VAI_A"
          text
          size="small"
          @click="router.push({ name: 'pratiche-home' })"
        />
        <small v-else-if="daPrendere > 0" class="app-text-muted">
          {{ t('core.agenda.da_prendere', { n: daPrendere }, daPrendere) }}
        </small>
      </div>

      <AgendaSettimana />
      <div class="agenda-gesti">
        <Button
          v-if="route.name !== 'agenda'"
          :label="t('core.agenda.calendario.apri')"
          :icon="MANAGE_ICONS.AGENDA"
          outlined
          size="small"
          @click="apriCalendario"
        />
        <Button
          :label="t('core.agenda.evento.nuovo')"
          :icon="MANAGE_ICONS.ADD"
          outlined
          size="small"
          @click="nuovo(store.giorno)"
        />
      </div>

      <div v-for="s in sezioni" :key="s.fascia" class="agenda-sezione">
        <h4 class="agenda-sezione-titolo">
          {{ s.nome }} <Badge :value="s.numero" :severity="s.severity" />
        </h4>
        <AgendaElenco :voci="s.voci" :di-reparto="diReparto" @rispondi="rispondi" />
      </div>

      <Button
        v-if="altre > 0 && store.limite < TETTO_AGENDA"
        :label="t('core.agenda.mostra_altre')"
        text
        size="small"
        :loading="store.loading"
        @click="store.mostraAltre"
      />
      <small v-else-if="altre > 0" class="app-text-muted">
        {{ t('core.agenda.oltre_il_tetto', { n: altre }, altre) }}
      </small>

      <div v-if="vuota" class="app-empty-state">
        <i :class="STATUS_ICONS.TUTTO_OK" aria-hidden="true"></i>
        <span>{{ t(diReparto ? 'core.agenda.vuota_reparto' : 'core.agenda.vuota') }}</span>
      </div>
      <div v-else-if="!store.fascia" class="agenda-sezione" :data-giorno="store.giorno">
        <h4 class="agenda-sezione-titolo">{{ nomeGiorno }}</h4>
        <AgendaElenco
          :voci="vociDelGiorno"
          :eventi="eventi"
          :di-reparto="diReparto"
          @rispondi="rispondi"
          @modifica-evento="modifica"
        />
        <small v-if="vociDelGiorno.length === 0" class="app-text-muted">
          {{ t('core.agenda.giorno_vuoto') }}
        </small>
        <small v-if="settimanaTagliata > 0" class="app-text-muted">
          {{ t('core.agenda.settimana_tagliata', { n: settimanaTagliata }, settimanaTagliata) }}
        </small>
      </div>
    </template>

    <RispostaAmministratoreDialog v-bind="dialogRisposta" />
    <DialogAllaPrimaApertura v-bind="dialogEvento" :carica="caricaDialogEvento" />
  </div>
</template>

<style scoped>
.agenda-panel {
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
}

.agenda-avvisi {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 0.375rem;
}

.agenda-gesti {
  display: flex;
  flex-wrap: wrap;
  gap: 0.375rem;
}

.agenda-gesti > * {
  flex: 1 1 auto;
}

.agenda-avviso {
  padding: 0;
  border: 0;
  border-radius: var(--app-border-radius);
  background: transparent;
  font: inherit;
  cursor: pointer;
}

.agenda-avviso.scelto {
  outline: 2px solid var(--app-card-hover-border);
}

.agenda-sezione {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.agenda-sezione-titolo {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  margin: 0;
  font-size: var(--app-font-size-sm);
  font-weight: 600;
  color: var(--app-text-muted);
}
</style>
