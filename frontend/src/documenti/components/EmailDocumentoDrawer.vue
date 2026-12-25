<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: «Invia per email» una stampa: il drawer che compone la mail del
//        documento e la spedisce (brief-db-email-documenti-stampati, giro FE).
//        All'apertura nasce la BOZZA (`POST /core/email/bozze/da-documento/`):
//        testo del template INVIO_DOCUMENTO, file della stampa allegati,
//        destinatario predefinito della controparte. L'operatore sceglie i
//        destinatari fra quelli proposti o li scrive, corregge oggetto e testo,
//        toglie e aggiunge allegati (dal disco o dalle altre stampe del
//        documento), e invia.
//
// ⭐ LA BOZZA E' DEL DATABASE dal primo istante: ogni allegato aggiunto o tolto
//    e' gia' scritto; destinatari, oggetto e testo si scrivono all'invio (un
//    PATCH, solo se cambiati). Uscire senza inviare ANNULLA la bozza, con
//    conferma: una bozza abbandonata non ha una schermata da cui riprenderla.
// ⭐ IL TESTO SI MODIFICA SEMPLICE (scelta di Tid, 2026-12-20): textarea col
//    testo ricavato dall'HTML della bozza, e all'invio partono tutte e due le
//    forme, l'HTML riscritto dal testo (`core/utils/corpoEmail`).
// ⭐ L'ESITO lo dice la bozza che torna dall'invio: SENT (partita), SIMULATA
//    (registrata, non spedita: l'ambiente non spedisce), READY (non e' partita
//    al primo tentativo e il sistema riprova da se': «in invio», D-28).
//    Se dopo l'invio la bozza e' di nuovo DRAFT i tentativi sono finiti
//    (D-28): la mail NON e' partita, lo si dice e il drawer resta aperto.
// ⛔ LA BOZZA E' DI UNA STAMPA, e una risposta puo' arrivare tardi: se il
//    drawer si chiude (o cambia stampa) mentre la bozza sta nascendo, quella
//    che arriva dopo non e' piu' di nessuno. Si annulla e non si mostra:
//    altrimenti alla riapertura su un'altra stampa si comporrebbe la mail del
//    documento di prima (`richiesta`, il numero della nascita in corso).
// ⛔ Formati, limiti, azienda e controparte degli allegati li giudica il DB:
//    qui non c'e' un elenco di MIME ammessi, il rifiuto arriva col suo
//    messaggio.
// ⭐ L'AMBITO SI SCEGLIE IN COMPOSIZIONE (D-36 … D-39, 2026-12-21). La bozza
//    nasce con quello di default della rotta, REPARTO (D-2: la vedono i
//    colleghi); l'AUTORE la passa a personale e indietro, e ogni scelta e'
//    scritta subito (un PATCH del solo `ambito`, come un allegato). Reparto e
//    account li decide il database.
// ⛔ L'ambito a video e' quello della bozza che TORNA, mai quello chiesto: chi
//    non ha un reparto e chiede REPARTO resta personale (D-37), e lo si dice.
// ⚠️ La scelta e' spenta per chi non e' l'autore: e' cortesia, la regola la fa
//    il verbo (`E_EMAIL_BOZZA_AMBITO_SOLO_AUTORE`). Oggi il drawer compone solo
//    bozze appena nate, quindi dell'operatore; il confronto serve il giorno in
//    cui una bozza si riprende.
import { computed, provide, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import InputText from 'primevue/inputtext'
import Textarea from 'primevue/textarea'
import Button from 'primevue/button'
import Tag from 'primevue/tag'
import Message from 'primevue/message'
import SelectButton from 'primevue/selectbutton'
import AppDrawer from '../../core/components/AppDrawer.vue'
import AnteprimaFileDialog from '../../core/components/AnteprimaFileDialog.vue'
import ScaricaFileButton from '../../core/components/ScaricaFileButton.vue'
import VediFileButton from '../../core/components/VediFileButton.vue'
import PdfDocumentiSorgenteDialog from './PdfDocumentiSorgenteDialog.vue'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useConfirmAction } from '../../core/composables/useConfirmAction'
import { useFileDownload } from '../../core/composables/useFileDownload'
import { useNotify } from '../../core/composables/useNotify'
import { READONLY_KEY } from '../../core/composables/useReadonlyMode'
import { useAuthStore } from '../../stores/auth'
import {
  allegaDocumentoBozza, allegaFileBozza, annullaBozza, creaBozzaDaDocumento,
  downloadEmailAllegato, getBozza, inviaBozza, modificaBozza, togliAllegatoBozza,
} from '../../core/api/email'
import { htmlDaTesto, testoDaHtml } from '../../core/utils/corpoEmail'
import { isEmailValid } from '../../core/utils/validators'
import { formatSize } from '../../core/utils/format'
import { DRAWER_WIDTH, MANAGE_ICONS, STATUS_ICONS } from '../../core/constants'

