<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: Il form della domanda d'iscrizione da se' (pagina anonima
// `/iscrizione`, brief-db-accessi-area-clienti §5.15.16 A): l'email, l'utility
// se l'azienda ne apre piu' d'una, e gli STESSI form dell'operatore (soggetto,
// dati societari, indirizzo), con le letture dalla fonte della pagina (BB
// `fonteLetture`, fornita da `IscrizioneView`).
// ⭐ I form non sanno di essere anonimi: la fonte pubblica non ha genera CF,
//    valida CF/P.IVA ne' indirizzo duplicato, e i form spengono quegli aiuti.
//    Le regole dei dati sono del DB: la domanda le prova tutte, coi codici
//    della creazione vera, e un errore torna sul suo campo (`campiErrati`).
// ⛔ Si monta a modulo ARRIVATO (`modulo`): `useSoggettoForm` legge le nature
//    dalla fonte appena montato.
import { ref, computed, watch, onMounted } from 'vue'
import { useI18n } from 'vue-i18n'
import InputText from 'primevue/inputtext'
import Select from 'primevue/select'
import Button from 'primevue/button'
import Message from 'primevue/message'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useLookup } from '../../core/composables/useLookup'
import { useFetchVersion } from '../../core/composables/useFetchVersion'
import { toDateString } from '../../core/utils/date'
import { useFonteLetture } from '../composables/fonteLetture'
import { useSoggettoForm } from '../composables/useSoggettoForm'
import { useDatiSocietariForm } from '../composables/useDatiSocietariForm'
import { useIndirizzoSoggettoForm } from '../composables/useIndirizzoSoggettoForm'
import { collegaIndirizzoSoggettoForm } from '../composables/collegaIndirizzoSoggettoForm'
import { inviaDomandaIscrizione } from '../api/iscrizione'
import SoggettoForm from './SoggettoForm.vue'
import DatiSocietariForm from './DatiSocietariForm.vue'
import IndirizzoSoggettoForm from './IndirizzoSoggettoForm.vue'

const props = defineProps({
  // Il modulo della porta (`GET /auth/iscrizione/modulo/`).
  modulo: { type: Object, required: true },
})
const emit = defineEmits(['inviata'])

const { t } = useI18n()
const fonte = useFonteLetture()
const { execute, loading, campiErrati } = useApiHandler()

const email = ref('')
// Una sola utility aperta: e' quella, senza scelta (la decide il DB).
const utilityId = ref(null)
const scegliUtility = computed(() => (props.modulo.utilities || []).length > 1)
const referente = ref('')

const soggetto = useSoggettoForm()
const indirizzo = useIndirizzoSoggettoForm()
const legameIndirizzo = collegaIndirizzoSoggettoForm(indirizzo)

// Le forme giuridiche della natura scelta, dal modulo.
const formeGiuridiche = ref([])
const versioneForme = useFetchVersion()
const datiSocietari = useDatiSocietariForm({ formeGiuridiche })
const provinceLookup = useLookup(() => fonte.lookupProvince())

// Gli errori del controllo locale (campi vuoti), accanto a quelli del DB.
const campiVuoti = ref([])
const campiDaAccendere = computed(() => [...campiVuoti.value, ...campiErrati.value])

watch(() => soggetto.form.tipo_soggetto_dettaglio_id, async (id) => {
  const v = versioneForme.tag()
  if (!id) { formeGiuridiche.value = []; return }
  const res = await fonte.lookupFormeGiuridiche(id)
  if (versioneForme.isCurrent(v)) formeGiuridiche.value = res.data.data.results
}, { immediate: true })

// Gli indirizzi che la natura chiede (la matrice della natura, dal modulo).
watch(() => soggetto.matriceIndirizzi.value, (matrice) => indirizzo.setMatrice(matrice))

watch(() => soggetto.showDatiSocietari.value, (mostra) => {
  if (mostra && !provinceLookup.loaded.value) provinceLookup.load()
})

onMounted(async () => {
  soggetto.form.tipo_soggetto_dettaglio_id = props.modulo.default_tipo_soggetto_dettaglio_id
    ?? props.modulo.nature?.[0]?.id ?? null
  await soggetto.statiLookup.load()
  soggetto.form.stato_id = soggetto.statiLookup.items.value.find(s => s.proposto)?.id ?? null
})

