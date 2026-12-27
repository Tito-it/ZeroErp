<script setup>
// Scopo: Drawer unico creazione/visualizzazione cliente.
// Form unificato: in creazione campi editabili, in visualizzazione disabled.
// Sezioni extra solo in edit: stato, codici, date, PDP, gestione contatti/indirizzi/banca.
import { ref, watch, computed } from 'vue'
import { useI18n } from 'vue-i18n'
import { useClientiStore } from '../stores/clienti'
import { useAuthStore } from '../../stores/auth'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useDrawerFormPreserve } from '../../core/composables/useDrawerFormPreserve'
import { useNotify } from '../../core/composables/useNotify'
import { useLookup } from '../../core/composables/useLookup'
import { useNascitaRuolo } from '../composables/useNascitaRuolo'
import { useVerificaSoggetto } from '../composables/useVerificaSoggetto'
import { useUtilityDefaultId } from '../../core/composables/useUtilityDefaultId'
import { useFetchVersion } from '../../core/composables/useFetchVersion'
import { useInjectReadonly } from '../../core/composables/useReadonlyMode'
import { motivoBloccoRiga, bloccoAttivo } from '../../core/utils/bloccoMotivo'
import {
  listUtilitiesPerBillingAccount, getClienteFormDefaults, listAltreFornitureCliente,
} from '../api/anagrafiche'
import { lookupUtilitiesPerEmittente } from '../../core/apiCore'
import { DRAWER_WIDTH, TIPO_RUOLO, STATUS_ICONS } from '../../core/constants'
import { NAV_ICONS } from '../../core/navigation'
import { displayDate } from '../../core/utils/date'
import { statoClienteSeverity } from '../../core/utils/severity'
import { voceDalDettaglio } from '../../core/utils/voceDalDettaglio'
import SceltaSoggettoResolver from './SceltaSoggettoResolver.vue'
import NascitaSoggettoSezione from './NascitaSoggettoSezione.vue'
import NascitaRecapitiSezione from './NascitaRecapitiSezione.vue'
import SoggettoPreviewBadges from './SoggettoPreviewBadges.vue'
import ResellerClienteDialog from './ResellerClienteDialog.vue'
import AppDrawer from '../../core/components/AppDrawer.vue'
import LookupSelect from '../../core/components/LookupSelect.vue'
import Select from 'primevue/select'
import InputText from 'primevue/inputtext'
import InputNumber from 'primevue/inputnumber'
import Checkbox from 'primevue/checkbox'
import RadioButton from 'primevue/radiobutton'
import Tag from 'primevue/tag'
import Message from 'primevue/message'
import Button from 'primevue/button'

const { t, te } = useI18n()
const store = useClientiStore()
const auth = useAuthStore()
const { execute, loading, campiErrati } = useApiHandler()
// Un'istanza sua per i valori proposti: la lettura all'apertura non tocca il
// `loading` e i campi errati del salvataggio. Un errore (il parametro del tipo
// proposto mancante o sbagliato) va in toast, e il campo resta vuoto.
const { execute: executeProposti } = useApiHandler()
const { warn } = useNotify()
// ⭐ La nascita del ruolo (BB `useNascitaRuolo`, regola del 2, ok Tid
//    2026-11-30): il soggetto scelto, contatto e indirizzo inline, la loro
//    validazione e il loro pezzo di payload. Fino a quel giorno il cliente ne
//    aveva una copia sua, rimasta fuori quando il BB e' stato estratto.
//    In creazione si vede la sola ricerca; annullata senza scelta, il drawer
//    si chiude (D-BE-T13-5).
const nascita = useNascitaRuolo(TIPO_RUOLO.CLIENTE, { onAbbandono: () => emit('update:visible', false) })
const soggettoSelezionato = nascita.soggetto
// Il cliente nato su un soggetto da verificare: e' il momento naturale per
// verificarlo, e il drawer lo PROPONE (punto 7 di brief-db-accessi-area-clienti).
// Resta un gesto dell'operatore: rifiutare la proposta non cambia il cliente.
const verifica = useVerificaSoggetto()
// ⛔ `useParameterDefaults(['DEFAULT_IVA_ID'])` rimosso il 2026-08-29 (I0/D7-bis
//    del brief brief-be-fe-iva-risolutore-e-regime-cliente): il cliente non
//    porta piu' un codice IVA, quindi non c'e' piu' nessun default da
//    pre-caricare. L'IVA di riga la produrra' il risolutore (I2), e l'influenza
//    del soggetto passa da un titolo documentato (D10), mai da un default.

// Default utility globale: il parametro DEFAULT_UTILITY stocca un codice_interno
// (framework FK-surrogata, DB 2026-05-02). Composable risolve a id locale fra
// le utility che l'azienda del cliente GESTISCE, ammesse per il ruolo CL.
// Se l'azienda non gestisce quella di default, il campo parte vuoto.
const { id: utilityDefaultId, load: loadUtilityDefault } = useUtilityDefaultId({
  ruolo: TIPO_RUOLO.CLIENTE,
  emittenteFiscaleId: () => auth.emittenteScritturaId,
  creazioneManuale: true,
})