const props = defineProps({
  visible: { type: Boolean, required: true },
  // La stampa da spedire (`documenti.documenti_generati.id`).
  documentoGeneratoId: { type: [Number, null], default: null },
  // Il documento della stampa, per il picker «dalle altre stampe»: le stampe
  // dello stesso documento, con lo stesso emittente.
  sorgenteCode: { type: String, required: true },
  sorgenteId: { type: [Number, null], default: null },
  emittenteFiscaleId: { type: [Number, null], default: null },
})
const emit = defineEmits(['update:visible', 'inviata'])

// ⛔ LA SOLA LETTURA DEL DOCUMENTO NON E' DELLA MAIL (2026-12-21). Il drawer si
//    apre da dentro un documento emesso, che chiude il suo corpo e lo dice alla
//    catena: ereditandola il form era spento e «Invia» non c'era, proprio sui
//    documenti che si spediscono. La mail e' un altro oggetto: chi la spedisce
//    lo decidono l'azione `invia_email`, senza tetto d'area (D-33), e il verbo.
provide(READONLY_KEY, ref(false))

const { t } = useI18n()
const notify = useNotify()
const { execute, messaggioErrore } = useApiHandler()
const { confirmAction } = useConfirmAction()
const { download } = useFileDownload()
const auth = useAuthStore()

// Una variabile del template che il backend non ha potuto rendere resta
// scritta `{{nome}}` (la data, per un documento il cui tipo non ne ha una):
// va detto prima che parta.
const VARIABILE_NON_RESA = /\{\{\s*[\w.]+\s*\}\}/

const bozza = ref(null)
const proposti = ref([])
const form = ref(formVuoto())
// La forma scritta nel DB, per mandare il PATCH solo se qualcosa e' cambiato.
const fotografia = ref(null)
const ccNuovo = ref('')
const caricamento = ref(false)
const lavoro = ref(false)
const pickerVisibile = ref(false)
const fileInput = ref(null)
// ⭐ IL MOTIVO DELL'ULTIMO RIFIUTO RESTA A VIDEO, sopra gli allegati (K-17 di
//    brief-db-fattura-numerata-non-inviata). Una stampa superata, o di una
//    fattura non ancora inviata allo SDI, si rifiuta anche su una bozza aperta
//    prima: il rimedio e' togliere l'allegato, e il toast sparisce prima.
//    La frase e' del backend. Se ne va quando l'operatore toglie un
//    allegato, sceglie un'altra stampa o ritenta; un file caricato dal computer
//    non lo toglie, perche' la stampa rifiutata e' ancora li'. ⚠️ Prima del `watch` immediato, che passa da `azzera`.
const rifiuto = ref(null)
// L'allegato da vedere (`AnteprimaFileDialog`); `null` = dialog chiuso.
// ⚠️ Prima del `watch` immediato, che passa da `azzera`.
const fileDaVedere = ref(null)

function formVuoto() {
  return { destinatario: '', cc: [], oggetto: '', testo: '' }
}

function formDaBozza(b) {
  return {
    destinatario: b.destinatario || '',
    cc: [...(b.destinatari_cc || [])],
    oggetto: b.oggetto || '',
    // Il testo da modificare viene dall'HTML: e' la forma col disegno dei
    // paragrafi (il testo semplice del template e' su una riga sola).
    testo: testoDaHtml(b.corpo_html) || b.corpo_testo || '',
  }
}

function payloadDaForm(f) {
  return {
    destinatario: f.destinatario.trim() || null,
    destinatari_cc: f.cc,
    oggetto: f.oggetto,
    corpo_testo: f.testo,
    corpo_html: htmlDaTesto(f.testo),
  }
}

const allegati = computed(() => bozza.value?.allegati || [])

// ── Ambito ───────────────────────────────────────────────────────────────────

