<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: creare o modificare un evento dell'agenda.
// Note: ⚠️ LA MODIFICA RISCRIVE TUTTO, e su tutta la serie: il payload porta ogni
//       campo. Il form parte dalle colonne `serie_*`, che sono quelle scritte
//       sull'evento; `inizio` e `fine` sono dell'occorrenza aperta, e rimandarle
//       sposterebbe l'inizio della serie.
//       ⚠️ Un collegamento che chi scrive non puo' piu' leggere si rimanda com'e':
//       si perde solo se lo toglie lui.
//       Le regole (durata, giorni, azienda) sono del database, che dice il campo.
import { computed, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import DatePicker from 'primevue/datepicker'
import InputNumber from 'primevue/inputnumber'
import InputText from 'primevue/inputtext'
import Message from 'primevue/message'
import Select from 'primevue/select'
import SelectButton from 'primevue/selectbutton'
import Textarea from 'primevue/textarea'
import ToggleSwitch from 'primevue/toggleswitch'
import AppDialog from './AppDialog.vue'
import BillingAccountLookup from './BillingAccountLookup.vue'
import PraticaLookup from './PraticaLookup.vue'
import { creaEventoAgenda, riscriviEventoAgenda } from '../api/agenda'
import { useApiHandler } from '../composables/useApiHandler'
import { useFotografiaDialog } from '../composables/useFotografiaDialog'
import { useTabEvents } from '../composables/useTabEvents'
import {
  COLLEGATO_EVENTO, DATE_FORMAT, READONLY_DOMAINS, READONLY_MODELS, RIPETI_EVENTO, TAB_ENTITIES, VISIBILITA_EVENTO,
} from '../constants'
import { intlLocale } from '../i18n'
import {
  adesso, istanteComeOraAziendale, nomeGiornoSettimana, oggiAziendaleString, oraAziendaleComeIstante, parseIsoDate,
  toDateString, toTimestampString,
} from '../utils/date'
import { useAuthStore } from '../../stores/auth'

const props = defineProps({
  visible: { type: Boolean, required: true },
  // L'occorrenza da modificare (`pratiche.fn_agenda_eventi`); assente = si crea.
  evento: { type: Object, default: null },
  // Il giorno di partenza di un evento nuovo, `YYYY-MM-DD`.
  giorno: { type: String, default: null },
})
const emit = defineEmits(['update:visible'])

const { t, locale } = useI18n()
const auth = useAuthStore()
const { execute, loading, campiErrati } = useApiHandler()
const { emitDataChanged } = useTabEvents()

const NIENTE = 'NESSUNO'
const MAI = 'MAI'
const form = ref(vuoto())

function vuoto() {
  return {
    titolo: '', note: '', visibilita: VISIBILITA_EVENTO.PERSONALE,
    giornata: false, inizio: null, fine: null,
    ripeti: MAI, ogni: 1, giorni: [], finoAl: null,
    collegatoTipo: NIENTE, collegato: null,
  }
}

const conOra = (d, ora) => new Date(d.getFullYear(), d.getMonth(), d.getDate(), ora)
// Lunedi' = 1 … domenica = 7, come nel database.
const giornoSettimana = (d) => (d instanceof Date && !Number.isNaN(d.getTime()) ? (d.getDay() + 6) % 7 + 1 : null)

// Scopo: un evento nuovo: un'ora, dalla prossima se e' per oggi, altrimenti
//        dalle 9. L'ora e' quella dell'azienda.
function perIlGiorno(iso) {
  const giorno = parseIsoDate(iso ?? oggiAziendaleString())
  const ora = toDateString(giorno) === oggiAziendaleString()
    ? istanteComeOraAziendale(adesso()).getHours() + 1 : 9
  return { ...vuoto(), inizio: conOra(giorno, ora), fine: conOra(giorno, ora + 1) }
}

function daEvento(e) {
  const intera = e.giornata_intera
  return {
    titolo: e.titolo, note: e.note ?? '', visibilita: e.visibilita,
    giornata: intera,
    inizio: intera ? parseIsoDate(e.serie_giorno_dal) : istanteComeOraAziendale(e.serie_inizio),
    fine: intera ? parseIsoDate(e.serie_giorno_al) : istanteComeOraAziendale(e.serie_fine),
    ripeti: e.ripeti_unita ?? MAI, ogni: e.ripeti_ogni ?? 1, giorni: [...(e.ripeti_giorni ?? [])],
    finoAl: parseIsoDate(e.ripeti_fino_al),
    collegatoTipo: e.collegato_tipo ?? NIENTE,
    collegato: e.collegato_tipo ? {
      id: e.collegato_id, codice: e.collegato_codice, leggibile: e.collegato_leggibile,
      // Lo stesso nome, coi due campi che i due lookup mostrano.
      descrizione: e.collegato_descrizione, ragione_sociale_completa: e.collegato_descrizione,
    } : null,
  }
}

watch(() => props.visible, (aperto) => {
  if (!aperto) return
  campiErrati.value = []
  form.value = props.evento ? daEvento(props.evento) : perIlGiorno(props.giorno)
}, { immediate: true })

// ── Che cosa si puo' scegliere ──────────────────────────────────────────────
// Condividere e collegare vogliono un'azienda: quella in cui l'evento e' nato,
// o quella di lavoro.
const emittenteId = computed(() => props.evento?.emittente_fiscale_id ?? auth.emittenteScritturaId)
const serveAzienda = computed(() => !emittenteId.value)

const opzioniVisibilita = computed(() => Object.values(VISIBILITA_EVENTO).map(value => ({
  value,
  label: t(`core.agenda.evento.visibilita_opzioni.${value}`),
  disabled: value === VISIBILITA_EVENTO.REPARTO && serveAzienda.value,
})))
const opzioniRipeti = computed(() => [MAI, ...Object.values(RIPETI_EVENTO)]
  .map(value => ({ value, label: t(`core.agenda.evento.ripeti_opzioni.${value}`) })))
const opzioniGiorni = computed(() => Array.from({ length: 7 }, (_, i) => ({
  value: i + 1, label: nomeGiornoSettimana(i, intlLocale(locale.value)).slice(0, 3),
})))
// Un tipo che chi scrive non puo' leggere non si propone, salvo che ci sia gia'.
const LEGGIBILE = {
  [COLLEGATO_EVENTO.CLIENTE]: () => !auth.isObjectBlocked(READONLY_DOMAINS.ANAGRAFICHE, READONLY_MODELS.CLIENTE),
  [COLLEGATO_EVENTO.PRATICA]: () => !auth.isObjectBlocked(READONLY_DOMAINS.PRATICHE, READONLY_MODELS.PRATICA),
}
const opzioniCollegato = computed(() => [NIENTE, ...Object.values(COLLEGATO_EVENTO)]
  .filter(value => value === NIENTE || value === props.evento?.collegato_tipo || LEGGIBILE[value]())
  .map(value => ({
    value,
    label: t(`core.agenda.evento.collegato_opzioni.${value}`),
    disabled: value !== NIENTE && serveAzienda.value,
  })))
const nascosto = computed(() => form.value.collegato?.leggibile === false)

// ── I campi che si muovono insieme ──────────────────────────────────────────
// Spostato l'inizio, l'evento tiene la sua durata; e una ripetizione nel solo
// giorno d'inizio lo segue.
const GIORNO_MS = 86_400_000
// Millisecondi sull'orologio, non sull'istante: spostare un evento oltre il
// cambio dell'ora non gli toglie un'ora, ne' un giorno.
const orologio = (d) => Date.UTC(d.getFullYear(), d.getMonth(), d.getDate(), d.getHours(), d.getMinutes(), d.getSeconds())
// A giornata intera contano i soli giorni: l'ora rimasta sotto, di quando c'era
// un orario, accorcerebbe lo spostamento.
const posizione = (d) => (form.value.giornata ? Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()) : orologio(d))
function cambiaInizio(nuovo) {
  const { inizio, fine, giorni } = form.value
  const [prima, dopo] = [giornoSettimana(inizio), giornoSettimana(nuovo)]
  if (prima && dopo && fine instanceof Date) {
    form.value.fine = new Date(fine.getFullYear(), fine.getMonth(), fine.getDate(),
      fine.getHours(), fine.getMinutes(), fine.getSeconds(), posizione(nuovo) - posizione(inizio))
  }
  if (dopo && giorni.length === 1 && giorni[0] === prima) form.value.giorni = [dopo]
  form.value.inizio = nuovo
}