// Lookup utility per creazione: le utility che GESTISCE l'azienda su cui nasce
// il cliente (quella su cui la sessione scrive), ammesse per il ruolo CL
// (brief-db-utility-gestite-dall-emittente R-2: il billing account su
// un'utility non gestita il DB lo rifiuta) e, in creazione, senza PDP: il cliente
// creato qui nasce su un'istanza fittizia, e su un'utility col PDP il salvataggio
// lo rifiuta. In edit l'endpoint BA-driven.
// Lazy: load() viene chiamato in watch(visible) solo quando il drawer apre in create.
const utilities = useLookup(
  () => lookupUtilitiesPerEmittente(TIPO_RUOLO.CLIENTE, auth.emittenteScritturaId, { creazioneManuale: true })
)

// Opzioni statiche (label tramite i18n)
// ⛔ `paOptions` (S/N per PA e split payment) spostato in `SoggettoDrawer.vue`
//    il 2026-08-29 (I0/D8): i due flag sono proprieta' del SOGGETTO — un ente
//    e' o non e' una Pubblica Amministrazione, e non lo e' per il gas e non per
//    l'acqua. Qui non resta nessun consumatore.
// ⛔ `garanziaTipoOptions` (D deposito, F fideiussione, scritte qui) ritirate il
//    2026-12-01 (brief-db-tipi-di-garanzia-del-cliente §4): i tipi sono il
//    catalogo `config.tipi_garanzia`, che l'installazione allarga dal pannello.
//    La tendina li legge dal lookup generico (valore: `codice_interno`).

const props = defineProps({
  visible: Boolean,
  mode: { type: String, default: 'create' },
  clienteId: { type: Number, default: null }
})

const emit = defineEmits(['update:visible', 'saved', 'cancelled'])

const isEdit = computed(() => props.mode === 'edit')

// Lookup utility BA-driven (FE-4.5 refactor operatore-emittenti).
// In modalita' edit il BA esiste gia': chiamiamo il nuovo endpoint che
// restituisce utility ammesse per il ruolo CL del BA, intersecate con la
// matrice slot/override dell'emittente associato. Sempre singola entry
// (l'utility del BA e' immutabile) ma coerente con la semantica refactor.
const utilitiesBaDriven = ref([])
const utilitiesBaLoading = ref(false)
async function loadUtilitiesBaDriven(billingAccountId) {
  if (!billingAccountId) {
    utilitiesBaDriven.value = []
    return
  }
  utilitiesBaLoading.value = true
  try {
    const res = await listUtilitiesPerBillingAccount(billingAccountId, TIPO_RUOLO.CLIENTE)
    const results = res.data.data?.results || []
    utilitiesBaDriven.value = results.map(r => ({
      id: r.utility_id,
      codice: r.codice,
      descrizione: r.descrizione,
      is_personalizzata_per_ef: r.is_personalizzata_per_ef,
    }))
  } catch (err) {
    utilitiesBaDriven.value = []
    console.warn('ClienteDrawer: loadUtilitiesBaDriven failed', err)
  } finally {
    utilitiesBaLoading.value = false
  }
}
// Sorgente effettiva del Select utility: BA-driven in edit, manual in create.
const utilityOptions = computed(() => isEdit.value ? utilitiesBaDriven.value : utilities.items.value)
const utilityLoading = computed(() => isEdit.value ? utilitiesBaLoading.value : utilities.loading.value)

// === Le altre forniture del soggetto (D-F-7 di brief-db-fornitore-per-azienda) ===
// Chi e' gia' cliente ha indirizzi che servono altre forniture: quello scritto
// qui vale per la sola fornitura nuova, e il form chiede se vale per tutte.
// ⭐ Quali sono lo dice il backend: non chiuse, e della sola azienda di lavoro.
//    Nessuna: nessuna domanda.
const altreForniture = ref([])
const altreFornitureInLettura = ref(false)
const tutteLeForniture = ref(false)
const { execute: executeAltre } = useApiHandler()
const fgAltre = useFetchVersion()
const altreFornitureTesto = computed(() =>
  altreForniture.value.map((f) => `${f.utility_descrizione} (${f.ba_codice})`).join(', '))

