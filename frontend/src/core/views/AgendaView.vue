<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: il calendario dell'agenda, per giorno, settimana o mese: il lavoro che
//        scade in quei giorni, proprio o del reparto, e gli eventi.
// Note: le voci si leggono e si aprono, non si trascinano: spostare una scadenza
//       e' un rinvio della pratica.
//       Una voce ha un giorno, non un'ora: niente griglia oraria.
//       ⚠️ Senza la lettura del periodo a video non si mostra una griglia vuota:
//       «non lo so» non e' «niente in scadenza».
import { computed, ref, watch } from 'vue'
import { useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import Button from 'primevue/button'
import Message from 'primevue/message'
import SelectButton from 'primevue/selectbutton'
import AgendaElenco from '../components/AgendaElenco.vue'
import EventoAgendaDialog from '../components/EventoAgendaDialog.vue'
import RispostaAmministratoreDialog from '../components/RispostaAmministratoreDialog.vue'
import { getAgenda, getEventiAgenda } from '../api/agenda'
import { useEventoAgenda } from '../composables/useEventoAgenda'
import { useFetchVersion } from '../composables/useFetchVersion'
import { useRefreshPeriodico } from '../composables/useRefreshPeriodico'
import { useRispostaRichiesta } from '../composables/useRispostaRichiesta'
import { useTabFreshness } from '../composables/useTabFreshness'
import { FASCIA_AGENDA, MANAGE_ICONS, MODO_CALENDARIO, TAB_ENTITIES, VISTA_AGENDA } from '../constants'
import { intlLocale } from '../i18n'
import { INTERVALLO_AGENDA_MS, TETTO_AGENDA, useAgendaStore } from '../stores/agenda'
import {
  chiaveEvento, chiaveVoce, eventiDelGiorno, quandoEvento, rottaVoce, severityFascia, titoloVoce,
} from '../utils/agenda'
import {
  displayGiornoEsteso, displayIntervalloGiorni, giorniDa, lunediDi, nomeGiornoSettimana, parseIsoDate, piuGiorni,
  toDateString,
} from '../utils/date'

// Quante cose, fra eventi e voci, stanno in un giorno del mese; le altre si
// aprono col giorno.
const VOCI_PER_GIORNO = 3
// Il tetto di una lettura e' 200: un mese di reparto puo' averne di piu', e le
// voci arrivano in ordine di data, quindi gli ultimi giorni sembrerebbero vuoti.
const PAGINE_MASSIME = 5

const { t, locale } = useI18n()
const router = useRouter()
const store = useAgendaStore()
const versione = useFetchVersion()

const vista = ref(VISTA_AGENDA.PERSONALE)
const repartoDisponibile = ref(false)
const senzaData = ref(0)
const voci = ref([])
const eventi = ref([])
const totale = ref(0)
const letto = ref(null)
const loading = ref(false)
const errore = ref(false)

const lingua = computed(() => intlLocale(locale.value))
const modo = computed(() => store.calendario.modo)
const giorno = computed(() => store.calendario.giorno ?? store.oggi)
const nelMese = (iso) => iso.slice(0, 7) === giorno.value.slice(0, 7)

// I giorni a video. Il mese e' a settimane intere, dal lunedi'.
const giorni = computed(() => {
  if (modo.value === MODO_CALENDARIO.GIORNO) return [giorno.value]
  if (modo.value === MODO_CALENDARIO.SETTIMANA) return giorniDa(lunediDi(giorno.value), 7)
  const d = parseIsoDate(giorno.value)
  const ultimo = toDateString(new Date(d.getFullYear(), d.getMonth() + 1, 0))
  const griglia = giorniDa(lunediDi(`${giorno.value.slice(0, 7)}-01`), 42)
  return griglia.slice(0, griglia.indexOf(piuGiorni(lunediDi(ultimo), 6)) + 1)
})
const periodo = computed(() => ({ vista: vista.value, dal: giorni.value[0], al: giorni.value.at(-1) }))
const chiavePeriodo = computed(() => Object.values(periodo.value).join('|'))
const nonLetto = computed(() => errore.value && letto.value !== chiavePeriodo.value)

const sigle = computed(() => Array.from({ length: 7 }, (_, i) => nomeGiornoSettimana(i, lingua.value).slice(0, 3)))
const titolo = computed(() => {
  if (modo.value === MODO_CALENDARIO.GIORNO) {
    return displayGiornoEsteso(giorno.value, lingua.value, { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' })
  }
  if (modo.value === MODO_CALENDARIO.SETTIMANA) {
    return displayIntervalloGiorni(giorni.value[0], giorni.value[6], lingua.value)
  }
  return displayGiornoEsteso(giorno.value, lingua.value, { month: 'long', year: 'numeric' })
})

const perGiorno = computed(() => {
  const mappa = new Map()
  for (const v of voci.value) mappa.set(v.data_scadenza, [...(mappa.get(v.data_scadenza) ?? []), v])
  return mappa
})
const vociDi = (iso) => perGiorno.value.get(iso) ?? []
const eventiDi = (iso) => eventiDelGiorno(eventi.value, iso)
const celle = computed(() => giorni.value.map((iso, i) => {
  const sue = vociDi(iso)
  const suoi = eventiDi(iso)
  const quante = sue.length + suoi.length
  const tetto = modo.value === MODO_CALENDARIO.MESE ? VOCI_PER_GIORNO : quante
  const eventiInCella = suoi.slice(0, tetto)
  return {
    iso,
    sigla: sigle.value[i % 7],
    numero: parseIsoDate(iso).getDate(),
    etichetta: `${displayGiornoEsteso(iso, lingua.value)}: ${[
      t('core.agenda.n_scadenze', { n: sue.length }, sue.length),
      ...(suoi.length ? [t('core.agenda.evento.n_eventi', { n: suoi.length }, suoi.length)] : []),
    ].join(', ')}`,
    eventi: eventiInCella,
    voci: sue.slice(0, tetto - eventiInCella.length),
    altre: Math.max(quante - tetto, 0),
    fuori: modo.value === MODO_CALENDARIO.MESE && !nelMese(iso),
  }
}))

const opzioniModo = computed(() => Object.values(MODO_CALENDARIO)
  .map(value => ({ value, label: t(`core.agenda.calendario.modi.${value}`) })))
const opzioniVista = computed(() => Object.values(VISTA_AGENDA)
  .map(value => ({ value, label: t(`core.agenda.viste.${value}`) })))

// Scopo: le voci del periodo, una pagina dopo l'altra; `null` se nel frattempo
//        si e' chiesto altro.
async function leggiVoci(params, mia) {
  const lette = []
  let pagina
  do {
    pagina = (await getAgenda({ ...params, limit: TETTO_AGENDA, offset: lette.length })).data.data
    if (!versione.isCurrent(mia)) return null
    lette.push(...pagina.results)
  } while (pagina.results.length > 0 && lette.length < pagina.count
    && lette.length < PAGINE_MASSIME * TETTO_AGENDA)
  return { lette, pagina }
}

async function carica() {
  const mia = versione.tag()
  const chiave = chiavePeriodo.value
  const params = periodo.value
  loading.value = true
  try {
    const [delPeriodo, eventiLetti] = await Promise.all([leggiVoci(params, mia), getEventiAgenda(params)])
    if (!delPeriodo || !versione.isCurrent(mia)) return
    const { lette, pagina } = delPeriodo
    voci.value = lette
    eventi.value = eventiLetti.data.data.results
    totale.value = pagina.count
    repartoDisponibile.value = pagina.vista_reparto_disponibile
    senzaData.value = pagina.conteggi.find(c => c.fascia === FASCIA_AGENDA.SENZA_DATA)?.numero ?? 0
    letto.value = chiave
    errore.value = false
  } catch {
    if (versione.isCurrent(mia)) errore.value = true
  } finally {
    if (versione.isCurrent(mia)) loading.value = false
  }
}

const { rispondi, dialogRisposta } = useRispostaRichiesta()
const { nuovo, modifica, dialogEvento } = useEventoAgenda()

// Il primo giro e il rientro in pagina li fa il BB, che ha il suo `onActivated`.
useRefreshPeriodico(carica, { intervalMs: INTERVALLO_AGENDA_MS, subitoAlMount: true })
watch(chiavePeriodo, carica)
useTabFreshness({ fetchList: carica }, TAB_ENTITIES.PRATICA)
useTabFreshness({ fetchList: carica }, TAB_ENTITIES.EVENTO_AGENDA)

// Scopo: il periodo prima (-1) o dopo (+1). Il mese va al suo primo giorno: dal
//        31 gennaio «un mese dopo» sarebbe marzo.
function sposta(verso) {
  if (modo.value === MODO_CALENDARIO.MESE) {
    const d = parseIsoDate(giorno.value)
    return store.vaiNelCalendario({ giorno: toDateString(new Date(d.getFullYear(), d.getMonth() + verso, 1)) })
  }
  return store.vaiNelCalendario({
    giorno: piuGiorni(giorno.value, verso * (modo.value === MODO_CALENDARIO.SETTIMANA ? 7 : 1)),
  })
}

const apriGiorno = (iso) => store.vaiNelCalendario({ giorno: iso, modo: MODO_CALENDARIO.GIORNO })

// Una richiesta si lavora coi suoi gesti, che stanno nell'elenco del giorno.
function apri(voce) {
  if (voce.richiesta) apriGiorno(voce.data_scadenza)
  else router.push(rottaVoce(voce))
}
// Il proprio evento si apre nel suo form; quello di un collega si legge nel
// giorno, coi suoi dettagli.
function apriEvento(evento, iso) {
  if (evento.mio) modifica(evento)
  else apriGiorno(iso)
}
const dettaglioEvento = (evento) => [
  evento.titolo, quandoEvento(evento, t), evento.mio ? null : evento.proprietario,
].filter(Boolean).join(' · ')
const nomeVoce = (voce) => titoloVoce(voce) || t(`core.agenda.tipi.${voce.tipo}`)
const dettaglioVoce = (voce) => [
  nomeVoce(voce),
  voce.pratica_codice,
  voce.soggetto_ragione_sociale,
  vista.value === VISTA_AGENDA.REPARTO ? voce.assegnatario || t('core.agenda.non_assegnata') : null,
].filter(Boolean).join(' · ')
</script>

<template>
  <div class="app-page agenda-calendario">
    <div class="app-page-toolbar">
      <div class="app-page-toolbar-start">
        <Button
          :icon="MANAGE_ICONS.PRECEDENTE"
          text
          rounded
          :aria-label="t('core.agenda.calendario.precedente')"
          @click="sposta(-1)"
        />
        <Button :label="t('core.agenda.fasce.OGGI')" outlined size="small" @click="store.vaiNelCalendario({ giorno: null })" />
        <Button
          :icon="MANAGE_ICONS.SUCCESSIVO"
          text
          rounded
          :aria-label="t('core.agenda.calendario.successivo')"
          @click="sposta(1)"
        />
        <h2>{{ titolo }}</h2>
      </div>
      <Button
        :label="t('core.agenda.evento.nuovo')"
        :icon="MANAGE_ICONS.ADD"
        size="small"
        @click="nuovo(giorno)"
      />
      <SelectButton
        v-if="repartoDisponibile || vista === VISTA_AGENDA.REPARTO"
        v-model="vista"
        :options="opzioniVista"
        option-label="label"
        option-value="value"
        :allow-empty="false"
        :aria-label="t('core.agenda.scegli_vista')"
        size="small"
      />
      <SelectButton
        :model-value="modo"
        :options="opzioniModo"
        option-label="label"
        option-value="value"
        :allow-empty="false"
        :aria-label="t('core.agenda.calendario.scegli_modo')"
        size="small"
        @update:model-value="m => store.vaiNelCalendario({ modo: m })"
      />
    </div>

    <Message v-if="errore" severity="warn" :closable="false" size="small">
      <div class="app-msg-riga">
        <span>{{ t('core.agenda.errore_lettura') }}</span>
        <Button :label="t('common.retry')" text size="small" :loading="loading" @click="carica" />
      </div>
    </Message>

    <div v-if="!nonLetto" class="calendario-corpo" :class="{ 'in-lettura': loading && letto !== chiavePeriodo }">
      <div v-if="modo === MODO_CALENDARIO.GIORNO" class="calendario-giorno">
        <AgendaElenco
          :voci="vociDi(giorno)"
          :eventi="eventiDi(giorno)"
          :di-reparto="vista === VISTA_AGENDA.REPARTO"
          @rispondi="rispondi"
          @modifica-evento="modifica"
        />
        <p v-if="letto === chiavePeriodo && vociDi(giorno).length === 0" class="app-text-muted">
          {{ t('core.agenda.giorno_vuoto') }}
        </p>
      </div>

      <div v-else class="calendario-griglia" :class="modo === MODO_CALENDARIO.MESE ? 'per-mese' : 'per-settimana'">
        <template v-if="modo === MODO_CALENDARIO.MESE">
          <div v-for="s in sigle" :key="s" class="calendario-sigla" aria-hidden="true">{{ s }}</div>
        </template>
        <div v-for="c in celle" :key="c.iso" class="calendario-cella" :class="{ fuori: c.fuori }">
          <button
            type="button"
            class="calendario-numero"
            :class="{ oggi: c.iso === store.oggi }"
            :aria-label="c.etichetta"
            @click="apriGiorno(c.iso)"
          >
            <span v-if="modo === MODO_CALENDARIO.SETTIMANA">{{ c.sigla }}</span>
            <strong>{{ c.numero }}</strong>
          </button>
          <button
            v-for="e in c.eventi"
            :key="chiaveEvento(e)"
            type="button"
            class="calendario-voce evento"
            :aria-label="dettaglioEvento(e)"
            v-tooltip.top="dettaglioEvento(e)"
            @click="apriEvento(e, c.iso)"
          >
            {{ e.titolo }}
            <small v-if="modo === MODO_CALENDARIO.SETTIMANA">{{ quandoEvento(e, t) }}</small>
          </button>
          <button
            v-for="v in c.voci"
            :key="chiaveVoce(v)"
            type="button"
            class="calendario-voce"
            :class="severityFascia(v.fascia)"
            :aria-label="dettaglioVoce(v)"
            v-tooltip.top="dettaglioVoce(v)"
            @click="apri(v)"
          >
            {{ nomeVoce(v) }}
            <small v-if="modo === MODO_CALENDARIO.SETTIMANA && v.soggetto_ragione_sociale">{{ v.soggetto_ragione_sociale }}</small>
          </button>
          <button v-if="c.altre > 0" type="button" class="calendario-altre" @click="apriGiorno(c.iso)">
            {{ t('core.agenda.calendario.altre', { n: c.altre }, c.altre) }}
          </button>
        </div>
      </div>
    </div>

    <small v-if="!nonLetto && totale > voci.length" class="app-text-muted">
      {{ t('core.agenda.oltre_il_tetto', { n: totale - voci.length }, totale - voci.length) }}
    </small>
    <small v-if="senzaData > 0" class="app-text-muted">
      {{ t('core.agenda.calendario.senza_data', { n: senzaData }, senzaData) }}
    </small>

    <RispostaAmministratoreDialog v-bind="dialogRisposta" />
    <EventoAgendaDialog v-bind="dialogEvento" />
  </div>
</template>

<style scoped>
.agenda-calendario h2 {
  margin: 0;
  font-size: var(--app-font-size-lg);
  font-weight: 600;
  color: var(--app-text-color);
}

.calendario-corpo {
  flex: 1;
  min-height: 0;
  overflow: auto;
  transition: opacity var(--app-transition-normal);
}

.calendario-corpo.in-lettura {
  opacity: 0.5;
}

.calendario-giorno {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
  max-width: 50rem;
}

.calendario-griglia {
  display: grid;
  grid-template-columns: repeat(7, minmax(0, 1fr));
  min-height: 100%;
  border-top: 1px solid var(--app-border-color);
  border-left: 1px solid var(--app-border-color);
}

.calendario-griglia.per-mese {
  grid-template-rows: auto;
  grid-auto-rows: minmax(6.5rem, 1fr);
}

.calendario-sigla,
.calendario-cella {
  border-right: 1px solid var(--app-border-color);
  border-bottom: 1px solid var(--app-border-color);
}

.calendario-sigla {
  padding: 0.25rem;
  text-align: center;
  font-size: var(--app-font-size-sm);
  color: var(--app-text-muted);
}

.calendario-cella {
  display: flex;
  flex-direction: column;
  gap: 2px;
  min-width: 0;
  padding: 0.25rem;
}

.calendario-cella.fuori {
  opacity: 0.55;
}

.calendario-numero,
.calendario-voce,
.calendario-altre {
  border: 0;
  background: transparent;
  color: var(--app-text-color);
  font: inherit;
  font-size: var(--app-font-size-sm);
  cursor: pointer;
}

.calendario-numero {
  display: flex;
  align-items: center;
  gap: 0.375rem;
  align-self: flex-start;
  padding: 0;
  border-radius: var(--app-border-radius);
}

.calendario-numero span {
  color: var(--app-text-muted);
}

.calendario-numero strong {
  display: grid;
  place-items: center;
  min-width: 1.75rem;
  height: 1.75rem;
  border-radius: 50%;
}

.calendario-numero:hover strong {
  background: var(--app-card-hover-bg);
}

.calendario-numero.oggi strong {
  background: var(--app-sidebar-item-active-bg);
  color: var(--app-sidebar-item-active-color);
}

/* Il filo a sinistra dice l'urgenza, come i numeri in testa al pannello. */
.calendario-voce {
  --filo: var(--app-text-muted);
  overflow: hidden;
  padding: 0.125rem 0.375rem;
  border-left: 3px solid var(--filo);
  border-radius: 0 var(--app-border-radius-sm) var(--app-border-radius-sm) 0;
  background: color-mix(in srgb, var(--filo) 15%, transparent);
  text-align: left;
  text-overflow: ellipsis;
}

.per-mese .calendario-voce {
  white-space: nowrap;
}

.calendario-voce.danger {
  --filo: var(--app-severity-danger);
}

.calendario-voce.warn {
  --filo: var(--app-severity-warn);
}

.calendario-voce.info {
  --filo: var(--app-severity-info);
}

/* Un evento non ha un'urgenza: un colore suo, lo stesso del punto della settimana. */
.calendario-voce.evento {
  --filo: var(--app-severity-success);
}

.calendario-voce:hover {
  background: color-mix(in srgb, var(--filo) 28%, transparent);
}

.calendario-voce small {
  display: block;
  color: var(--app-text-muted);
}

.calendario-altre {
  padding: 0 0.375rem;
  text-align: left;
  color: var(--app-text-muted);
}

.calendario-altre:hover {
  color: var(--app-text-color);
}

/* Telefono: la settimana e' un elenco di giorni, e il titolo sta sulla riga
 * delle frecce, che prende tutta la larghezza. */
@media (max-width: 767.98px) {
  .agenda-calendario .app-page-toolbar-start {
    flex: 1 0 100%;
    flex-wrap: nowrap;
  }

  .agenda-calendario h2 {
    font-size: var(--app-font-size-base);
  }

  .calendario-griglia.per-settimana {
    grid-template-columns: minmax(0, 1fr);
    min-height: 0;
  }

  .calendario-griglia.per-mese {
    grid-auto-rows: minmax(4.5rem, auto);
  }
}
</style>