// Scopo: Il corpo della domanda, coi nomi della firma del verbo
//        (`fn_registra_iscrizione`, manuale `api_iscrizione`).
function corpoDomanda() {
  const f = soggetto.form
  const corpo = {
    email: email.value.trim(),
    tipo_soggetto_dettaglio_id: f.tipo_soggetto_dettaglio_id,
    // Il verbo prende il codice ISO2; vuoto = lo propone il DB.
    stato_iso2: soggetto.statiLookup.items.value.find(s => s.id === f.stato_id)?.codice_iso2 ?? null,
    codice_fiscale: f.codice_fiscale?.trim() || null,
    partita_iva: f.partita_iva?.trim() || null,
    indirizzi: indirizzo.hasIndirizzi.value ? indirizzo.toPayloadArray() : [],
  }
  if (utilityId.value) corpo.utility_id = utilityId.value
  if (soggetto.isPF.value) {
    corpo.cognome = f.cognome
    corpo.nome = f.nome
    if (soggetto.showSesso.value) corpo.sesso = f.sesso || null
    corpo.data_nascita = toDateString(f.data_nascita)
    corpo.comune_nascita_id = f.comune_nascita_id
  } else {
    corpo.ragione_sociale = f.ragione_sociale
    corpo.referente = referente.value.trim() || null
  }
  if (soggetto.showDatiSocietari.value) Object.assign(corpo, datiSocietari.toPayload())
  return corpo
}

async function invia() {
  const vuoti = [...soggetto.validate()]
  if (!email.value.trim()) vuoti.push('email')
  if (scegliUtility.value && !utilityId.value) vuoti.push('utility_id')
  if (soggetto.showDatiSocietari.value && soggetto.requireDatiSocietari.value) vuoti.push(...datiSocietari.validate())
  campiVuoti.value = vuoti
  if (vuoti.length) return
  // `execute` rende gia' il `data` dell'envelope: `{message}`.
  const esito = await execute(() => inviaDomandaIscrizione(corpoDomanda()))
  if (esito !== null) emit('inviata', esito?.message ?? '')
}
</script>

<template>
  <form @submit.prevent="invia">
    <p>{{ t('iscrizione.intro') }}</p>

    <div class="form-grid-2col">
      <div class="form-field">
        <label for="iscrizione-email">{{ t('common.email') }} *</label>
        <InputText id="iscrizione-email" v-model="email" type="email" maxlength="254" autocomplete="email"
          :invalid="campiDaAccendere.includes('email')" :disabled="loading" fluid />
      </div>
      <div v-if="scegliUtility" class="form-field">
        <label for="iscrizione-utility">{{ t('iscrizione.utility') }} *</label>
        <Select id="iscrizione-utility" v-model="utilityId" :options="modulo.utilities"
          option-label="descrizione" option-value="utility_id"
          :invalid="campiDaAccendere.includes('utility_id')" :disabled="loading" fluid />
      </div>
    </div>

    <SoggettoForm
      :form="soggetto.form"
      :campi-errati="campiDaAccendere"
      :tipi-soggetto="soggetto.tipiSoggetto"
      :is-p-f="soggetto.isPF.value"
      :show-sesso="soggetto.showSesso.value"
      :require-sesso="soggetto.requireSesso.value"
      :show-partita-iva="soggetto.showPartitaIva.value"
      :stati-lookup="soggetto.statiLookup"
      :disabled="loading"
    />

    <div v-if="!soggetto.isPF.value" class="form-field">
      <label for="iscrizione-referente">{{ t('iscrizione.referente') }}</label>
      <InputText id="iscrizione-referente" v-model="referente" :disabled="loading"
        :invalid="campiDaAccendere.includes('referente')" fluid />
    </div>

    <template v-if="soggetto.showDatiSocietari.value">
      <h4>{{ t('anagrafiche.soggetti.section_dati_societari') }}</h4>
      <DatiSocietariForm
        :form="datiSocietari.form"
        :campi-errati="campiDaAccendere"
        :forme-giuridiche="formeGiuridiche"
        :province-lookup="provinceLookup"
        :show-rea="datiSocietari.showRea.value"
        :require-rea="datiSocietari.requireRea.value"
        :show-capitale-sociale="datiSocietari.showCapitaleSociale.value"
        :require-capitale-sociale="datiSocietari.requireCapitaleSociale.value"
        :required="soggetto.requireDatiSocietari.value"
        :disabled="loading"
      />
    </template>

    <h4>{{ t('anagrafiche.soggetti.section_indirizzo') }}</h4>
    <IndirizzoSoggettoForm v-bind="legameIndirizzo" :campi-errati="campiDaAccendere" :mostra-auto-clone="false" />

    <Message v-if="campiVuoti.length" severity="warn" :closable="false">
      {{ t('iscrizione.campi_mancanti') }}
    </Message>

    <Button type="submit" :label="t('iscrizione.invia')" :loading="loading" class="mt-1" />
  </form>
</template>
