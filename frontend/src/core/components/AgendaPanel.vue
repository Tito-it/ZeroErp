<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: l'agenda dell'operatore, in home. In testa quante cose sono scadute,
//        scadono oggi o fra poco (gli avvisi al login); sotto le voci, una
//        sezione per fascia, con le richieste all'amministratore dentro. Chi ne
//        ha il permesso passa dal proprio lavoro a quello di tutto il reparto.
// Note: voci, fasce, ordine e giorni li calcola il database
//       (`pratiche.fn_agenda_voci`): qui nessun conto sulle date.
//       I numeri vengono dai conteggi, che sono di tutto l'insieme, e non dalle
//       righe lette, che sono una pagina.
import { computed, onActivated, ref } from 'vue'
import { useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import Badge from 'primevue/badge'
import Button from 'primevue/button'
import Message from 'primevue/message'
import SelectButton from 'primevue/selectbutton'
import Tag from 'primevue/tag'
import AgendaVoce from './AgendaVoce.vue'
import RichiestaAmministratoreVoce from './RichiestaAmministratoreVoce.vue'
import RispostaAmministratoreDialog from './RispostaAmministratoreDialog.vue'
import { getAgenda } from '../api/agenda'
import { useApiHandler } from '../composables/useApiHandler'
import { useFetchVersion } from '../composables/useFetchVersion'
import { FASCIA_AGENDA, MANAGE_ICONS, STATUS_ICONS, VISTA_AGENDA } from '../constants'
import { useAuthStore } from '../../stores/auth'

const { t, te } = useI18n()
const router = useRouter()
const auth = useAuthStore()
const { execute, loading } = useApiHandler()
const versione = useFetchVersion()

// Quante voci si leggono; «Mostra altre» ne chiede una pagina in piu', fino al
// tetto del backend.
const PASSO = 25
const TETTO = 200

// Il colore dice l'urgenza; le altre fasce restano neutre.
const SEVERITY_FASCIA = {
  [FASCIA_AGENDA.RISPOSTA]: 'info',
  [FASCIA_AGENDA.SCADUTA]: 'danger',
  [FASCIA_AGENDA.OGGI]: 'warn',
  [FASCIA_AGENDA.PRESTO]: 'info',
}

const agenda = ref(null)
const vista = ref(VISTA_AGENDA.PERSONALE)
const limite = ref(PASSO)
// La finestra delle voci a video: se una lettura fallisce si torna a questa.
let limiteLetto = PASSO
const erroreLettura = ref(false)
const espanso = ref(true)
const rispostaVisibile = ref(false)
const inRisposta = ref(null)

// ⚠️ Una lettura fallita non svuota l'elenco: «non lo so» non e' «niente da
//    fare». Resta cio' che c'era, con la sua vista e la sua finestra, e il
//    pannello lo dice.
async function carica() {
  const mia = versione.tag()
  const finestra = limite.value
  const esito = await execute(
    () => getAgenda({ vista: vista.value, limit: finestra, offset: 0 }), { silent: true })
  if (!versione.isCurrent(mia)) return
  erroreLettura.value = esito === null
  if (esito === null) {
    if (agenda.value) vista.value = agenda.value.vista
    limite.value = limiteLetto
    return
  }
  agenda.value = esito
  limiteLetto = finestra
}

function cambiaVista(nuova) {
  vista.value = nuova
  limite.value = PASSO
  carica()
}

function mostraAltre() {
  limite.value = Math.min(limite.value + PASSO, TETTO)
  carica()
}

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
  .filter(c => c.numero > 0 && c.fascia !== FASCIA_AGENDA.DA_PRENDERE)
  .map(c => ({ ...c, nome: nomeFascia(c), severity: SEVERITY_FASCIA[c.fascia] ?? 'secondary' })))

const daPrendere = computed(() =>
  agenda.value?.conteggi.find(c => c.fascia === FASCIA_AGENDA.DA_PRENDERE)?.numero ?? 0)

// «Le mie attivita'» mostra la coda solo a chi ha un emittente suo
// (`PraticheHome`). Il SUPER_ADMIN non ce l'ha, nemmeno dopo averne scelto uno:
// legge il numero, senza un rimando che non porterebbe a niente.
const codaApribile = computed(() => !!auth.emittenteCorrente?.id)

// Le voci lette, sotto la loro fascia e nell'ordine in cui arrivano.
const sezioni = computed(() => avvisi.value
  .map(a => ({ ...a, voci: agenda.value.results.filter(v => v.fascia === a.fascia) }))
  .filter(s => s.voci.length > 0))