// I due ambiti che si scelgono (D-39). Una bozza con un altro ambito (SISTEMA)
// non ha la scelta: il verbo la rifiuterebbe.
const AMBITO_REPARTO = 'REPARTO'
const AMBITO_PERSONALE = 'OPERATORE'
const opzioniAmbito = computed(() => [
  { value: AMBITO_REPARTO, label: t('documenti.email.ambito_reparto') },
  { value: AMBITO_PERSONALE, label: t('documenti.email.ambito_personale') },
])
const ambitoSceglibile = computed(
  () => opzioniAmbito.value.some((o) => o.value === bozza.value?.ambito),
)
const sonoAutore = computed(() => {
  const io = auth.user?.utente?.auth_user_id ?? null
  return io != null && bozza.value?.creato_da_user_id === io
})

// Scopo: scrive subito l'ambito scelto e mostra quello della bozza che torna.
//        Il form resta quello che l'operatore sta scrivendo. Un rifiuto lo
//        dice il toast di `execute`, e l'ambito a video non si muove.
async function onAmbito(scelto) {
  // `null` e' il clic sull'opzione gia' accesa: non c'e' un ambito vuoto.
  if (!scelto || !bozza.value || scelto === bozza.value.ambito) return
  lavoro.value = true
  try {
    const b = await execute(() => modificaBozza(bozza.value.id, { ambito: scelto }))
    if (!b) return
    applicaBozza(b)
    if (b.ambito !== scelto) notify.info(t('documenti.email.ambito_senza_reparto'))
  } finally {
    lavoro.value = false
  }
}
const destinatarioValido = computed(() => isEmailValid(form.value.destinatario.trim()))
const testoIncompleto = computed(
  () => VARIABILE_NON_RESA.test(form.value.testo) || VARIABILE_NON_RESA.test(form.value.oggetto),
)
const cambiato = computed(
  () => fotografia.value !== null
    && JSON.stringify(payloadDaForm(form.value)) !== JSON.stringify(fotografia.value),
)
const inviabile = computed(
  () => bozza.value?.stato === 'DRAFT' && destinatarioValido.value && !lavoro.value,
)

function applicaBozza(b, { ancheForm = false } = {}) {
  bozza.value = b
  if (ancheForm) {
    form.value = formDaBozza(b)
    fotografia.value = payloadDaForm(form.value)
  }
}

// Il numero della nascita in corso: `azzera` lo avanza, e una risposta che
// torna con un numero vecchio e' di un'apertura che non c'e' piu'.
let richiesta = 0

// Scopo: annulla una bozza che nessuno comporra' (nata per un'apertura gia'
//        chiusa, o lasciata da un cambio di stampa). Senza toast: non e' un
//        gesto dell'operatore. ⚠️ Se l'annullo fallisce la bozza resta DRAFT
//        nel database, come quella di una scheda del browser chiusa a meta'.
function abbandona(b) {
  if (b?.stato !== 'DRAFT') return
  annullaBozza(b.id).catch(() => {})
}

// Scopo: all'apertura nasce la bozza. Un rifiuto (azienda non scelta, stampa
//        senza file, permesso) lo dice il toast di `execute`, e il drawer si
//        chiude: non c'e' niente da comporre.
async function creaBozza() {
  if (props.documentoGeneratoId == null || bozza.value || caricamento.value) return
  const mia = ++richiesta
  caricamento.value = true
  try {
    const data = await execute(() => creaBozzaDaDocumento(props.documentoGeneratoId))
    if (mia !== richiesta) {
      abbandona(data?.bozza)
      return
    }
    if (!data?.bozza) {
      emit('update:visible', false)
      return
    }
    applicaBozza(data.bozza, { ancheForm: true })
    proposti.value = data.destinatari_proposti || []
  } finally {
    if (mia === richiesta) caricamento.value = false
  }
}

function azzera() {
  richiesta += 1
  caricamento.value = false
  bozza.value = null
  proposti.value = []
  form.value = formVuoto()
  fotografia.value = null
  ccNuovo.value = ''
  pickerVisibile.value = false
  fileDaVedere.value = null
  rifiuto.value = null
}

watch(
  () => [props.visible, props.documentoGeneratoId],
  ([aperto, documentoId], precedenti) => {
    if (!aperto) {
      azzera()
      return
    }
    // Un'altra stampa a drawer aperto: la bozza in mano era della prima.
    if (precedenti?.[0] && precedenti[1] !== documentoId) {
      abbandona(bozza.value)
      azzera()
    }
    creaBozza()
  },
  { immediate: true },
)

