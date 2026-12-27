<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: LA PROCEDURA DI RECUPERO DEI NUMERI DI FATTURA, su un contatore già
//        scelto: dalla sua riga nel drawer del registro, o dalla scelta di
//        `RecuperoNumeriSceltaDialog` (brief-db-fattura-numerata-non-inviata §13.2
//        K-14). Tre tempi: i punti da cui si può ripartire, che cosa libera il
//        punto scelto, la conferma col motivo scritto.
//
// ⛔ QUI NON SI DECIDE CHE COSA È LIBERABILE (§9, §13.3). I punti si mostrano
//    così come arrivano, e l'elenco si ferma dove si ferma la risposta: niente
//    filtri sui lotti, nessun elenco dei motivi tenuto qui. Motivi e avvisi si
//    leggono con `labelOrCode` e coi `valori` (posizionali), non col
//    `dettaglio`, che in queste risposte è un numero.
//
// ⭐ DOPO UN RIFIUTO SI RILEGGE, QUALUNQUE SIA. Il caso che lo chiede è
//    `E_RECUPERO_INSIEME_CAMBIATO` (un altro lotto ha numerato nel frattempo),
//    ma il frontend resta cieco ai codici: un gesto rifiutato dice che ciò che
//    l'operatore aveva davanti non vale più come base della conferma, quindi
//    la domanda si rifà e la conferma si chiede di nuovo. Fa eccezione il
//    rifiuto sul MOTIVO (`campiErrati`): lì la situazione non è cambiata, e il
//    dialog del motivo resta aperto.
// ⚠️ Solo il motivo, non «un campo qualsiasi»: anche la dichiarazione mancante
//    nomina il suo, ma dice che un PDF è uscito DOPO la domanda. Si rilegge, e
//    la rilettura mostra la casella.
//
// ⭐ LA DICHIARAZIONE SULLE COPIE (D-RF-6): con un PDF uscito non si conferma
//    finché l'operatore non dichiara che nessun cliente ne ha più una copia. Vale
//    per l'insieme che ha davanti: a ogni lettura dell'insieme si azzera.
//
// ⚠️ `numero_da` che parte col gesto è quello dell'INSIEME, non quello del
//    punto cliccato: a metà di un lotto il database scende al suo primo
//    numero, e lo dice nella risposta.
import { computed, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import Button from 'primevue/button'
import Checkbox from 'primevue/checkbox'
import Message from 'primevue/message'
import Tag from 'primevue/tag'

import AppDialog from '../../core/components/AppDialog.vue'
import MotivoDialog from '../../core/components/MotivoDialog.vue'
import { useActionPermission } from '../../core/composables/useActionPermission'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useChiaveGesto } from '../../core/composables/useChiaveGesto'
import { useFetchVersion } from '../../core/composables/useFetchVersion'
import { useFotografiaDialog } from '../../core/composables/useFotografiaDialog'
import { useInjectReadonly } from '../../core/composables/useReadonlyMode'
import { displayDate } from '../../core/utils/date'
import { formatCurrency, formatFatturaNumero } from '../../core/utils/format'
import { labelOrCode } from '../../core/utils/i18nLabel'
import { getRecuperoInsieme, getRecuperoPunti, recuperaNumeri } from '../api/recuperoNumeri'
import { AVVISO_RECUPERO_PDF_USCITO, AZIONE_RECUPERA_NUMERI_FATTURE } from '../constants'
import { etichettaContatore as nomeContatore } from '../etichettaContatore'

const props = defineProps({
  visible: { type: Boolean, required: true },
  registroId: { type: Number, default: null },
  // Il contatore: `anno` 0 è la numerazione continua, `serie` vuota è il
  // contatore senza serie.
  anno: { type: Number, default: null },
  serie: { type: String, default: '' },
})
// `recuperato`: i numeri sono stati liberati, i contatori a video sono stantii.
const emit = defineEmits(['update:visible', 'recuperato'])

const { t, te } = useI18n()
const isReadonly = useInjectReadonly()
const { isAllowed: puoRecuperare } = useActionPermission(AZIONE_RECUPERA_NUMERI_FATTURE)
// Tre gestori: ognuno tiene il SUO ultimo errore. La domanda lo rende qui
// dentro (`silent`), il gesto nel toast.
const { execute: leggiPunti, loading: leggendoPunti, messaggioErrore: erroreDeiPunti } = useApiHandler()
const { execute: leggiInsieme, loading: leggendoInsieme, messaggioErrore: erroreDellInsieme } = useApiHandler()
const { execute: esegui, loading: recuperando, campiErrati } = useApiHandler()
// La key del GESTO: un reinvio dopo un timeout, con lo stesso corpo, è lo
// stesso recupero. Si azzera all'apertura.
const gesto = useChiaveGesto()