const altre = computed(() => (agenda.value ? agenda.value.count - agenda.value.results.length : 0))

function rispondi(richiesta) {
  inRisposta.value = richiesta
  rispostaVisibile.value = true
}

// Chiuso il dialog si rilegge, qualunque sia l'esito: dopo un rifiuto («non e'
// piu' aperta») la riga a video e' vecchia, e il messaggio dice di ricaricare.
function onDialogRisposta(aperto) {
  rispostaVisibile.value = aperto
  if (!aperto) carica()
}

// La home vive sotto KeepAlive: si rilegge a ogni rientro (scatta anche al
// primo montaggio).
onActivated(carica)
</script>

<template>
  <section v-if="agenda || erroreLettura" class="agenda-panel">
    <div class="agenda-header">
      <h3 class="agenda-title">
        <i :class="MANAGE_ICONS.AGENDA" aria-hidden="true"></i>
        <span>{{ t(diReparto ? 'core.agenda.titolo_reparto' : 'core.agenda.titolo') }}</span>
        <Badge v-if="agenda" :value="agenda.count" severity="secondary" />
      </h3>
      <SelectButton
        v-if="agenda?.vista_reparto_disponibile || diReparto"
        :model-value="vista"
        :options="opzioniVista"
        option-label="label"
        option-value="value"
        :allow-empty="false"
        :disabled="loading"
        :aria-label="t('core.agenda.scegli_vista')"
        size="small"
        @update:model-value="cambiaVista"
      />
      <Button
        :icon="espanso ? MANAGE_ICONS.COLLAPSE : MANAGE_ICONS.EXPAND"
        text
        rounded
        size="small"
        :aria-label="espanso ? t('sessions.hide_list') : t('sessions.show_list')"
        v-tooltip.left="espanso ? t('sessions.hide_list') : t('sessions.show_list')"
        @click="espanso = !espanso"
      />
    </div>

    <Message v-if="erroreLettura" severity="warn" :closable="false" size="small">
      {{ t('core.agenda.errore_lettura') }}
    </Message>

    <!-- Gli avvisi restano anche a pannello chiuso: sono cio' che si guarda entrando. -->
    <div v-if="avvisi.length > 0 || daPrendere > 0" class="agenda-avvisi">
      <Tag
        v-for="a in avvisi"
        :key="a.fascia"
        :value="`${a.nome}: ${a.numero}`"
        :severity="a.severity"
      />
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

    <template v-if="espanso && agenda">
      <div v-if="agenda.count === 0" class="app-empty-state">
        <i :class="STATUS_ICONS.TUTTO_OK" aria-hidden="true"></i>
        <span>{{ t(diReparto ? 'core.agenda.vuota_reparto' : 'core.agenda.vuota') }}</span>
      </div>

      <div v-for="s in sezioni" :key="s.fascia" class="agenda-sezione">
        <h4 class="agenda-sezione-titolo">
          {{ s.nome }} <Badge :value="s.numero" :severity="s.severity" />
        </h4>
        <template v-for="voce in s.voci" :key="`${voce.tipo}:${voce.pratica_id}:${voce.flusso_id}`">
          <RichiestaAmministratoreVoce
            v-if="voce.richiesta"
            :voce="voce"
            @rispondi="rispondi"
            @lavorata="carica"
          />
          <AgendaVoce
            v-else
            :voce="voce"
            :con-assegnatario="diReparto"
            :con-emittente="auth.perimetroMultiEmittente"
          />
        </template>
      </div>

      <Button
        v-if="altre > 0 && limite < TETTO"
        :label="t('core.agenda.mostra_altre')"
        text
        size="small"
        :loading="loading"
        @click="mostraAltre"
      />
      <small v-else-if="altre > 0" class="app-text-muted">
        {{ t('core.agenda.oltre_il_tetto', { n: altre }, altre) }}
      </small>
    </template>

    <RispostaAmministratoreDialog
      :visible="rispostaVisibile"
      :richiesta="inRisposta"
      @update:visible="onDialogRisposta"
    />
  </section>
</template>

<style scoped>
.agenda-panel {
  width: 100%;
  margin-bottom: 1.5rem;
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
}

.agenda-header {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 0.75rem;
}

.agenda-title {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  margin: 0;
  margin-right: auto;
  font-size: var(--app-font-size-base);
  font-weight: 600;
  color: var(--app-text-color);
}

.agenda-avvisi {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 0.5rem;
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