// Scopo: rilegge la bozza dopo un allegato aggiunto o tolto; il form resta
//        quello che l'operatore sta scrivendo.
async function ricaricaBozza() {
  if (!bozza.value) return
  const b = await execute(() => getBozza(bozza.value.id))
  if (b) applicaBozza(b)
}

// ── Destinatari ──────────────────────────────────────────────────────────────

function etichettaProposto(p) {
  return p.nominativo ? `${p.nominativo} · ${p.email}` : p.email
}

function usaComeDestinatario(p) {
  form.value.destinatario = p.email
  form.value.cc = form.value.cc.filter((e) => e !== p.email)
}

function aggiungiCc(email) {
  const indirizzo = (email || '').trim()
  if (!isEmailValid(indirizzo)) {
    notify.warn(t('documenti.email.cc_non_valido'))
    return false
  }
  if (indirizzo !== form.value.destinatario.trim() && !form.value.cc.includes(indirizzo)) {
    form.value.cc = [...form.value.cc, indirizzo]
  }
  return true
}

function onCcInvio() {
  if (aggiungiCc(ccNuovo.value)) ccNuovo.value = ''
}

function togliCc(email) {
  form.value.cc = form.value.cc.filter((e) => e !== email)
}

// ── Allegati ─────────────────────────────────────────────────────────────────

function apriSceltaFile() {
  fileInput.value?.click()
}

// Scopo: carica i file scelti uno per uno; il primo rifiuto (formato, peso,
//        numero) lo dice il toast e ferma gli altri.
async function onFileScelti(event) {
  const files = Array.from(event.target.files || [])
  event.target.value = ''
  if (!files.length || !bozza.value) return
  lavoro.value = true
  try {
    for (const file of files) {
      const ok = await execute(() => allegaFileBozza(bozza.value.id, file))
      if (ok === null) break
    }
    await ricaricaBozza()
  } finally {
    lavoro.value = false
  }
}

async function onFileStampaScelto(file) {
  if (!bozza.value) return
  pickerVisibile.value = false
  rifiuto.value = null
  lavoro.value = true
  try {
    const ok = await execute(() => allegaDocumentoBozza(bozza.value.id, file.id))
    if (ok === null) rifiuto.value = messaggioErrore.value
    else await ricaricaBozza()
  } finally {
    lavoro.value = false
  }
}

async function togliAllegato(allegato) {
  lavoro.value = true
  try {
    const ok = await execute(() => togliAllegatoBozza(allegato.id))
    if (ok !== null) {
      rifiuto.value = null
      await ricaricaBozza()
    }
  } finally {
    lavoro.value = false
  }
}

function vediAllegato(allegato) {
  fileDaVedere.value = {
    nome: allegato.nome_file,
    carica: async () => (await downloadEmailAllegato(allegato.id)).data,
  }
}

function scaricaAllegato(allegato) {
  download(() => downloadEmailAllegato(allegato.id), { fallbackFilename: allegato.nome_file })
}

// ── Invio e uscita ───────────────────────────────────────────────────────────

const ESITO_INVIO = {
  SENT: (n) => n.success(t('documenti.email.esito_inviata')),
  SIMULATA: (n) => n.info(t('documenti.email.esito_simulata')),
  READY: (n) => n.warn(t('documenti.email.esito_in_invio')),
}
// La bozza tornata DRAFT dopo l'invio: tentativi finiti, la mail non e'
// partita e il sistema non riprova (D-28). Riprova l'operatore.
const STATO_INVIO_FALLITO = 'DRAFT'

// Scopo: scrive destinatari, oggetto e testo (se cambiati) e spedisce. Un
//        rifiuto lascia il drawer aperto sulla bozza, riletta.
async function onInvia() {
  if (!inviabile.value) return
  rifiuto.value = null
  lavoro.value = true
  try {
    const id = bozza.value.id
    if (cambiato.value) {
      const salvata = await execute(() => modificaBozza(id, payloadDaForm(form.value)))
      if (salvata === null) return
      fotografia.value = payloadDaForm(form.value)
    }
    const esito = await execute(() => inviaBozza(id))
    if (!esito) {
      // Prima della rilettura: `execute` azzera il messaggio a ogni chiamata.
      rifiuto.value = messaggioErrore.value
      await ricaricaBozza()
      return
    }
    if (esito.stato === STATO_INVIO_FALLITO) {
      notify.error(t('documenti.email.esito_fallita'))
      applicaBozza(esito)
      return
    }
    ;(ESITO_INVIO[esito.stato] ?? ESITO_INVIO.READY)(notify)
    emit('inviata', esito)
    emit('update:visible', false)
  } finally {
    lavoro.value = false
  }
}