const testata = ref(null)
const punti = ref([])
const insieme = ref(null)
const motivoVisibile = ref(false)
const dichiarata = ref(false)
// La domanda è stata rifatta dopo un rifiuto: si dice, e si riconferma.
const riletto = ref(false)

const contatore = computed(() => ({ anno: props.anno, serie: props.serie || '' }))

// Solo chi ha l'azione, e non in sola lettura, vede il pulsante che libera.
const puoAgire = computed(() => puoRecuperare.value && !isReadonly.value)
const serveDichiarazione = computed(() =>
  (insieme.value?.avvisi ?? []).some((a) => a.avviso === AVVISO_RECUPERO_PDF_USCITO),
)
const confermabile = computed(() =>
  Boolean(insieme.value?.liberabile) && !leggendoInsieme.value && !leggendoPunti.value
  && (!serveDichiarazione.value || dichiarata.value),
)

const titolo = computed(() =>
  t('amministrazione.registri_numerazione.recupero.titolo', {
    registro: testata.value?.codice ?? '',
    contatore: etichettaContatore(contatore.value),
  }),
)

const etichettaContatore = (c) => nomeContatore(t, c)

// Scopo: la frase di un motivo o di un avviso, fail-visible: senza la chiave
//        si vede il codice macchina, mai il path della chiave.
function fraseMotivo(m) {
  return labelOrCode(t, te, m.reason_key, m.reason ?? m.codice, m.valori ?? [])
}
function fraseAvviso(a) {
  return labelOrCode(t, te, a.avviso_key, a.avviso, a.valori ?? [])
}

function numeroFattura(f) {
  return formatFatturaNumero({
    fattura_id: f.id, fattura_anno: f.anno, fattura_serie: f.serie, fattura_numero: f.numero,
  })
}

// Una risposta arrivata dopo che il dialog si e' riaperto su un altro contatore
// non e' la sua, e si scarta.
const fvPunti = useFetchVersion()
const fvInsieme = useFetchVersion()

// Scopo: legge i punti; `false` se nel frattempo il dialog si e' chiuso o
//        riaperto, e chi aspettava la risposta si ferma.
async function caricaPunti() {
  const mia = fvPunti.tag()
  const res = await leggiPunti(
    () => getRecuperoPunti(props.registroId, contatore.value),
    { silent: true },
  )
  if (!fvPunti.isCurrent(mia)) return false
  punti.value = res?.punti ?? []
  if (res?.registro) testata.value = res.registro
  return true
}

async function scegli(numeroDa) {
  const mia = fvInsieme.tag()
  insieme.value = null
  dichiarata.value = false
  const res = await leggiInsieme(
    () => getRecuperoInsieme(props.registroId, { ...contatore.value, numero_da: numeroDa }),
    { silent: true },
  )
  if (!fvInsieme.isCurrent(mia)) return
  insieme.value = res ?? null
}

// Scopo: rifà la domanda dopo un rifiuto. Il punto scelto si rilegge solo se
//        c'è ancora nella risposta: altrimenti si torna a scegliere.
// ⚠️ Il messaggio non dice «non è partito»: dopo un timeout non lo si sa, e i
//    punti riletti sono la sola risposta che vale.
async function rileggi() {
  const scelto = insieme.value?.numero_da ?? null
  insieme.value = null
  if (!await caricaPunti()) return
  // La rilettura è fallita: parla il suo errore, non «è stata riletta».
  if (erroreDeiPunti.value) return
  riletto.value = true
  if (scelto != null && punti.value.some((p) => p.numero_da === scelto && p.liberabile)) {
    await scegli(scelto)
  }
}

async function conferma(motivo) {
  const corpo = {
    anno: contatore.value.anno,
    serie: contatore.value.serie,
    numero_da: insieme.value.numero_da,
    motivo,
    fatture_attese: insieme.value.fatture_ids,
    dichiarata_nessuna_copia: serveDichiarazione.value && dichiarata.value,
  }
  const res = await esegui(
    () => gesto.invia(corpo, (config) => recuperaNumeri(props.registroId, corpo, config)),
    { successMessage: t('amministrazione.registri_numerazione.recupero.fatto', {
      fatture: insieme.value.fatture_ids.length,
      numero: insieme.value.numero_da,
    }) },
  )
  if (res !== null) {
    motivoVisibile.value = false
    emit('recuperato', res)
    emit('update:visible', false)
    return
  }
  // Il rifiuto è sul motivo: si corregge lì, niente è cambiato.
  if (campiErrati.value.includes('motivo')) return
  motivoVisibile.value = false
  await rileggi()
}

