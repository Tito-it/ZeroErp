<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: IL LAVORO di una pratica: che cosa c'e' da fare adesso, e il percorso
//        completo detto a parole. Sta nella scheda «Lavoro» di `PraticaScheda`
//        (brief-fe-pratica-revisione-visualizzazione, proposta B, Tid
//        2026-12-30). Il percorso sono i template_flussi della definizione; la
//        fn DB dice per ciascuno lo stato del ramo (`ramo`).
//
//   ramo COMPLETATO   → fatto, col suo esito
//   ramo PERCORRIBILE → da fare adesso (1..N, ciascuno si lavora sul posto)
//   ramo FUTURO       → piu' avanti
//   ramo RAMO_CHIUSO  → strada non presa: l'operatore la vede, perche' spiega
//                       come mai quel passo non arriva (D-RP-1)
//
// Le regole (prerequisiti esito-aware, ripetibilita', rami) restano a DB con
// errore parlante: qui nessuna logica di business duplicata.
//
// Modalita' tecnica (solo super admin): aggiunge a ogni passo i codici del
// motore. L'interruttore sta qui, accanto a cio' che cambia, e la sua etichetta
// dice che cosa fa il prossimo clic.
import { computed, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import Button from 'primevue/button'
import Tag from 'primevue/tag'
import { faseSorgenteSeverity } from '../../core/utils/severity'
import {
  MANAGE_ICONS, RAMO_STEP, STATI_PRATICA_TERMINALI, STATO_FLUSSO, STATO_PRATICA, STATUS_ICONS,
} from '../../core/constants'
import { useInjectReadonly } from '../../core/composables/useReadonlyMode'
import { useInjectTechnicalMode } from '../../core/composables/useTechnicalMode'
import { useAuthStore } from '../../stores/auth'
import PassoAdesso from './PassoAdesso.vue'

const props = defineProps({
  percorso: { type: Array, default: () => [] },
  loading: { type: Boolean, default: false },
  // Il dettaglio della pratica: stato e contesto cliente.
  pratica: { type: Object, required: true },
  // Azione in corso (creazione, apertura): blocca i click.
  busy: { type: Boolean, default: false },
  // Il flusso da cui si arriva (coda di lavoro della home, agenda): evidenziato.
  selectedFlussoId: { type: Number, default: null },
})

// `cambiata`     un passo e' cambiato: pratica e percorso si rileggono.
// `open-flusso`  il dettaglio di un passo che non si sta lavorando.
const emit = defineEmits(['cambiata', 'open-flusso', 'create-flusso', 'open-attivita'])

const { t } = useI18n()
const auth = useAuthStore()
// Dalla scheda: permessi e pratica terminale.
const isReadonly = useInjectReadonly()
const tecnico = useInjectTechnicalMode()

const sospesa = computed(() => props.pratica.stato_codice_interno === STATO_PRATICA.SOSPESA)
const conclusa = computed(() => STATI_PRATICA_TERMINALI.includes(props.pratica.stato_codice_interno))

// Un'istanza APERTA e' SEMPRE lavoro vivo, qualunque sia il `ramo` del suo
// template. Due casi che il solo `ramo` nasconderebbe: il ramo COMPLETATO con
// una nuova istanza dopo «Ripeti», e il RAMO_CHIUSO con un'istanza iniziata
// prima che il bivio prendesse l'altra strada.
const STATI_ISTANZA_APERTA = [
  STATO_FLUSSO.DA_ESEGUIRE, STATO_FLUSSO.IN_CORSO, STATO_FLUSSO.SOSPESO,
]
function istanzaAperta(step) {
  return Boolean(step.flusso_id) && STATI_ISTANZA_APERTA.includes(step.stato_codice_interno)
}
function daFareAdesso(step) {
  return istanzaAperta(step) || step.ramo === RAMO_STEP.PERCORRIBILE
}
// Ferma o conclusa, la pratica non ha passi da lavorare: lo dice una frase.
const adesso = computed(() => (
  sospesa.value || conclusa.value ? [] : props.percorso.filter(daFareAdesso)
))
const messaggio = computed(() => {
  if (conclusa.value) return t('pratiche.lavoro_conclusa')
  if (sospesa.value) return t('pratiche.lavoro_sospesa')
  return adesso.value.length ? null : t('pratiche.lavoro_niente')
})

// Scopo: lo stato del passo, a parole.
function dice(step) {
  if (istanzaAperta(step)) return step.stato_descrizione
  if (step.ramo === RAMO_STEP.COMPLETATO) return step.esito_descrizione || step.stato_descrizione
  if (step.ramo === RAMO_STEP.RAMO_CHIUSO) return t('pratiche.percorso_ramo_chiuso')
  // A pratica conclusa niente arriva «piu' avanti».
  if (conclusa.value) return t('pratiche.percorso_non_eseguito')
  if (step.ramo === RAMO_STEP.FUTURO) return t('pratiche.percorso_piu_avanti')
  return step.flusso_id ? step.stato_descrizione : t('pratiche.percorso_da_iniziare')
}
function icona(step) {
  if (istanzaAperta(step)) return STATUS_ICONS.EVENTO
  if (step.ramo === RAMO_STEP.COMPLETATO) return STATUS_ICONS.OK
  if (step.ramo === RAMO_STEP.RAMO_CHIUSO) return STATUS_ICONS.ESCLUSO
  return STATUS_ICONS.EVENTO
}
function aspetto(step) {
  if (daFareAdesso(step) && !conclusa.value) return 'is-adesso'
  return step.ramo === RAMO_STEP.COMPLETATO ? 'is-fatto' : 'is-spento'
}

// Il documento di un passo FATTO si dice finche' vive (il preventivo continua
// dopo l'emissione); chiuso, basta l'esito del passo. Sul passo aperto si dice
// sempre.
function mostraDoc(step) {
  return step.doc_risolto === true && (istanzaAperta(step) || !step.doc_terminale)
}

// Ripeti (workflow v2 D3): lo decide il DB (`ripetibile_adesso`).
function canRipeti(step) {
  return !isReadonly.value && Boolean(step.flusso_id) && step.ripetibile_adesso === true
}
// I dettagli di un passo che non si sta gia' lavorando qui sopra.
function conDettagli(step) {
  return Boolean(step.flusso_id) && !adesso.value.includes(step)
}
function isSelected(step) {
  return Boolean(props.selectedFlussoId) && step.flusso_id === props.selectedFlussoId
}

// Scopo: la riga dei codici, per la modalita' tecnica.
function codici(step) {
  const doc = step.doc_risolto === true
    ? `doc: ${[step.doc_stato_codice_interno, step.doc_fase, step.doc_esito].filter(Boolean).join('/')}`
    // Il link c'e', il dominio non ha un resolver.
    : step.doc_risolto === false && 'doc: UNKNOWN (no resolver)'
  return [`#${step.sequenza}`, step.template_flusso_codice, step.ramo,
    step.stato_codice_interno, step.esito, step.has_handler && 'handler', doc].filter(Boolean).join(' · ')
}

// Le modifiche non salvate dei passi in lavorazione, come una sola.
const passi = ref([])
const sporco = () => passi.value.find((p) => p?.modificato)
defineExpose({
  modificato: computed(() => Boolean(sporco())),
  chiudiConConferma: (chiudi) => (sporco() ? sporco().chiudiConConferma(chiudi) : chiudi()),
})
</script>

<template>
  <div class="percorso">
    <div v-if="loading && !percorso.length" class="app-loading">
      <i :class="STATUS_ICONS.CARICAMENTO" />
    </div>
    <p v-else-if="!percorso.length" class="app-text-muted">{{ t('pratiche.percorso_vuoto') }}</p>

    <template v-else>
      <section class="percorso-sezione">
        <h4>{{ t('pratiche.percorso_da_fare') }}</h4>
        <p v-if="messaggio" class="percorso-messaggio">{{ messaggio }}</p>
        <PassoAdesso
          v-for="step in adesso"
          :key="step.template_flusso_id"
          ref="passi"
          :step="step"
          :pratica="pratica"
          :busy="busy"
          :class="{ 'is-selected': isSelected(step) }"
          @cambiata="emit('cambiata')"
          @create-flusso="(id) => emit('create-flusso', id)"
          @open-attivita="(payload) => emit('open-attivita', payload)"
        />
      </section>

      <section class="percorso-sezione">
        <div class="percorso-titolo">
          <h4>{{ t('pratiche.percorso_completo') }}</h4>
          <Button
            v-if="auth.isSuperAdmin"
            :label="t(tecnico ? 'pratiche.modalita_tecnica_esci' : 'pratiche.modalita_tecnica')"
            :icon="tecnico ? MANAGE_ICONS.NASCONDI_TECNICO : MANAGE_ICONS.MODALITA_TECNICA"
            :aria-pressed="tecnico"
            text
            size="small"
            data-test="tecnico"
            @click="tecnico = !tecnico"
          />
        </div>
        <ol class="percorso-passi">
          <li
            v-for="step in percorso"
            :key="step.template_flusso_id"
            class="percorso-passo"
            :class="[aspetto(step), { 'is-selected': isSelected(step) }]"
          >
            <i class="percorso-passo-icona" :class="icona(step)" />
            <div class="percorso-passo-testo">
              <strong>
                {{ step.template_flusso_descrizione || step.template_flusso_codice }}
                <i
                  v-if="step.has_handler"
                  v-tooltip.bottom="t('pratiche.percorso_handler')"
                  :class="STATUS_ICONS.AUTOMATICO"
                />
              </strong>
              <span>
                {{ dice(step) }}<template v-if="step.risorsa_umana_display"> · {{ step.risorsa_umana_display }}</template>
              </span>
              <span v-if="mostraDoc(step)" class="percorso-passo-doc">
                {{ step.doc_sorgente_descrizione }}
                <Tag
                  :value="step.doc_stato_descrizione"
                  :severity="faseSorgenteSeverity(step.doc_fase, step.doc_esito)"
                />
              </span>
              <code v-if="tecnico" class="app-mono">{{ codici(step) }}</code>
            </div>
            <Button
              v-if="canRipeti(step)"
              v-tooltip.bottom="t('pratiche.percorso_ripeti_hint')"
              :label="t('pratiche.percorso_ripeti')"
              :icon="MANAGE_ICONS.RIPROVA"
              :disabled="busy"
              text
              size="small"
              @click="emit('create-flusso', step.template_flusso_id)"
            />
            <Button
              v-if="conDettagli(step)"
              :label="t('pratiche.percorso_dettagli')"
              :disabled="busy"
              text
              size="small"
              @click="emit('open-flusso', step.flusso_id)"
            />
          </li>
        </ol>
      </section>
    </template>
  </div>
</template>

<style scoped>
.percorso {
  display: flex;
  flex-direction: column;
  gap: 1.25rem;
}
.percorso-sezione {
  display: flex;
  flex-direction: column;
  gap: 0.6rem;
}
.percorso-titolo {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 0.5rem;
}
.percorso-messaggio {
  margin: 0;
  padding: 1rem;
  border: 1px solid var(--app-border-color);
  border-radius: var(--app-border-radius);
}
.percorso-passi {
  margin: 0;
  padding: 0;
  list-style: none;
}
.percorso-passo {
  display: flex;
  align-items: flex-start;
  gap: 0.6rem;
  padding: 0.6rem 0.4rem;
  border-bottom: 1px solid var(--app-border-color);
}
.percorso-passo:last-child {
  border-bottom: 0;
}
.percorso-passo-icona {
  margin-top: 0.2rem;
}
.percorso-passo-testo {
  flex: 1;
  min-width: 0;
  display: flex;
  flex-direction: column;
  gap: 0.15rem;
}
.percorso-passo-testo code {
  overflow-wrap: anywhere;
}
.percorso-passo-doc {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 0.4rem;
}
/* Due classi: `.app-drawer-content i.pi` da' il suo colore a ogni icona. */
.percorso-passo.is-fatto i.percorso-passo-icona {
  color: var(--app-success-color);
}
.percorso-passo.is-adesso i.percorso-passo-icona {
  color: var(--app-accent-color);
}
.percorso-passo.is-spento,
.percorso-passo.is-spento i.percorso-passo-icona {
  color: var(--app-text-muted);
}
/* Il passo da cui si arriva (coda di lavoro, agenda). */
.percorso-passo.is-selected {
  background: var(--app-hover-bg);
}
.passo-adesso.is-selected {
  box-shadow: 0 0 0 2px var(--app-accent-color);
}
</style>