watch(
  () => [soggettoSelezionato.value?.id ?? null, auth.emittenteScritturaId, isEdit.value],
  async ([soggettoId, emittenteId]) => {
    const v = fgAltre.tag()
    // ⚠️ In modifica la domanda non c'e' e la scelta NON si azzera: dopo il
    //    Salva della creazione il padre porta `mode` a 'edit' a drawer aperto,
    //    e il form appena salvato risulterebbe modificato (`formSalvato`).
    //    La creazione successiva la azzera, col soggetto.
    if (isEdit.value) return
    altreForniture.value = []
    tutteLeForniture.value = false
    altreFornitureInLettura.value = false
    if (!soggettoId || emittenteId == null) return
    // ⚠️ Il Salva aspetta la risposta: prima, la scelta non si e' ancora vista.
    altreFornitureInLettura.value = true
    const dati = await executeAltre(() => listAltreFornitureCliente(soggettoId))
    if (!fgAltre.isCurrent(v)) return
    altreForniture.value = dati?.results ?? []
    altreFornitureInLettura.value = false
  },
)

// Scopo: il pezzo di payload della nascita, con la scelta su ogni indirizzo.
function payloadNascita() {
  const p = nascita.payload()
  if (tutteLeForniture.value && p.indirizzi) {
    p.indirizzi = p.indirizzi.map((i) => ({ ...i, tutte_le_forniture: true }))
  }
  return p
}

// Form unificato (usato sia in create che in edit/view)
const form = ref({})
const detail = ref(null) // dati extra solo per visualizzazione

// Modifiche non salvate (BB useDrawerFormPreserve): il form, il soggetto
// scelto in creazione, e contatto e indirizzo inline (il Salva della creazione
// li manda insieme al cliente).
// ⚠️ Senza condizione su `isEdit`: dopo la creazione il padre porta `mode` a
//    'edit' a drawer aperto, e togliere le chiavi farebbe sembrare «modificato»
//    un form appena salvato. In modifica i due form non si vedono e non cambiano.
const formSalvato = computed(() => ({
  ...form.value,
  ...nascita.fotografia(),
  tutte_le_forniture: tutteLeForniture.value,
}))
const { fissa, modificato, chiudiConConferma } = useDrawerFormPreserve(formSalvato, { visibile: () => props.visible })

// Scopo: Valori default per un nuovo cliente.
function defaultForm() {
  return {
    utility_id: null, indirizzo_dettaglio_id: null,
    ba_categoria_cliente_id: null,
    modalita_pagamento_id: null, termine_pagamento_id: null,
    servizio_da_fatturare: true,
    // Il tipo proposto arriva dal backend all'apertura (`leggiProposti`,
    // scritto dopo il controllo di versione): nessun valore scritto qui.
    garanzia_tipo: null, garanzia_importo: 0,
    stato_cliente_id: null
  }
}

function resetForm() {
  nascita.reset()
  detail.value = null
  form.value = defaultForm()
  utilitiesBaDriven.value = []
}

// Scopo: Popola form dai dati dettaglio (edit mode).
function populateFormFromDetail(d) {
  form.value = {
    utility_id: d.utility_id,
    indirizzo_dettaglio_id: d.istanza_indirizzo_dettaglio_id,
    // Categoria cliente in sola lettura: mostrata ma NON modificabile (F3-FE-04).
    // In edit la categoria non finisce nel payload PATCH; le modifiche passano
    // per contratto (F3-FE-05) o azione dedicata con storicizzazione.
    ba_categoria_cliente_id: d.ba_categoria_cliente_id,
    modalita_pagamento_id: d.modalita_pagamento_id,
    termine_pagamento_id: d.termine_pagamento_id,
    servizio_da_fatturare: d.servizio_da_fatturare ?? true,
    // Il tipo che il cliente ha, anche nessuno: un ripiego qui mostrerebbe un
    // tipo che il cliente non ha (fino al 2026-12-01 era `'D'`).
    garanzia_tipo: d.garanzia_tipo ?? null,
    stato_cliente_id: d.stato_cliente_id,
    garanzia_importo: d.garanzia_importo || 0
  }
}

// Il tipo di garanzia che il cliente HA GIA', per la tendina (`voceCorrente` di
// `LookupSelect`): la tendina propone i soli tipi in uso, e uno ritirato o
// spento dopo la scelta resta del cliente. Senza questa voce il campo
// apparirebbe vuoto con un valore dentro. BB `voceDalDettaglio`.
const voceGaranziaCorrente = computed(() => voceDalDettaglio(detail.value, {
  valore: 'garanzia_tipo',
  valueField: 'codice_interno',
  campi: { codice: 'garanzia_tipo_codice', descrizione: 'garanzia_tipo_descrizione' },
}))

// Scopo: i valori che il form di un cliente nuovo propone (il tipo di
// garanzia), dal backend, che li legge dal DB come li legge il DEFAULT della
// colonna. Il form li mostra; scritti solo se il campo e' ancora vuoto.
// ⚠️ Li scrive il chiamante DOPO `fgFv.isCurrent(v)`, non questa funzione: una
//    risposta arrivata dopo che il drawer si e' chiuso e riaperto in modifica
//    finirebbe nel form di un cliente esistente senza tipo (la colonna e'
//    nullable), e il Salva la manderebbe.
async function leggiProposti() {
  return executeProposti(() => getClienteFormDefaults())
}