// Scopo: ogni uscita (X, ESC, clic fuori, Annulla) chiede se annullare la
//        mail, e la annulla: una bozza lasciata non si ritrova da nessuna
//        parte. Senza bozza (nascita fallita) si esce e basta.
function confermaUscita(chiudi) {
  if (!bozza.value || bozza.value.stato !== 'DRAFT') {
    chiudi()
    return
  }
  confirmAction({
    header: t('documenti.email.abbandona_titolo'),
    message: t('documenti.email.abbandona_messaggio'),
    acceptLabel: t('documenti.email.abbandona_conferma'),
    acceptIcon: MANAGE_ICONS.DELETE,
    danger: true,
    onAccept: async () => {
      const ok = await execute(() => annullaBozza(bozza.value.id))
      if (ok !== null) chiudi()
    },
  })
}
</script>

<template>
  <AppDrawer
    :visible="visible"
    @update:visible="(v) => emit('update:visible', v)"
    :title="t('documenti.email.titolo')"
    :icon="MANAGE_ICONS.SEND"
    :width="DRAWER_WIDTH.STANDARD"
    :conferma-uscita="confermaUscita"
    :dismissable="!lavoro"
    :loading="lavoro || caricamento"
    :save-disabled="!inviabile"
    :save-label="t('documenti.email.invia')"
    @save="onInvia"
  >
    <div v-if="caricamento" class="app-loading">
      <i class="app-spinner-in-corso" :class="STATUS_ICONS.CARICAMENTO" />
    </div>

    <template v-else-if="bozza">
      <div class="form-grid">
        <div class="form-field">
          <label for="email-doc-a">{{ t('documenti.email.destinatario') }} *</label>
          <InputText
            id="email-doc-a"
            v-model="form.destinatario"
            :invalid="form.destinatario !== '' && !destinatarioValido"
            autocomplete="off"
          />
          <small v-if="!form.destinatario" class="app-field-hint">
            {{ t('documenti.email.destinatario_vuoto') }}
          </small>
          <small
            v-else-if="!destinatarioValido"
            class="app-field-error"
          >{{ t('documenti.email.destinatario_non_valido') }}</small>
        </div>

        <div v-if="proposti.length" class="form-field">
          <span class="app-text-muted">{{ t('documenti.email.proposti') }}</span>
          <ul class="app-elenco-voci">
            <li v-for="p in proposti" :key="`${p.parte}-${p.contatto_id}`" class="app-elenco-voce">
              <span class="app-elenco-voce__nome">{{ etichettaProposto(p) }}</span>
              <!-- `parte` e' CONTROPARTE o il nome della colonna di un'altra
                   parte del documento (il vettore di una bolla): a video si
                   dice solo che non e' la controparte. -->
              <Tag
                v-if="p.parte !== 'CONTROPARTE'"
                :value="t('documenti.email.altra_parte')"
                severity="secondary"
              />
              <Tag v-if="p.predefinito" :value="t('documenti.email.predefinito')" severity="info" />
              <Button
                :label="t('documenti.email.usa_come_a')"
                size="small"
                text
                @click="usaComeDestinatario(p)"
              />
              <Button
                :label="t('documenti.email.usa_come_cc')"
                size="small"
                text
                @click="aggiungiCc(p.email)"
              />
            </li>
          </ul>
        </div>

        <div class="form-field">
          <label for="email-doc-cc">{{ t('documenti.email.cc') }}</label>
          <div v-if="form.cc.length" class="email-doc__cc">
            <Tag v-for="email in form.cc" :key="email" severity="secondary" class="email-doc__cc-voce">
              <span>{{ email }}</span>
              <Button
                :icon="MANAGE_ICONS.TOGLI"
                text
                rounded
                size="small"
                v-tooltip.top="t('documenti.email.togli_cc')"
                @click="togliCc(email)"
              />
            </Tag>
          </div>
          <div class="app-input-with-action">
            <InputText
              id="email-doc-cc"
              v-model="ccNuovo"
              :placeholder="t('documenti.email.cc_placeholder')"
              autocomplete="off"
              @keydown.enter.prevent="onCcInvio"
            />
            <Button
              :icon="MANAGE_ICONS.ADD"
              class="app-action-btn"
              :disabled="!ccNuovo.trim()"
              v-tooltip.top="t('documenti.email.aggiungi_cc')"
              @click="onCcInvio"
            />
          </div>
        </div>

        <div class="form-field">
          <label for="email-doc-oggetto">{{ t('documenti.email.oggetto') }}</label>
          <InputText id="email-doc-oggetto" v-model="form.oggetto" />
        </div>

        <div class="form-field">
          <label for="email-doc-testo">{{ t('documenti.email.testo') }}</label>
          <Textarea id="email-doc-testo" v-model="form.testo" rows="10" auto-resize />
        </div>

        <Message v-if="testoIncompleto" severity="warn" :closable="false">
          {{ t('documenti.email.testo_incompleto') }}
        </Message>

        <!-- Chi vede la mail: il reparto o solo chi la scrive. `allow-empty`
             spento: un ambito c'e' sempre. -->
        <div v-if="ambitoSceglibile" class="form-field">
          <label>{{ t('documenti.email.ambito') }}</label>
          <SelectButton
            :model-value="bozza.ambito"
            :options="opzioniAmbito"
            option-label="label"
            option-value="value"
            :allow-empty="false"
            :disabled="!sonoAutore || lavoro"
            @update:model-value="onAmbito"
          />
          <small class="app-field-hint">
            {{ sonoAutore ? t('documenti.email.ambito_hint') : t('documenti.email.ambito_solo_autore') }}
          </small>
        </div>
      </div>

      <div class="app-drawer-section">
        <div class="email-doc__allegati-testa">
          <h4>{{ t('documenti.email.allegati') }}</h4>
          <Button
            :icon="MANAGE_ICONS.ALLEGATI"
            :label="t('documenti.email.allega_file')"
            size="small"
            outlined
            :disabled="lavoro"
            @click="apriSceltaFile"
          />
          <Button
            v-if="sorgenteId != null"
            :icon="MANAGE_ICONS.ALLEGATI"
            :label="t('documenti.email.allega_da_stampe')"
            size="small"
            outlined
            :disabled="lavoro"
            @click="pickerVisibile = true"
          />
          <input ref="fileInput" type="file" multiple style="display: none" @change="onFileScelti" />
        </div>
        <Message v-if="rifiuto" severity="error" :closable="false" data-rifiuto>{{ rifiuto }}</Message>
        <ul v-if="allegati.length" class="app-elenco-voci">
          <li v-for="a in allegati" :key="a.id" class="app-elenco-voce">
            <Tag
              :value="a.origine === 'DOCUMENTO'
                ? t('documenti.email.origine_stampa')
                : t('documenti.email.origine_file')"
              :severity="a.origine === 'DOCUMENTO' ? 'info' : 'secondary'"
            />
            <span class="app-elenco-voce__nome">{{ a.nome_file }}</span>
            <span class="app-text-muted">{{ formatSize(a.dimensione_bytes) }}</span>
            <VediFileButton :nome="a.nome_file" :mime="a.mime_type" @click="vediAllegato(a)" />
            <ScaricaFileButton @click="scaricaAllegato(a)" />
            <Button
              :icon="MANAGE_ICONS.TOGLI"
              text
              rounded
              size="small"
              severity="danger"
              :disabled="lavoro"
              v-tooltip.top="t('documenti.email.togli_allegato')"
              @click="togliAllegato(a)"
            />
          </li>
        </ul>
        <div v-else class="app-text-muted">{{ t('documenti.email.nessun_allegato') }}</div>
      </div>
    </template>

    <AnteprimaFileDialog v-model:file="fileDaVedere" />

    <PdfDocumentiSorgenteDialog
      v-if="sorgenteId != null"
      v-model:visible="pickerVisibile"
      :sorgente-code="sorgenteCode"
      :sorgente-id="sorgenteId"
      :emittente-fiscale-id="emittenteFiscaleId"
      :title="t('documenti.email.allega_da_stampe')"
      scelta
      @scegli-file="onFileStampaScelto"
    />
  </AppDrawer>
</template>

<style scoped>
.email-doc__cc {
  display: flex;
  flex-wrap: wrap;
  gap: 0.25rem;
  margin-bottom: 0.25rem;
}
.email-doc__cc-voce {
  display: inline-flex;
  align-items: center;
  gap: 0.25rem;
}
.email-doc__allegati-testa {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  flex-wrap: wrap;
  margin-bottom: 0.5rem;
}
.email-doc__allegati-testa h4 {
  margin: 0;
  flex: 1 1 auto;
}
</style>