function cambiaGiornata(intera) {
  form.value.giornata = intera
  const { inizio, fine } = form.value
  // Da giornate intere a un orario: mezzanotte non e' un orario scelto.
  if (!intera && inizio && fine && orologio(inizio) % GIORNO_MS === 0 && orologio(fine) % GIORNO_MS === 0) {
    form.value.inizio = conOra(inizio, 9)
    form.value.fine = conOra(fine, 10)
  }
}

function cambiaRipeti(unita) {
  form.value.ripeti = unita
  const giorno = giornoSettimana(form.value.inizio)
  if (unita === RIPETI_EVENTO.SETTIMANA && form.value.giorni.length === 0 && giorno) form.value.giorni = [giorno]
}

function cambiaCollegatoTipo(tipo) {
  form.value.collegatoTipo = tipo
  form.value.collegato = null
}

// ── Il salvataggio ──────────────────────────────────────────────────────────
function payload() {
  const f = form.value
  const istante = (d) => toTimestampString(oraAziendaleComeIstante(d))
  const siRipete = f.ripeti !== MAI
  const collegato = (tipo) => (f.collegatoTipo === tipo ? f.collegato?.id ?? null : null)
  return {
    titolo: f.titolo.trim(),
    note: f.note.trim() || null,
    visibilita: f.visibilita,
    inizio: f.giornata ? null : istante(f.inizio),
    fine: f.giornata ? null : istante(f.fine),
    giorno_dal: f.giornata ? toDateString(f.inizio) : null,
    giorno_al: f.giornata ? toDateString(f.fine) : null,
    ripeti_unita: siRipete ? f.ripeti : null,
    ripeti_ogni: siRipete ? f.ogni : null,
    ripeti_giorni: f.ripeti === RIPETI_EVENTO.SETTIMANA && f.giorni.length > 0 ? f.giorni.toSorted() : null,
    ripeti_fino_al: siRipete ? toDateString(f.finoAl) : null,
    billing_account_id: collegato(COLLEGATO_EVENTO.CLIENTE),
    pratica_id: collegato(COLLEGATO_EVENTO.PRATICA),
  }
}