// Scopo: estrae soggetto_ruolo_id CLIENTE dal soggetto selezionato (se ha gia il ruolo)
const previewRuoloId = computed(() => {
  const ruoli = soggettoSelezionato.value?.ruoli || []
  const cliente = ruoli.find(r => r.codice === TIPO_RUOLO.CLIENTE)
  return cliente?.soggetto_ruolo_id || null
})

// Versione per invalidare risposte async stantie: se il drawer si chiude
// (o si riapre) prima che fetchDetail/loadUtilities atterrino, la risposta
// vecchia viene scartata invece di popolare il form attuale.
const fgFv = useFetchVersion()

// Gate rendering: il contenuto del drawer appare solo quando i dati chiave
// sono pronti. Evita il "flash" di sezioni vuote che si popolano a tempi
// diversi durante l'animazione di apertura.
const ready = ref(false)

// ⭐ DUE CANCELLI, e servono per due motivi diversi: `ready` → i DATI sono
//    arrivati (fetchDetail + utility del BA); la fine dell'ANIMAZIONE di
//    apertura la aspetta AppDrawer (dal 2026-10-03), che monta il corpo solo
//    allora. Il form si monta quando valgono entrambi.
// 🔴 `v-if` e non `v-show`: `v-show` MONTA comunque tutto il sottoalbero, e i
//    tre `LookupSelect` di questo drawer fanno fetch AL MOUNT — durante lo
//    slide-in partivano tre richieste in piu', e l'animazione si inceppava.

// Carica dati. ⚠️ Anche su `mode` e id: dopo la CREATE il padre riapre in
// modifica (`useDrawerSavedListRefresh` → `editRow`) col drawer GIA' visibile,
// e col solo `visible` il dettaglio non si leggeva: restava il form della
// creazione, con l'utility vuota (le opzioni della modifica vengono dal BA) e
// garanzia e importo della creazione (fino al 2026-12-01; come `FornitoreDrawer`).
watch([() => props.visible, () => props.mode, () => props.clienteId], async ([val]) => {
  if (!val) { fgFv.invalidate(); ready.value = false; return }
  const v = fgFv.tag()
  ready.value = false

  // Lazy load dei lookup: partono solo all'apertura effettiva del drawer,
  // non al mount del parent. Cache interna (loaded flag) evita rifetch.
  // loadUtilityDefault e' awaitato sotto (branch CREATE) per garantire
  // utility_id risolto al primo render.
  // ⚠️ `reload`, non `load`: le utility sono quelle dell'azienda su cui la
  //    sessione scrive, che cambia col cambio d'azienda in topbar fra
  //    un'apertura e l'altra; la cache del primo giro proporrebbe le vecchie.
  if (!isEdit.value) {
    utilities.reload()
  }
  if (isEdit.value && props.clienteId) {
    // Non letto: l'errore va in toast, e il form non si monta.
    const d = await execute(() => store.fetchDetail(props.clienteId))
    if (!fgFv.isCurrent(v) || !d) return
    detail.value = d
    // Refactor operatore-emittenti: in edit le utility vengono dal BA
    // (filtrate per emittente associato + parametri override). Attendiamo
    // il caricamento delle options PRIMA di popolare il form: altrimenti
    // PrimeVue Select riceve v-model con valore non presente in options
    // e non lo riconcilia quando le options arrivano.
    if (d.billing_account_id) {
      await loadUtilitiesBaDriven(d.billing_account_id)
      if (!fgFv.isCurrent(v)) return
    }
    // Difensivo: se la matrice BA-driven non include l'utility corrente del
    // BA (matrice/emittente variati dopo la creazione, oppure endpoint che
    // filtra piu' stretto), iniettiamo una entry dal dettaglio per garantire
    // che il Select visualizzi comunque il valore corrente. Il Select e'
    // disabled in edit, quindi non crea side-effect di selezione.
    if (d.utility_id && !utilitiesBaDriven.value.some(u => u.id === d.utility_id)) {
      utilitiesBaDriven.value = [
        {
          id: d.utility_id,
          codice: d.utility_codice || '',
          descrizione: d.utility_descrizione || '',
        },
        ...utilitiesBaDriven.value,
      ]
    }
    populateFormFromDetail(d)
  } else {
    resetForm()
    // ⚠️ Prima dell'utility di default (che aspetta il backend): il drawer
    //    resta chiuso da subito e si vede la sola ricerca.
    nascita.avvia()
    // Attendiamo utilityDefault cosi' la Utility di default e' gia' presente al
    // primo render → niente flash da null a valore.
    // utilityDefault risolve codice_interno -> id via lookup utilities-per-emittente.
    const [, proposti] = await Promise.all([loadUtilityDefault(), leggiProposti()])
    if (!fgFv.isCurrent(v)) return
    if (utilityDefaultId.value) {
      form.value.utility_id = utilityDefaultId.value
    }
    if (proposti?.garanzia_tipo && form.value.garanzia_tipo == null) {
      form.value.garanzia_tipo = proposti.garanzia_tipo
    }
    // La matrice degli indirizzi del ruolo CL si legge alla scelta del
    // soggetto (`seguiSoggettoDelRuolo`): prima la sezione non c'e'.
  }
  // Fotografia dopo il popolamento completo (dettaglio o default + utility di default).
  fissa()
  ready.value = true
})