watch(
  () => props.visible,
  (aperto) => {
    fvPunti.invalidate()
    fvInsieme.invalidate()
    if (!aperto) return
    testata.value = null
    punti.value = []
    insieme.value = null
    dichiarata.value = false
    riletto.value = false
    motivoVisibile.value = false
    gesto.azzera()
    if (props.registroId != null && props.anno != null) caricaPunti()
  },
  { immediate: true },
)

// D-14: uscire con la dichiarazione segnata chiede (AppDialog `conferma-uscita`).
// Conta solo mentre serve: senza la casella a video non c'è niente da perdere.
const fotografia = useFotografiaDialog(
  () => ({ dichiarata: serveDichiarazione.value && dichiarata.value }),
  { visibile: () => props.visible },
)
</script>

<template>
  <AppDialog
    :conferma-uscita="fotografia.chiudiConConferma"
    :visible="visible"
    :header="titolo"
    width="lg"
    :close-only="!puoAgire"
    :readonly="false"
    :save-label="t('amministrazione.registri_numerazione.recupero.libera')"
    save-severity="danger"
    :save-disabled="!confermabile"
    :loading="recuperando"
    @update:visible="(v) => emit('update:visible', v)"
    @save="motivoVisibile = true"
  >
    <p class="app-dialog-intro">{{ t('amministrazione.registri_numerazione.recupero.intro') }}</p>

    <Message v-if="riletto" severity="warn" :closable="false" data-test="riletto">
      {{ t('amministrazione.registri_numerazione.recupero.riletto') }}
    </Message>
    <Message v-if="erroreDeiPunti" severity="error" :closable="false" data-test="errore-punti">
      {{ erroreDeiPunti }}
    </Message>

    <!-- ── 1. I punti di partenza, così come arrivano ─────────────────── -->
    <h4>{{ t('amministrazione.registri_numerazione.recupero.sezione_punti') }}</h4>
    <p v-if="leggendoPunti" class="app-text-muted">{{ t('common.loading') }}</p>
    <p v-else-if="!punti.length && !erroreDeiPunti" class="app-text-muted" data-test="nessun-punto">
      {{ t('amministrazione.registri_numerazione.recupero.nessun_punto') }}
    </p>
    <table v-else-if="punti.length" class="app-mini-table" data-test="punti">
      <thead>
        <tr>
          <th>{{ t('amministrazione.registri_numerazione.recupero.col_numero_da') }}</th>
          <th>{{ t('amministrazione.registri_numerazione.recupero.col_fatture') }}</th>
          <th>{{ t('amministrazione.registri_numerazione.recupero.col_lotti') }}</th>
          <th>{{ t('amministrazione.registri_numerazione.recupero.col_esito') }}</th>
          <th />
        </tr>
      </thead>
      <tbody>
        <tr
          v-for="p in punti"
          :key="p.numero_da"
          :class="{ 'app-mini-table--scelta': insieme?.numero_da === p.numero_da }"
        >
          <td>{{ p.numero_da }}</td>
          <td>{{ p.fatture_ids.length }}</td>
          <td>{{ p.lotti_ids.length }}</td>
          <td>
            <Tag
              :severity="p.liberabile ? 'success' : 'danger'"
              :value="t(`amministrazione.registri_numerazione.recupero.${p.liberabile ? 'liberabile' : 'non_liberabile'}`)"
            />
            <!-- Il punto che ferma: i suoi motivi, dal database. -->
            <ul v-if="p.motivi?.length" class="recupero-frasi">
              <li v-for="(m, i) in p.motivi" :key="i">{{ fraseMotivo(m) }}</li>
            </ul>
          </td>
          <td>
            <Button
              v-if="p.liberabile"
              class="app-escape"
              size="small"
              text
              :label="t('amministrazione.registri_numerazione.recupero.scegli')"
              :disabled="leggendoInsieme"
              :data-test="`scegli-${p.numero_da}`"
              @click="scegli(p.numero_da)"
            />
          </td>
        </tr>
      </tbody>
    </table>

    <!-- ── 2. Che cosa libera il punto scelto ─────────────────────────── -->
    <Message v-if="erroreDellInsieme" severity="error" :closable="false">
      {{ erroreDellInsieme }}
    </Message>
    <template v-if="insieme">
      <h4>
        {{ t('amministrazione.registri_numerazione.recupero.sezione_insieme', { numero: insieme.numero_da }) }}
      </h4>

      <ul v-if="insieme.motivi?.length" class="recupero-frasi" data-test="motivi">
        <li v-for="(m, i) in insieme.motivi" :key="i">{{ fraseMotivo(m) }}</li>
      </ul>
      <Message
        v-for="(a, i) in insieme.avvisi ?? []"
        :key="i"
        severity="warn"
        :closable="false"
        data-test="avviso"
      >
        {{ fraseAvviso(a) }}
      </Message>
      <!-- Solo a chi può liberare i numeri: agli altri non serve dichiarare. -->
      <div
        v-if="serveDichiarazione && insieme.liberabile && puoAgire"
        class="form-field form-field-inline"
        data-test="dichiarazione"
      >
        <Checkbox v-model="dichiarata" binary input-id="recupero-nessuna-copia" :disabled="recuperando" />
        <label for="recupero-nessuna-copia">
          {{ t('amministrazione.registri_numerazione.recupero.dichiara_nessuna_copia') }}
        </label>
      </div>

      <h5>{{ t('amministrazione.registri_numerazione.sezione_contatori') }}</h5>
      <table class="app-mini-table" data-test="contatori">
        <thead>
          <tr>
            <th>{{ t('vendite.registri_numerazione.col_codice') }}</th>
            <th>{{ t('amministrazione.registri_numerazione.recupero.col_contatore') }}</th>
            <th>{{ t('amministrazione.registri_numerazione.col_ultimo_numero') }}</th>
            <th>{{ t('amministrazione.registri_numerazione.col_ultima_data') }}</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="c in insieme.contatori" :key="c.progressivo_id">
            <td>{{ c.registro_codice }}</td>
            <td>{{ etichettaContatore(c) }}</td>
            <td>{{ c.last_numero }} → {{ c.last_numero_nuovo }}</td>
            <td>{{ displayDate(c.ultima_data) }} → {{ displayDate(c.ultima_data_nuova) }}</td>
          </tr>
        </tbody>
      </table>

      <h5>
        {{ t('amministrazione.registri_numerazione.recupero.sezione_lotti', { n: insieme.lotti.length }) }}
      </h5>
      <p class="recupero-lotti" data-test="lotti">
        <Tag v-for="l in insieme.lotti" :key="l.id" severity="secondary" :value="l.codice" />
      </p>

      <h5>
        {{ t('amministrazione.registri_numerazione.recupero.sezione_fatture', { n: insieme.fatture.length }) }}
      </h5>
      <table class="app-mini-table" data-test="fatture">
        <thead>
          <tr>
            <th>{{ t('amministrazione.registri_numerazione.recupero.col_fattura') }}</th>
            <th>{{ t('amministrazione.registri_numerazione.recupero.col_data') }}</th>
            <th>{{ t('amministrazione.registri_numerazione.recupero.col_cliente') }}</th>
            <th>{{ t('amministrazione.registri_numerazione.recupero.col_totale') }}</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="f in insieme.fatture" :key="f.id">
            <td>{{ f.registro_codice }} {{ numeroFattura(f) }}</td>
            <td>{{ displayDate(f.data) }}</td>
            <td>{{ f.cliente || '—' }}</td>
            <td>{{ formatCurrency(f.totale_doc) }}</td>
          </tr>
        </tbody>
      </table>
    </template>

    <!-- ── 3. La conferma forte, col motivo scritto ───────────────────── -->
    <MotivoDialog
      v-model:visible="motivoVisibile"
      :header="t('amministrazione.registri_numerazione.recupero.libera')"
      :label="t('amministrazione.registri_numerazione.recupero.motivo')"
      :aiuto="t('amministrazione.registri_numerazione.recupero.motivo_aiuto')"
      obbligatorio
      :readonly="false"
      :loading="recuperando"
      :invalid="campiErrati.includes('motivo')"
      :save-label="t('amministrazione.registri_numerazione.recupero.libera')"
      save-severity="danger"
      @conferma="conferma"
    >
      <p v-if="insieme" data-test="conferma-frase">
        {{ t('amministrazione.registri_numerazione.recupero.conferma', {
          fatture: insieme.fatture_ids.length,
          lotti: insieme.lotti_ids.length,
          numero: insieme.numero_da,
        }) }}
      </p>
    </MotivoDialog>
  </AppDialog>
</template>

<style scoped>
.recupero-frasi {
  margin: 0.35rem 0 0;
  padding-left: 1.1rem;
  font-size: 0.85rem;
}
.recupero-lotti {
  display: flex;
  flex-wrap: wrap;
  gap: 0.35rem;
  margin: 0;
}
</style>
