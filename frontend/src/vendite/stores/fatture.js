// Store Pinia della LISTA fatture — la settima del ciclo attivo.
//
// ⭐ Perché esiste: fino al 2026-08-24 la fattura era l'unico documento del
// ciclo attivo senza la sua lista, e si raggiungeva solo passando da un lotto,
// da un cruscotto o da un collegamento.
//
// ⚠️ SOLA LETTURA, e non è una svista: la fattura si produce dalla pipeline di
// fatturazione, non da un form. Niente `create`/`update`/`delete` — per questo
// non passa da `createCrudStore`, che quel contratto lo pretende.
//
// `userScoped: true` → reset al logout (autoResetPlugin): items e filtri di un
// utente non devono restare al successivo sullo stesso browser
// (memoria feedback_pinia_userscoped).
//
// ⭐ Dal 2026-09-18 la lista e' `useListaStoreCore`, chiamato qui dentro: era
//    su `useListaEmptyStateFetch` + `buildDocListParams`, la convenzione dei
//    documenti scritta a parte — che era la STESSA forma del core con due
//    filtri in piu' aggiunti a mano. Non e' `createListaStore` perche' il
//    collegamento da soggetti/clienti scrive i filtri in blocco: e' logica di
//    dominio che sta bene accanto ai filtri, non in un `extend`.

import { computed, ref } from 'vue'
import { defineStore } from 'pinia'
import { RICORDA_FILTRI, storeDellaScheda } from '../../core/stores/storeDellaScheda'

import { defaultFiltroDataDaString } from '../../core/utils/date'
import { useListaStoreCore } from '../../core/composables/useListaStoreCore'
import { listFatture } from '../api/fatture'

// ⭐ Gli ultimi filtri della pagina (D8) portano con se' il COLLEGAMENTO
//    d'arrivo: chi riapre la pagina chiusa su «le fatture del soggetto X»
//    ritrova quel filtro, e il banner deve tornare con lui. Ricordati i soli
//    filtri, la lista ripartirebbe ristretta al soggetto senza dirlo.
const RICORDA_CON_COLLEGAMENTO = {
  leggi(store) {
    return { filtri: RICORDA_FILTRI.leggi(store), collegamento: store.collegamento }
  },
  scrivi(store, { filtri, collegamento }) {
    RICORDA_FILTRI.scrivi(store, filtri)
    store.collegamento = collegamento ? { ...collegamento } : null
  },
}