// Scopo: Costruisce il payload dei campi editabili (condiviso tra create e update).
function buildEditablePayload() {
  const f = form.value
  return {
    modalita_pagamento_id: f.modalita_pagamento_id || null,
    termine_pagamento_id: f.termine_pagamento_id || null,
    servizio_da_fatturare: f.servizio_da_fatturare,
    garanzia_tipo: f.garanzia_tipo,
    garanzia_importo: f.garanzia_importo || 0,
    // ⛔ `stato_cliente_id` NON si manda (2026-09-26): lo stato cambia con la
    //    sua azione, non dal form, e il backend lo scartava in silenzio. Da
    //    quel giorno una chiave fuori contratto e' un 400.
  }
}

// Scopo: Salva cliente (create o update).
async function onSave() {
  if (isEdit.value) {
    // Update: solo campi editabili
    const result = await execute(
      () => store.update(props.clienteId, buildEditablePayload()),
      { successMessage: t('anagrafiche.clienti.cliente_salvato') }
    )
    // Salvato: la fotografia e' il form di adesso (il parent decide se chiudere o riaprire in edit).
    if (result !== null) { fissa(); emit('saved', result) }
  } else {
    // Contatto inline: EMPTY passa, PARTIAL blocca (mirror della regola
    // backend, nel BB della nascita); qui in piu' l'avviso.
    if (!nascita.contattoValido()) {
      warn(t('anagrafiche.clienti.contatto_campi_obbligatori'))
      return
    }

    // Create: campi editabili + soggetto + utility + indirizzo + contatto
    if (!soggettoSelezionato.value || !form.value.utility_id) return
    // Soggetto, e contatto e indirizzi solo se compilati: il pezzo della nascita.
    const payload = {
      ...payloadNascita(),
      utility_id: form.value.utility_id,
      indirizzo_dettaglio_id: form.value.indirizzo_dettaglio_id || null,
      ba_categoria_cliente_id: form.value.ba_categoria_cliente_id,
      ...buildEditablePayload(),
    }
    const result = await execute(
      () => store.create(payload),
      { successMessage: t('anagrafiche.clienti.cliente_creato') }
    )
    // Salvato: la fotografia e' il form di adesso (il parent decide se chiudere o riaprire in edit).
    if (result !== null) {
      // Il soggetto della proposta si legge PRIMA del `saved`: il parent puo'
      // chiudere il drawer, e la nascita si azzera.
      const soggetto = soggettoSelezionato.value
      fissa()
      emit('saved', result)
      if (soggetto?.da_verificare && verifica.puoVerificare.value) {
        verifica.chiediVerifica(soggetto.id, {
          messaggio: t('anagrafiche.soggetti.verifica_proposta', { nome: soggetto.ragione_sociale || '' }),
        })
      }
    }
  }
}

// canSave: in creazione richiede soggetto + utility, e una sessione che ha un
// emittente su cui scrivere (`emittenteScritturaId`: l'emittente
// dell'operatore, o quello scelto dal super admin). Stessa regola del DB
// (`script.fn_check_user_can_create_ba`, rev 2026-08-04).
// ⛔ Fino al 2026-09-26 guardava `isAdminGlobale`, scritto quando il super
//    admin non poteva ancora scegliere un emittente: lo bloccava anche dopo
//    la scelta, e anche in MODIFICA, che il DB non vieta.
const canSave = computed(() => {
  if (!soggettoSelezionato.value || !form.value.utility_id) return false
  // F3-FE-04: categoria cliente obbligatoria in creazione (no default implicito).
  if (!isEdit.value && !form.value.ba_categoria_cliente_id) return false
  if (!isEdit.value && auth.emittenteScritturaId == null) return false
  if (!isEdit.value && nascita.motivoPermesso.value) return false
  if (altreFornitureInLettura.value) return false
  return true
})

