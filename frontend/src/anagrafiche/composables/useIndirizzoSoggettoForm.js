// Scopo: Composable per form indirizzo layer soggetto (identita').
// Compone: useIndirizzoBase (form geografico) + useIndirizzoMultiTipo (snapshot/barra tag)
//          + modalita' libera (due forme decise dallo stato, `indirizzoLibero.js`) + payload.
// L'utente compila un indirizzo alla volta, con auto-clone per gli obbligatori mancanti.

import { ref, computed, watch } from 'vue'
import { useLookup } from '../../core/composables/useLookup'
import { useFetchVersion } from '../../core/composables/useFetchVersion'
import { useIndirizzoBase, buildIndirizzoPayload } from './useIndirizzoBase'
import { useIndirizzoMultiTipo } from './useIndirizzoMultiTipo'
import { useFonteLetture } from './fonteLetture'
import {
  assegnaCampiLiberi, campiLiberi, payloadLibero, statoDi, validaLibero,
} from './indirizzoLibero'

export function useIndirizzoSoggettoForm() {
  // Composable base: comune, via, civico, CAP, check duplicato
  const base = useIndirizzoBase()

  // Estendi il form reattivo di base con campi soggetto.
  // Vue 3 reactive() traccia le nuove proprieta' aggiunte dopo la creazione.
  const form = base.form
  form.tipo_indirizzo_codice_interno = null
  assegnaCampiLiberi(form)
  form._isLibera = false

  // Modalita' libera con due slot di memoria: i dati nazionali vengono
  // salvati al toggle verso estero e ripristinati al toggle verso nazionale.
  // Comune e CAP sono della parte geografica (base): la forma libera «del
  // catalogo» li usa, e restano condivisi fra le due modalita'.
  const _savedNazionale = ref(null)
  const _savedEstero = ref(campiLiberi())

  const isLibera = computed({
    get: () => form._isLibera,
    set: (val) => {
      if (val === form._isLibera) return
      if (val) {
        // Nazionale → Estero: salva dati nazionali, ripristina estero
        _savedNazionale.value = base.snapshot()
        assegnaCampiLiberi(form, _savedEstero.value)
      } else {
        // Estero → Nazionale: salva dati estero, ripristina nazionali
        _savedEstero.value = campiLiberi(form)
        if (_savedNazionale.value) {
          base.restore(_savedNazionale.value)
        }
      }
      form._isLibera = val
    },
  })

  // Multi-tipo: snapshot/restore, barra tag, auto-clone
  const multiTipo = useIndirizzoMultiTipo({
    baseSnapshot: base.snapshot,
    baseRestore: base.restore,
    baseReset: base.reset,
    form,
  })

  // Lookup stati per modalita' libera (lazy). Ogni stato porta
  // `catalogo_comuni_completo` (la forma) e `proposto` (la preselezione).
  // Le letture dalla fonte di chi ospita il form (BB `fonteLetture`).
  const fonte = useFonteLetture()
  const statiLookup = useLookup(() => fonte.lookupStati())

  watch(isLibera, (val) => {
    if (val && !statiLookup.loaded.value) statiLookup.load()
  })

  // Lo stato proposto (parametro STATO_PROPOSTO_ISO2, dal DB) si preseleziona
  // quando l'indirizzo libero non ne ha uno: mai scelto in silenzio sopra una
  // scelta dell'operatore.
  watch([isLibera, () => statiLookup.items.value], ([libera, stati]) => {
    if (!libera || form.stato_id || !Array.isArray(stati)) return
    const proposto = stati.find((s) => s.proposto)
    if (proposto) form.stato_id = proposto.id
  })

  // Lo stato scelto, la cui riga decide la forma dell'indirizzo libero
  // (`indirizzoLibero.js`; quali campi mostrare lo decide il componente).
  const statoLibero = computed(() => statoDi(statiLookup.items.value, form.stato_id))

  // --- Validazione ---
  function validate() {
    const errors = []
    if (!form.tipo_indirizzo_codice_interno) errors.push('tipo_indirizzo_codice_interno')

    if (isLibera.value) {
      errors.push(...validaLibero(form, statoLibero.value))
    } else {
      errors.push(...base.validate())
    }
    return errors
  }

  const canSave = computed(() => validate().length === 0)

  const hasIndirizzi = computed(() => {
    if (form.comune_id || (form.indirizzo_libero || '').trim()) return true
    return Object.keys(multiTipo.indirizziSalvati.value).length > 0
  })

  // --- Payload ---
  // Scopo: Costruisce payload da snapshot. Libera ha path dedicato,
  // normalizzato delega a buildIndirizzoPayload (unica source of truth).
  // ⚠️ Il tipo e' `tipo_indirizzo_codice_interno` in ingresso, in uscita e nello
  //    stato del form (2026-11-01, regola C del naming): il DB rifiuta la vecchia
  //    `tipo_indirizzo_codice` con E_CAMPO_NON_AMMESSO, che ora e' solo il display.
  function _buildPayload(snap, codice) {
    if (snap.isLibera) {
      return {
        tipo_indirizzo_codice_interno: codice,
        ...payloadLibero(snap, statoDi(statiLookup.items.value, snap.stato_id)),
      }
    }
    return {
      tipo_indirizzo_codice_interno: codice,
      ...buildIndirizzoPayload(snap),
    }
  }

  // Scopo: Converte snapshot salvati in array payload.
  // Auto-clone NON avviene qui — lo fa la madre del DB
  // `anagrafiche.fn_crea_indirizzi_soggetto` (flag `auto_clone` del payload).
  function toPayloadArray() {
    multiTipo.salvaSnapshot()
    const salvati = { ...multiTipo.indirizziSalvati.value }
    return Object.entries(salvati).map(([codice, data]) => _buildPayload(data, codice))
  }

  // ⭐ Una matrice sola, una fetch alla volta: l'apertura del drawer e la scelta
  //    del soggetto possono avere due letture in volo, e la piu' vecchia (senza
  //    soggetto) non deve sovrascrivere la piu' nuova (BB `useFetchVersion`).
  const versioneMatrice = useFetchVersion()

  // Il soggetto scelto ha gia' il ruolo (lo dice la stessa lettura dei tipi,
  // col soggetto): i suoi indirizzi ci sono gia'.
  const ruoloGiaPresente = ref(false)

  // --- Reset completo ---
  // ⚠️ `invalidate()`: una lettura della matrice partita prima del reset, se
  //    arriva dopo, ripopolerebbe la matrice che il reset ha appena svuotato.
  function reset() {
    versioneMatrice.invalidate()
    ruoloGiaPresente.value = false
    base.reset()
    form.tipo_indirizzo_codice_interno = null
    form._isLibera = false
    assegnaCampiLiberi(form)
    _savedNazionale.value = null
    _savedEstero.value = campiLiberi()
    multiTipo.reset()
  }

  // --- Popola da dati esistenti ---
  function populate(data) {
    base.restore(data)
    form.tipo_indirizzo_codice_interno = data.tipo_indirizzo_codice_interno ?? null
    form._isLibera = !!data.indirizzo_libero
    assegnaCampiLiberi(form, data)
  }

  async function _caricaMatrice(leggi) {
    const t = versioneMatrice.tag()
    let righe
    let presente = false
    try {
      const res = await leggi()
      righe = res.data?.data?.results || []
      presente = res.data?.data?.ruolo_gia_presente === true
    } catch { righe = [] }
    if (!versioneMatrice.isCurrent(t)) return
    ruoloGiaPresente.value = presente
    multiTipo.setMatrice(righe)
  }

  // Scopo: Carica i tipi proponibili per la natura (soggetto da creare) e li setta nel multi-tipo.
  function loadMatriceTipo(tipoSoggettoDettaglioId) {
    return _caricaMatrice(() => fonte.lookupTipiIndirizzoNatura(tipoSoggettoDettaglioId))
  }

  // Scopo: Carica i tipi proponibili per il tipo di ruolo (es. 'FO', 'CL': ruolo da
  //        assegnare) e per il soggetto a cui si assegna (`null` finche' non e'
  //        scelto), e li setta nel multi-tipo.
  function loadMatriceRuolo(tipoRuoloCodice, soggettoId = null) {
    return _caricaMatrice(() => fonte.lookupTipiIndirizzoTipoRuolo(tipoRuoloCodice, soggettoId))
  }

  // Scopo: Il picker del ruolo da assegnare segue il soggetto scelto: a ogni
  //        cambio si rilegge, perche' la natura del soggetto toglie i tipi che
  //        non ammette e decide gli obbligatori (il fornitore privato non ha
  //        sede legale). `soggettoId` e' un getter.
  // ⭐ Si legge SOLO a soggetto scelto, ed e' l'unica lettura del ruolo da
  //    assegnare: nei drawer di creazione la sezione indirizzi compare col
  //    soggetto, e una matrice senza soggetto non andrebbe mai a video. Il
  //    reset all'apertura (che riporta il soggetto a null) non rilegge: una
  //    seconda lettura identica a quella di apertura e' stata tolta il
  //    2026-11-17.
  function seguiSoggettoDelRuolo(tipoRuoloCodice, soggettoId) {
    watch(soggettoId, (id) => { if (id) loadMatriceRuolo(tipoRuoloCodice, id) })
  }

  return {
    form,
    isLibera,
    // Multi-tipo (da composable dedicato)
    tipiStato: multiTipo.tipiStato,
    tipoAttivo: multiTipo.tipoAttivo,
    autoClone: multiTipo.autoClone,
    hasIndirizzi,
    switchTipo: multiTipo.switchTipo,
    setMatrice: multiTipo.setMatrice,
    loadMatriceTipo,
    loadMatriceRuolo,
    seguiSoggettoDelRuolo,
    ruoloGiaPresente,
    toPayloadArray,
    // Lookup
    statiLookup,
    capOptions: base.capOptions,
    loadingCap: base.loadingCap,
    indirizzoWarnings: base.indirizzoWarnings,
    existingDettaglioId: base.existingDettaglioId,
    addressNotFound: base.addressNotFound,
    resetWarnings: base.resetWarnings,
    withSuppressedChecks: base.withSuppressedChecks,
    // Singolo
    canSave,
    validate,
    reset,
    populate,
  }
}