// ⭐ UNO STORE PER SCHEDA (2026-12-08, giro 5 di
//    brief-fe-content-tab-piu-schede-stessa-pagina): due schede della pagina
//    hanno due liste coi loro filtri. La vista lo chiama `{ diCasa: true }`
//    (gli ultimi filtri della pagina, D8). ⛔ Fuori da un setup da' errore:
//    v. `storeDellaScheda`.
export const useFattureStore = storeDellaScheda('vendite-fatture', (id) => defineStore(id, () => {
  // Floor temporale standard delle liste documento (oggi-60gg al primo del
  // mese): regola unica di progetto, non ricalcolata qui.
  const defaultDataDa = defaultFiltroDataDaString()

  // Quante testate uscite dal lotto ha nascosto l'ultima pagina letta.
  const usciteNascoste = ref(0)

  // Lista con guardia empty-state standard: `data_da` col default standard
  // conta come filtro attivo (`gateKeys`), quindi la lista si popola al mount.
  // ⚠️ `id_fiscale` e' nei `gateKeys` e non basta il resto: arrivando dal
  //    collegamento il pavimento temporale viene TOLTO (vedi sotto), e senza
  //    questa voce un elenco filtrato per soggetto risulterebbe «senza filtri
  //    attivi» — cioe' non verrebbe caricato affatto.
  const lista = useListaStoreCore({
    fetchPage: listFatture,
    onPayload: (payload) => { usciteNascoste.value = payload.uscite_dal_lotto_count ?? 0 },
    filterDefaults: {
      stato_codice_interno: null,
      billing_account_id: null,
      // ⭐ Identificativo fiscale, confronto ESATTO lato server. E' il criterio
      // con cui arriva il collegamento dalla lista SOGGETTI: un soggetto e' una
      // persona giuridica e puo' avere PIU' billing account, quindi «le sue
      // fatture» si raccolgono per codice fiscale / partita IVA, non per conto.
      id_fiscale: null,
      utility_id: null,
      // ⭐ Il filtro proprio del documento fiscale: separa cio' che incassi
      // (FATTURA) da cio' che restituisci (NOTA_CREDITO).
      natura_doc_codice: null,
      // Le bozze vuote uscite dal lotto dopo un recupero dei numeri: nascoste
      // di norma (`null`), `true` le mostra (D-RF-10).
      uscite_dal_lotto: null,
      data_da: defaultDataDa,
      data_a: null,
    },
    // Acceso allarga la lista: non conta come filtro attivo.
    filtriNeutri: { uscite_dal_lotto: true },
    gateKeys: [
      'stato_codice_interno', 'billing_account_id', 'id_fiscale', 'utility_id',
      'data_da', 'data_a',
    ],
    // Il piu' recente in cima, come le sorelle e come il default del backend;
    // il ripiego del verso segue.
    orderDirDefault: 'desc',
  })
  const { filters, fetchList, hasSearched } = lista

  // Il numero dell'interruttore che le mostra. ⚠️ Zero a lista svuotata senza
  // interrogare il backend (tolti i filtri): il numero di prima descriverebbe
  // una lista che non c'e' piu'.
  const usciteDalLottoCount = computed(() => (hasSearched.value ? usciteNascoste.value : 0))

  // ⭐ IL COLLEGAMENTO D'ARRIVO sta nello STORE, accanto al filtro che porta
  //    (2026-12-08): `{ idFiscale }` oppure `{ billingAccountId, etichetta }`.
  //    Fino al giro 5 era uno stato del componente, e lo store sopravviveva
  //    alla vista: riaperta la pagina, il filtro c'era e il banner no.
  const collegamento = ref(null)
  // Il banner si mostra solo finche' il criterio e' ancora nei filtri: azzerati
  // i filtri, o scelto un altro cliente dalla toolbar, il collegamento non
  // descrive piu' la lista a video.
  const collegamentoAttivo = computed(() => {
    const c = collegamento.value
    if (!c) return null
    const vale = c.idFiscale
      ? filters.value.id_fiscale === c.idFiscale
      : filters.value.billing_account_id === c.billingAccountId
    return vale ? c : null
  })
  // ⛔ «Senza limite di data» il banner lo dice SOLO se e' vero: il
  //    collegamento toglie le date, ma il filtro data resta a video e
  //    l'operatore puo' rimetterlo. Col criterio ancora nei filtri il banner
  //    resta (la lista e' ancora ristretta al soggetto), ma senza la frase
  //    sulle date, che descriverebbe una lista che non c'e' piu'.
  const collegamentoSenzaLimiteData = computed(() => Boolean(collegamentoAttivo.value)
    && filters.value.data_da == null && filters.value.data_a == null)

  // Scopo: arrivo da un COLLEGAMENTO (lista soggetti o clienti) — applica il
  //        criterio e ricarica.
  //
  // ⛔ TOGLIE IL PAVIMENTO TEMPORALE, ed è la parte che conta. La lista nasce
  //    con `data_da` = oggi−60gg al primo del mese (regola di progetto delle
  //    liste documento), ma chi arriva da un cliente chiede «le SUE fatture»,
  //    non «le sue fatture recenti»: con il pavimento attivo un soggetto con
  //    documenti di sei mesi fa riceverebbe «Nessuna fattura» — cioè una
  //    risposta FALSA che non sembra un errore. Il filtro data resta a video e
  //    l'operatore può rimetterlo quando vuole.
  // ⚠️ Azzera anche gli altri criteri: un collegamento che eredita i filtri
  //    lasciati dall'ultima visita mostrerebbe un sottoinsieme senza dirlo.
  function applicaCollegamento({ billingAccountId = null, idFiscale = null, etichetta = null } = {}) {
    collegamento.value = idFiscale
      ? { idFiscale }
      : { billingAccountId, etichetta: etichetta || String(billingAccountId) }
    filters.value.billing_account_id = billingAccountId
    filters.value.id_fiscale = idFiscale
    filters.value.search = ''
    filters.value.stato_codice_interno = null
    filters.value.natura_doc_codice = null
    filters.value.uscite_dal_lotto = null
    filters.value.data_da = null
    filters.value.data_a = null
    filters.value.offset = 0
    return fetchList()
  }

  // Scopo: toglie il criterio di arrivo e rimette il pavimento standard — così
  //        la lista torna quella di sempre, non una lista senza data.
  function rimuoviCollegamento() {
    collegamento.value = null
    filters.value.billing_account_id = null
    filters.value.id_fiscale = null
    filters.value.data_da = defaultDataDa
    filters.value.offset = 0
    return fetchList()
  }

  return {
    // Lista: TUTTO il core, non un sottoinsieme (`fetchSospesa` e
    // `erroreCaricamento` li leggono i BB di pagina con un guard `in store`).
    ...lista,
    usciteDalLottoCount,
    collegamento, collegamentoAttivo, collegamentoSenzaLimiteData,
    applicaCollegamento, rimuoviCollegamento,
  }
}, { userScoped: true }), { ricorda: RICORDA_CON_COLLEGAMENTO })