// Scopo: Mostra data + label dell'evento stato corrente del cliente.
// Logica risolta dal backend (Fase 4): la fn DB
// anagrafiche.fn_get_evento_stato_corrente_cliente confronta sosp vs
// riatt e ritorna data_evento_stato + tipo_evento_stato. Niente piu'
// computed con sosp > riatt nel frontend.
const EVENTO_LABEL_KEY = {
  SOSPENSIONE: 'anagrafiche.clienti.col_sospeso_il',
  RIATTIVAZIONE: 'anagrafiche.clienti.col_riattivato_il',
}
// === Reseller del cliente (brief-db-reseller §6.5, solo in modifica) ===
// ⭐ Si da' dopo la nascita (D-R-29): il picker vuole il billing account.
// Permesso ⇒ nascondi (sola lettura: niente pulsante); stato ⇒ disabilita col
// motivo, dalla stessa check del DB che rifiuterebbe (`can_cambia_reseller`).
const isReadonly = useInjectReadonly()
const resellerDialogVisible = ref(false)
const resellerTesto = computed(() => {
  const d = detail.value
  if (!d?.ba_reseller_id) return t('anagrafiche.clienti.reseller_nessuno')
  return `${d.ba_reseller_codice ?? ''} — ${d.ba_reseller_descrizione ?? ''}`
})
const resellerBloccato = computed(() =>
  bloccoAttivo(detail.value, 'can_cambia_reseller', 'can_cambia_reseller'))
const resellerMotivo = computed(() =>
  motivoBloccoRiga(t, te, detail.value, 'can_cambia_reseller'))

// Scopo: dopo il gesto rilegge il dettaglio, e del dettaglio prende solo cio'
//        che il form non tiene: le modifiche non salvate restano.
async function onResellerSalvato() {
  const id = props.clienteId
  const v = fgFv.tag()
  const d = await store.fetchDetail(id)
  if (!fgFv.isCurrent(v) || props.clienteId !== id) return
  detail.value = d
}

const eventoStatoDetail = computed(() => {
  if (!detail.value?.data_evento_stato || !detail.value?.tipo_evento_stato) return null
  const labelKey = EVENTO_LABEL_KEY[detail.value.tipo_evento_stato]
  if (!labelKey) return null  // tipo evento sconosciuto → niente label, no errore
  return { label: t(labelKey), date: detail.value.data_evento_stato }
})

</script>