const errato = (...campi) => campi.some(c => campiErrati.value.includes(c))
// Scelto un tipo e nessuna voce, il collegamento andrebbe perso in silenzio.
const salvabile = computed(() => !!form.value.titolo.trim() && !!form.value.inizio && !!form.value.fine
  && (form.value.collegatoTipo === NIENTE || !!form.value.collegato))

async function salva() {
  const uid = props.evento?.evento_uid
  const corpo = payload()
  const esito = await execute(
    () => (uid ? riscriviEventoAgenda(uid, corpo) : creaEventoAgenda(corpo)),
    { successMessage: t(uid ? 'core.agenda.evento.modificato' : 'core.agenda.evento.creato') },
  )
  if (esito === null) return
  emitDataChanged(TAB_ENTITIES.EVENTO_AGENDA, esito.evento_uid)
  emit('update:visible', false)
}

const fotografia = useFotografiaDialog(
  () => ({ ...payload(), collegatoTipo: form.value.collegatoTipo }), { visibile: () => props.visible })
</script>

<template>
  <AppDialog
    :visible="visible"
    :header="t(evento ? 'core.agenda.evento.modifica' : 'core.agenda.evento.nuovo')"
    width="md"
    :loading="loading"
    :save-disabled="!salvabile"
    :conferma-uscita="fotografia.chiudiConConferma"
    @update:visible="v => emit('update:visible', v)"
    @save="salva"
  >
    <div class="form-grid">
      <Message v-if="evento?.ripeti_unita" severity="info" :closable="false" size="small">
        {{ t('core.agenda.evento.tutta_la_serie') }}
      </Message>

      <div class="form-field">
        <label for="evento-titolo">{{ t('core.agenda.evento.titolo') }} *</label>
        <InputText id="evento-titolo" v-model="form.titolo" maxlength="200" autofocus :invalid="errato('titolo')" />
      </div>

      <div class="evento-interruttore">
        <ToggleSwitch input-id="evento-giornata" :model-value="form.giornata" @update:model-value="cambiaGiornata" />
        <label for="evento-giornata">{{ t('core.agenda.evento.giornata_intera') }}</label>
      </div>
      <div class="form-grid-2col">
        <div class="form-field">
          <label for="evento-inizio">{{ t('core.agenda.evento.inizio') }} *</label>
          <DatePicker
            :key="`inizio-${form.giornata}`"
            input-id="evento-inizio"
            :model-value="form.inizio"
            :show-time="!form.giornata"
            hour-format="24"
            :date-format="DATE_FORMAT"
            show-icon
            :invalid="errato('inizio', 'giorno_dal')"
            @update:model-value="cambiaInizio"
          />
        </div>
        <div class="form-field">
          <label for="evento-fine">{{ t('core.agenda.evento.fine') }} *</label>
          <DatePicker
            :key="`fine-${form.giornata}`"
            v-model="form.fine"
            input-id="evento-fine"
            :show-time="!form.giornata"
            hour-format="24"
            :date-format="DATE_FORMAT"
            show-icon
            :invalid="errato('fine', 'giorno_al')"
          />
        </div>
      </div>

      <div class="form-grid-2col">
        <div class="form-field">
          <label for="evento-ripeti">{{ t('core.agenda.evento.ripeti') }}</label>
          <Select
            input-id="evento-ripeti"
            :model-value="form.ripeti"
            :options="opzioniRipeti"
            option-label="label"
            option-value="value"
            :invalid="errato('ripeti_unita')"
            @update:model-value="cambiaRipeti"
          />
        </div>
        <div v-if="form.ripeti !== MAI" class="form-field">
          <label for="evento-ogni">{{ t(`core.agenda.evento.ripeti_ogni.${form.ripeti}`) }}</label>
          <InputNumber
            v-model="form.ogni"
            input-id="evento-ogni"
            :min="1"
            :max="999"
            show-buttons
            :invalid="errato('ripeti_ogni')"
          />
        </div>
      </div>
      <div v-if="form.ripeti === RIPETI_EVENTO.SETTIMANA" class="form-field">
        <label>{{ t('core.agenda.evento.ripeti_giorni') }}</label>
        <SelectButton
          v-model="form.giorni"
          :options="opzioniGiorni"
          option-label="label"
          option-value="value"
          multiple
          :invalid="errato('ripeti_giorni')"
          :aria-label="t('core.agenda.evento.ripeti_giorni')"
          size="small"
        />
      </div>
      <div v-if="form.ripeti !== MAI" class="form-field">
        <label for="evento-fino-al">{{ t('core.agenda.evento.ripeti_fino_al') }}</label>
        <DatePicker
          v-model="form.finoAl"
          input-id="evento-fino-al"
          :date-format="DATE_FORMAT"
          show-icon
          show-button-bar
          :invalid="errato('ripeti_fino_al')"
        />
        <small class="app-text-muted">{{ t('core.agenda.evento.ripeti_fino_al_aiuto') }}</small>
      </div>

      <div class="form-field">
        <label>{{ t('core.agenda.evento.visibilita') }}</label>
        <SelectButton
          v-model="form.visibilita"
          :options="opzioniVisibilita"
          option-label="label"
          option-value="value"
          option-disabled="disabled"
          :allow-empty="false"
          :invalid="errato('visibilita')"
          :aria-label="t('core.agenda.evento.visibilita')"
        />
        <small class="app-text-muted">{{ t(`core.agenda.evento.visibilita_aiuto.${form.visibilita}`) }}</small>
      </div>

      <div class="form-field">
        <label>{{ t('core.agenda.evento.collegato') }}</label>
        <SelectButton
          :model-value="form.collegatoTipo"
          :options="opzioniCollegato"
          option-label="label"
          option-value="value"
          option-disabled="disabled"
          :allow-empty="false"
          :aria-label="t('core.agenda.evento.collegato')"
          @update:model-value="cambiaCollegatoTipo"
        />
        <small v-if="nascosto" class="app-text-muted">
          {{ t(`core.agenda.evento.collegato_nascosto.${form.collegatoTipo}`) }}
        </small>
        <BillingAccountLookup
          v-else-if="form.collegatoTipo === COLLEGATO_EVENTO.CLIENTE"
          v-model="form.collegato"
          :invalid="errato('billing_account_id')"
        />
        <PraticaLookup
          v-else-if="form.collegatoTipo === COLLEGATO_EVENTO.PRATICA"
          v-model="form.collegato"
          :emittente-fiscale-id="emittenteId"
          :invalid="errato('pratica_id')"
        />
        <small v-if="serveAzienda" class="app-text-muted">{{ t('core.agenda.evento.serve_azienda') }}</small>
      </div>

      <div class="form-field">
        <label for="evento-note">{{ t('core.agenda.evento.note') }}</label>
        <Textarea id="evento-note" v-model="form.note" rows="3" auto-resize />
      </div>
    </div>
  </AppDialog>
</template>

<style scoped>
.evento-interruttore {
  display: flex;
  align-items: center;
  gap: 0.5rem;
}
</style>
