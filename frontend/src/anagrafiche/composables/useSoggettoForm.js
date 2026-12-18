// Scopo: Composable universale per form soggetto PF/PG/ENTE.
// Gestisce tipo soggetto, campi condizionali (natura), matrice indirizzi,
// validazione e reset. Guidato dalla matrice DB tipi_soggetto_dettaglio.

import { reactive, ref, computed, watch } from 'vue'
import { useLookup } from '../../core/composables/useLookup'
import { useFetchVersion } from '../../core/composables/useFetchVersion'
import { useFonteLetture } from './fonteLetture'

// Il sesso che il form PROPONE a video a un privato in creazione: una proposta
// visibile, mai un default scritto senza che nessuno l'abbia visto.
const SESSO_PROPOSTO = 'M'

export function useSoggettoForm(options = {}) {
  // `proponiSesso`: getter, vero quando il form puo' PROPORRE il sesso (in
  // creazione). In modifica no: un privato senza sesso (dato storico) resta
  // vuoto, e il guard del DB chiede a chi lo vede di sceglierlo.
  const { tipoForzato = null, proponiSesso = () => true } = options

  const form = reactive({
    tipo_soggetto_dettaglio_id: tipoForzato || null,
    // PF
    cognome: '',
    nome: '',
    // ⛔ Nessun default (brief-db-sesso-senza-default, 2026-10-09): se la
    //    natura lo pretende il form lo PROPONE, a video (watch sotto).
    sesso: '',
    data_nascita: null,
    comune_nascita_id: null,
    // PG
    ragione_sociale: '',
    // Comuni PF/PG
    codice_fiscale: '',
    partita_iva: '',
    // Lo stato dell'identificativo fiscale (B8 di brief-db-accessi-area-clienti):
    // dice a quale paese appartengono CF e P.IVA. Si corregge con loro, nella
    // stessa finestra (`non_editable_fields`), e per la stessa ragione.
    stato_id: null,
    // Regime fiscale della controparte (I0/D8, 2026-08-29): saliti da
    // `anagrafiche.clienti`, che li teneva su una riga PER FORNITURA — lo stesso
    // soggetto poteva dichiarare valori opposti per gas e acqua. Un ente E' o
    // NON E' una Pubblica Amministrazione.
    // ⚠️ Default 'N', e la direzione e' una decisione: un soggetto di cui
    //    nessuno ha detto nulla NON e' in scissione dei pagamenti — dichiararlo
    //    tale d'ufficio produrrebbe fatture sbagliate su tutta l'anagrafica.
    split_payment: 'N',
    cliente_pa: 'N'
  })

  // Le letture dalla fonte di chi ospita il form (BB `fonteLetture`): le API
  // dell'operatore, o il modulo della pagina d'iscrizione.
  const fonte = useFonteLetture()
  // Lookup tipi soggetto dettaglio
  const tipiSoggetto = useLookup(() => fonte.lookupTipiSoggettoDettaglio(), { immediate: true })
  // Gli stati, con `proposto` (parametro STATO_PROPOSTO_ISO2, dal DB): la
  // preselezione in creazione la fa il drawer, PRIMA della sua fotografia.
  const statiLookup = useLookup(() => fonte.lookupStati())

  // Tipo corrente selezionato (con safe access)
  const tipoCorrente = computed(() =>
    tipiSoggetto.items.value.find(t => t.id === form.tipo_soggetto_dettaglio_id) || null
  )

  const isPF = computed(() => tipoCorrente.value?.natura_soggetto === 'PF')
  const showPartitaIva = computed(() => !!tipoCorrente.value?.piva_obbligatoria)
  const showDatiSocietari = computed(
    () => tipoCorrente.value?.dati_societari_policy != null
      && tipoCorrente.value.dati_societari_policy !== 'NONE'
  )
  const requireDatiSocietari = computed(
    () => tipoCorrente.value?.dati_societari_policy === 'REQUIRED'
  )
  // Sesso: QUANDO serve lo dice la natura (`sesso_policy`, in config), la
  // regola la presidia il guard del DB. REQUIRED (privato) -> obbligatorio;
  // OPTIONAL (ditta individuale) -> facoltativo, il vuoto e' onesto;
  // NONE (societa', enti) -> il campo non c'e'.
  const sessoPolicy = computed(() => tipoCorrente.value?.sesso_policy ?? null)
  const showSesso = computed(() => sessoPolicy.value != null && sessoPolicy.value !== 'NONE')
  const requireSesso = computed(() => sessoPolicy.value === 'REQUIRED')
  // Regime fiscale della controparte: QUALI flag la natura ammette lo dice la
  // configurazione (`cliente_pa_ammesso`, `split_payment_ammesso`), la regola
  // la presidia il guard del DB (`trgfn_soggetti_guard_regime_pa`). Il form la
  // LEGGE: un privato non e' mai una PA ne' in split payment, e i due campi
  // non gli si propongono (brief-db-dati-fiscali-e-societari-del-soggetto, A).
  const showClientePa = computed(() => !!tipoCorrente.value?.cliente_pa_ammesso)
  const showSplitPayment = computed(() => !!tipoCorrente.value?.split_payment_ammesso)
  // Titoli IVA: si mostrano solo se la natura ne ammette almeno uno, dalla
  // matrice del DB (`config.tipi_titolo_iva_tipi_soggetto_dettaglio`).
  const showTitoliIva = computed(() => !!tipoCorrente.value?.titoli_iva_ammessi)

  // ⭐ La proposta e' VISIBILE e si ritira se non serve piu': passando da
  //    privato a ditta individuale l'«M» proposto (non scelto) torna vuoto. Un
  //    valore scelto da chi lo vede non si tocca, salvo dove il sesso non si
  //    indica (NONE), che lo vieta.
  // ⚠️ `flush: 'sync'`: il drawer fa `reset()` e poi rimette lo STESSO tipo di
  //    default; con il flush differito la policy risulterebbe invariata, e alla
  //    seconda creazione l'«M» non verrebbe piu' proposto.
  // ⚠️ `immediate`: con `tipoForzato` e il lookup gia' in cache la policy e'
  //    REQUIRED dal primo istante e non CAMBIA mai: senza, nessuna proposta.
  let sessoProposto = null
  watch(sessoPolicy, (policy) => {
    if (policy === 'NONE') {
      form.sesso = ''
    } else if (policy === 'REQUIRED' && !form.sesso && proponiSesso()) {
      form.sesso = SESSO_PROPOSTO
      sessoProposto = SESSO_PROPOSTO
      return
    } else if (policy !== 'REQUIRED' && sessoProposto && form.sesso === sessoProposto) {
      form.sesso = ''
    }
    sessoProposto = null
  }, { flush: 'sync', immediate: true })

  // I tipi di indirizzo proponibili per la natura scelta (picker del DB,
  // ricaricato al cambio tipo): tutti i tipi, gli esclusi col motivo.
  const matriceIndirizzi = ref([])
  const indirizziObbligatori = computed(
    () => matriceIndirizzi.value.filter(m => m.obbligatorio && m.ammesso)
  )

  // ⚠️ `flush: 'sync'`, come il sesso sopra: il drawer fa `reset()` (che
  //    svuota la matrice) e poi rimette lo STESSO tipo di default. Col flush
  //    differito il tipo risultava invariato, la matrice non si rileggeva e
  //    dalla seconda creazione la sezione indirizzi restava vuota (fino al
  //    2026-12-02, «Crea nuovo» del `SoggettoResolver`).
  // ⚠️ `immediate`: un tipo forzato c'e' dalla nascita e non cambia mai.
  // ⚠️ BB `useFetchVersion`: la risposta di un tipo lasciato (o del reset) non
  //    sovrascrive la matrice del tipo scelto dopo.
  const versioneMatrice = useFetchVersion()
  watch(() => form.tipo_soggetto_dettaglio_id, async (id) => {
    const v = versioneMatrice.tag()
    if (!id) {
      matriceIndirizzi.value = []
      return
    }
    let righe
    try {
      const res = await fonte.lookupTipiIndirizzoNatura(id)
      righe = res.data.data.results
    } catch {
      righe = []
    }
    if (versioneMatrice.isCurrent(v)) matriceIndirizzi.value = righe
  }, { flush: 'sync', immediate: true })

  // Scopo: Validazione campi in base al tipo corrente.
  function validate() {
    const errors = []
    if (!tipoForzato && !form.tipo_soggetto_dettaglio_id) errors.push('tipo_soggetto_dettaglio_id')

    if (isPF.value) {
      if (!form.cognome.trim()) errors.push('cognome')
      if (!form.nome.trim()) errors.push('nome')
      if (requireSesso.value && !form.sesso) errors.push('sesso')
    } else {
      if (!form.ragione_sociale.trim()) errors.push('ragione_sociale')
    }

    if (!form.codice_fiscale.trim()) errors.push('codice_fiscale')
    if (showPartitaIva.value && !form.partita_iva.trim()) errors.push('partita_iva')

    return errors
  }

  // Scopo: Reset form ai valori iniziali.
  function reset() {
    form.tipo_soggetto_dettaglio_id = tipoForzato || null
    form.cognome = ''
    form.nome = ''
    form.sesso = ''
    sessoProposto = null
    form.data_nascita = null
    form.comune_nascita_id = null
    form.ragione_sociale = ''
    form.codice_fiscale = ''
    form.partita_iva = ''
    form.stato_id = null
    form.split_payment = 'N'
    form.cliente_pa = 'N'
    // La lettura in volo del tipo di prima non arriva dopo il reset.
    versioneMatrice.invalidate()
    matriceIndirizzi.value = []
  }

  return {
    form,
    tipiSoggetto,
    statiLookup,
    tipoCorrente,
    isPF,
    showPartitaIva,
    showDatiSocietari,
    requireDatiSocietari,
    showSesso,
    requireSesso,
    showClientePa,
    showSplitPayment,
    showTitoliIva,
    matriceIndirizzi,
    indirizziObbligatori,
    validate,
    reset
  }
}