<template>
  <!-- Il chrome e' di AppDrawer dal 2026-10-03
       (work-done/analisi-fe-chrome-drawer.md). -->
  <!-- In creazione il drawer si apre dopo la scelta del soggetto: prima si
       vede la sola ricerca (`nascita.inAttesa`, D-BE-T13-5). -->
  <AppDrawer
    :visible="props.visible && !nascita.inAttesa.value"
    :title="t('anagrafiche.clienti.cliente')"
    :icon="NAV_ICONS.CLIENTI"
    :action="isEdit ? t('common.edit') : t('common.new')"
    :width="DRAWER_WIDTH.COMPLEX"
    :modificato="modificato"
    :conferma-uscita="chiudiConConferma"
    :loading="loading"
    :save-disabled="!ready || (!isEdit && !canSave)"
    @update:visible="(v) => emit('update:visible', v)"
    @cancel="emit('cancelled')"
    @save="onSave"
  >
    <div v-if="!ready" class="app-loading">
      <i :class="STATUS_ICONS.CARICAMENTO" style="font-size: 1.5rem;"></i>
    </div>
    <template v-else>

        <!-- === Soggetto === (BB della nascita: il soggetto scelto o il
             pulsante della ricerca in creazione, il banner in modifica) -->
        <NascitaSoggettoSezione
          v-if="!isEdit || detail"
          :nascita="nascita"
          :soggetto-del-ruolo="isEdit ? detail : null"
          :titolo="t('anagrafiche.clienti.section_soggetto')"
        />

        <!-- Sezioni dati cliente: visibili solo dopo selezione soggetto (create) o sempre (edit) -->
        <template v-if="isEdit || soggettoSelezionato">

        <!-- === Servizio === -->
        <h4>{{ t('anagrafiche.clienti.section_servizio') }}</h4>
        <!-- Banner refactor operatore-emittenti (solo creazione) -->
        <Message v-if="!isEdit && auth.emittenteScritturaId == null" severity="warn" :closable="false" class="mt-05">
          {{ t('anagrafiche.clienti.banner_scegli_emittente') }}
        </Message>
        <Message v-else-if="!isEdit && auth.emittenteScritturaNome" severity="info" :closable="false" class="mt-05">
          {{ t('anagrafiche.clienti.banner_emittente_corrente', { nome: auth.emittenteScritturaNome }) }}
        </Message>
        <!-- Riga: utility + servizio_da_fatturare + stato (edit) -->
        <div class="cliente-servizio-row">
          <div class="form-field" style="flex: 2;">
            <label>{{ t('anagrafiche.clienti.field_utility') }} <span v-if="!isEdit">*</span></label>
            <Select v-model="form.utility_id" :options="utilityOptions" :loading="utilityLoading"
              option-label="descrizione" option-value="id" :placeholder="t('anagrafiche.clienti.select_utility')"
              :disabled="isEdit"
              :invalid="campiErrati.includes('utility_id')"
            />
          </div>
          <div class="form-field" style="flex: 1;">
            <label>{{ t('anagrafiche.clienti.field_servizio_fatturare') }}</label>
            <Checkbox v-model="form.servizio_da_fatturare" :binary="true" />
          </div>
          <div v-if="isEdit && detail" class="form-field" style="flex: 1; align-self: flex-end;">
            <Tag :value="detail.stato_descrizione" :severity="statoClienteSeverity(detail.stato_codice_interno)"
              style="font-size: 0.95rem; padding: 0.5rem 1rem;" />
          </div>
        </div>

        <!-- === Riepilogo identificativo (solo edit, readonly) === -->
        <template v-if="isEdit && detail">
          <div class="form-grid-2col">
            <div class="form-field">
              <label>{{ t('anagrafiche.clienti.field_ba_codice') }}</label>
              <InputText :model-value="detail.ba_codice" disabled />
            </div>
            <div class="form-field">
              <label>{{ t('anagrafiche.clienti.field_istanza_codice') }}</label>
              <InputText :model-value="detail.istanza_codice" disabled />
            </div>
          </div>
          <div class="form-grid-2col">
            <div class="form-field">
              <label>{{ t('anagrafiche.clienti.col_data_attivazione') }}</label>
              <InputText :model-value="displayDate(detail.data_attivazione)" disabled />
            </div>
            <div v-if="detail.data_chiusura" class="form-field">
              <label>{{ t('anagrafiche.clienti.field_data_chiusura') }}</label>
              <InputText :model-value="displayDate(detail.data_chiusura)" disabled />
            </div>
          </div>
          <div v-if="eventoStatoDetail" class="form-field">
            <label>{{ eventoStatoDetail.label }}</label>
            <InputText :model-value="displayDate(eventoStatoDetail.date)" disabled />
          </div>
          <div v-if="detail.pdp_id" class="form-field">
            <label>{{ t('anagrafiche.clienti.field_pdp') }}</label>
            <InputText :model-value="detail.pdp_id" disabled />
          </div>
        </template>

        <!-- === Reseller (solo edit) === -->
        <template v-if="isEdit && detail">
          <h4>{{ t('anagrafiche.clienti.section_reseller') }}</h4>
          <div class="cliente-servizio-row">
            <div class="form-field" style="flex: 2;">
              <label for="cliente-reseller">{{ t('anagrafiche.clienti.field_reseller') }}</label>
              <InputText id="cliente-reseller" :model-value="resellerTesto" disabled />
            </div>
            <Tag v-if="detail.ba_reseller_obsoleto_dal" severity="warn"
              :value="t('anagrafiche.clienti.reseller_ritirato_dal', { data: displayDate(detail.ba_reseller_obsoleto_dal) })" />
            <span v-if="!isReadonly" v-tooltip.top="resellerBloccato ? resellerMotivo : null">
              <Button :label="t('anagrafiche.clienti.reseller_cambia')" outlined
                :disabled="resellerBloccato"
                @click="resellerDialogVisible = true" />
            </span>
          </div>
        </template>

        <!-- === Pagamento === -->
        <h4>{{ t('anagrafiche.clienti.section_pagamento') }}</h4>
        <div class="form-grid-2col">
          <div class="form-field">
            <label>
              {{ t('anagrafiche.clienti.field_categoria_cliente') }}
              <span v-if="!isEdit">*</span>
            </label>
            <LookupSelect v-model="form.ba_categoria_cliente_id"
              rel="anagrafiche.categorie_clienti"
              :placeholder="t('anagrafiche.clienti.select_categoria_cliente')"
              :disabled="isEdit" />
          </div>
        </div>
        <div class="form-grid-2col">
          <div class="form-field">
            <label>{{ t('anagrafiche.clienti.field_modalita_pagamento') }}</label>
            <LookupSelect v-model="form.modalita_pagamento_id" rel="config.modalita_pagamento"
              :placeholder="t('anagrafiche.clienti.select_modalita')" show-clear
              :invalid="campiErrati.includes('modalita_pagamento_id')" />
          </div>
          <div class="form-field">
            <label>{{ t('anagrafiche.clienti.field_termine_pagamento') }}</label>
            <!-- Un valore che non esiste: `E_PADRE_INESISTENTE` col campo, dal
                 guard dei cataloghi del cliente (come il tipo di garanzia). -->
            <LookupSelect v-model="form.termine_pagamento_id" rel="config.termini_pagamento"
              :placeholder="t('anagrafiche.clienti.select_termine')" show-clear
              :invalid="campiErrati.includes('termine_pagamento_id')" />
          </div>
        </div>

        <!-- ⛔ === Sezione PA rimossa il 2026-08-29 (I0/I8) ===
             I due flag (Pubblica Amm. / Split payment) sono saliti sul SOGGETTO
             (D8): un ente e' o non e' una PA, e non lo e' per il gas e non per
             l'acqua — qui stavano su una riga PER FORNITURA, che ammetteva tre
             valori diversi per la stessa partita IVA. Si gestiscono dal
             `SoggettoDrawer`.
             I tre codici (CIG/CUP/commessa) sono andati sul CONTRATTO (D9):
             nominano una gara e un atto, non un cliente — una PA con tre
             contratti ha tre CIG. Si gestiscono dal `ContrattoDrawer`.
             ⚠️ La sezione sparisce intera, titolo compreso: un `<h4>` senza
             campi sotto e' peggio di un campo sbagliato, perche' non ha
             nemmeno un modo di essere notato. -->

        <!-- === Garanzia === -->
        <h4>{{ t('anagrafiche.clienti.section_garanzia') }}</h4>
        <div class="form-grid-2col">
          <div class="form-field">
            <label>{{ t('anagrafiche.clienti.field_garanzia_tipo') }}</label>
            <!-- Dal catalogo dei tipi di garanzia; per un cliente nuovo o un
                 cambio i soli tipi in uso (`includi-obsoleti` spento), quello
                 che il cliente ha resta leggibile anche se ritirato. Un tipo
                 che non esiste e' un 400 sul campo. Svuotare toglie il tipo
                 (solo in modifica: alla nascita il DB scrive il proposto). -->
            <LookupSelect v-model="form.garanzia_tipo"
              rel="config.tipi_garanzia"
              value-field="codice_interno"
              :includi-obsoleti="false"
              :voce-corrente="voceGaranziaCorrente"
              :show-clear="isEdit"
              :placeholder="t('anagrafiche.clienti.field_garanzia_tipo')"
              :invalid="campiErrati.includes('garanzia_tipo')" />
          </div>
          <div class="form-field">
            <label>{{ t('anagrafiche.clienti.field_garanzia_importo') }}</label>
            <InputNumber v-model="form.garanzia_importo" :min="0"
              mode="decimal" :min-fraction-digits="2" />
          </div>
        </div>

        <!-- === Contatto e indirizzo inline (solo creazione, BB della nascita) === -->
        <NascitaRecapitiSezione v-if="!isEdit" :nascita="nascita" :campi-errati="campiErrati">
          <template #prima-indirizzo>
            <Message v-if="altreForniture.length" severity="info" :closable="false">
              <p class="altre-forniture-testo">
                {{ t('anagrafiche.clienti.altre_forniture_avviso', { forniture: altreFornitureTesto }) }}
              </p>
              <div class="altre-forniture-scelta">
                <RadioButton v-model="tutteLeForniture" :value="false" input-id="indirizzo-solo-questa" />
                <label for="indirizzo-solo-questa">{{ t('anagrafiche.clienti.indirizzo_solo_questa') }}</label>
              </div>
              <div class="altre-forniture-scelta">
                <RadioButton v-model="tutteLeForniture" :value="true" input-id="indirizzo-tutte" />
                <label for="indirizzo-tutte">{{ t('anagrafiche.clienti.indirizzo_tutte') }}</label>
              </div>
            </Message>
          </template>
        </NascitaRecapitiSezione>

        </template><!-- fine v-if="isEdit || soggettoSelezionato" -->

      <!-- Badge indirizzi/contatti/conti — creazione: readonly preview, edit: editabile -->
      <SoggettoPreviewBadges v-if="!isEdit && previewRuoloId"
        :soggetto-ruolo-id="previewRuoloId"
        preview />
      <!-- §1.6: accessi web (portale + shop) tramite pulsante Web in
           SoggettoPreviewBadges, apre WebAccessiDrawer autonomo. Il
           pulsante compare solo in edit (richiede BA persistito e un
           clienteId valido per chiamare gli endpoint stato/invio). -->
      <SoggettoPreviewBadges v-else-if="isEdit && detail"
        :soggetto-ruolo-id="detail.soggetto_ruolo_id"
        :istanza-utility-id="detail.istanza_utility_id"
        entita-tipo-web="cliente"
        :entita-id-web="props.clienteId" />
    </template>

  </AppDrawer>

  <!-- La ricerca del soggetto (solo creazione), accanto al drawer: dentro non
       si aprirebbe a drawer chiuso. -->
  <SceltaSoggettoResolver v-if="!isEdit" :scelta="nascita" />

  <ResellerClienteDialog v-if="isEdit"
    v-model:visible="resellerDialogVisible"
    :cliente-id="props.clienteId"
    :reseller-attuale-id="detail?.ba_reseller_id ?? null"
    @saved="onResellerSalvato" />
</template>

<style scoped>
.altre-forniture-testo {
  margin: 0 0 0.5rem;
}

.altre-forniture-scelta {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  margin-top: 0.25rem;
}

.cliente-servizio-row {
  display: flex;
  gap: 0.75rem;
  align-items: flex-end;
}
</style>
