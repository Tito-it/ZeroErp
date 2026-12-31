<script setup>
// Scopo: La pagina delle pratiche: la lista e, a lato, la pratica scelta in un
//        posto solo — stato, che cosa fare adesso, percorso, dati, note,
//        allegati (brief-fe-pratica-revisione-visualizzazione, proposta B, Tid
//        2026-12-30). Quando il riquadro non basta per tutte e due, la pratica
//        prende il posto della lista e la croce riporta alla lista.
//        La coda di lavoro («Le mie attivita'») vive nella home (PraticheHome).
// Riusa: PraticheSearchTable, PraticaScheda, PraticaPercorso; PraticaDrawer per
//        la creazione, FlussoDrawer per rileggere un passo.
import { ref, shallowRef, computed, watch, nextTick, markRaw } from 'vue'
import { useI18n } from 'vue-i18n'
import Button from 'primevue/button'
import { useDrawerState } from '../../core/composables/useDrawerState'
import { useFetchVersion } from '../../core/composables/useFetchVersion'
import { unisciFotografie } from '../../core/composables/useDrawerFormPreserve'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useNotify } from '../../core/composables/useNotify'
import { useReadonlyMode } from '../../core/composables/useReadonlyMode'
import { useTabEvents } from '../../core/composables/useTabEvents'
import { useIngressoDaQuery } from '../../core/composables/useIngressoDaQuery'
import { FORME_ID, idNellaForma } from '../../core/utils/idNellaForma'
import { provideTechnicalMode } from '../../core/composables/useTechnicalMode'
import {
  MANAGE_ICONS, READONLY_DOMAINS, READONLY_MODELS, STATI_PRATICA_TERMINALI, STATO_FLUSSO, STATUS_ICONS,
  TAB_ENTITIES,
} from '../../core/constants'
import { usePraticheStore } from '../stores/pratiche'
import PraticheSearchTable from '../components/PraticheSearchTable.vue'
import PraticaScheda from '../components/PraticaScheda.vue'
import PraticaPercorso from '../components/PraticaPercorso.vue'
import PraticaDrawer from '../components/PraticaDrawer.vue'
import FlussoDrawer from '../components/FlussoDrawer.vue'
import { getUiActivity } from '../uiActivityRegistry'
import { getFlusso, getPraticaDiFlusso, createFlusso, cambiaStatoFlusso } from '../api/pratiche-api'

const { t } = useI18n()
const store = usePraticheStore({ diCasa: true })
const drawer = useDrawerState()

// La scheda della pratica e il suo lavoro: hanno i loro form. Nella pagina non
// c'e' il velo di un drawer, quindi la domanda sulle modifiche non salvate la fa
// chi cambia pratica o la chiude.
const scheda = ref(null)
const lavoro = ref(null)
const uscita = unisciFotografie(() => scheda.value, () => lavoro.value)

// Il flusso da cui si arriva (coda di lavoro della home, agenda), evidenziato
// nel percorso.
const selectedFlussoId = ref(null)

// Scopo: seleziona la pratica e assicura che sia letta.
// ⚠️ I due rami NON sono equivalenti: cambiare `selectedPraticaId` fa partire un
// watch che la legge, ma a PARITA' di pratica quel watch non scatta e la lettura
// va chiesta a mano. La usa chiunque scelga una pratica: i due link d'arrivo, il
// clic sulla riga e la pratica appena creata.
function selezionaPratica(praticaId, flussoId = null) {
  if (store.selectedPraticaId === praticaId) {
    selectedFlussoId.value = flussoId
    leggiPratica(praticaId)
    return
  }
  uscita.chiudiConConferma(() => {
    selectedFlussoId.value = flussoId
    store.selectedPraticaId = praticaId
  })
}
function chiudiPratica() {
  uscita.chiudiConConferma(() => { store.selectedPraticaId = null })
}

const { execute } = useApiHandler()
const { emitDataChanged } = useTabEvents()

// Scopo: un gesto su uno step cambia la pratica selezionata (scadenza, stato,
//        chi l'ha in carico). L'annuncio fa rileggere la lista
//        (`PraticheSearchTable`, senza resettare la pagina) e l'agenda.
function annunciaPraticaCambiata() {
  emitDataChanged(TAB_ENTITIES.PRATICA, store.selectedPraticaId)
}
const notify = useNotify()
// Permessi: area `pratiche` + oggetto `pratica` (brief-db-be-fe-catalogo-
// oggetti-permessi §3.3); la lista gestisce il BLOCCATO col suo pannello.
useReadonlyMode(READONLY_DOMAINS.PRATICHE, READONLY_MODELS.PRATICA)

// Modalita' tecnica (solo super admin): il flag sta qui, e lo leggono il percorso
// (che ha l'interruttore) e il lavoro del passo, anche nel suo drawer.
provideTechnicalMode(ref(false))

// --- La pratica scelta: dettaglio e percorso, letti insieme ---
const pratica = shallowRef(null)
const percorso = ref([])
const praticaLoading = ref(false)

// Scopo: legge la pratica. Una risposta superata da una richiesta piu' recente
//        si scarta: mostrerebbe i passi di un'altra pratica.
const versionePratica = useFetchVersion()
async function leggiPratica(praticaId) {
  const versione = versionePratica.tag()
  if (!praticaId) {
    praticaLoading.value = false
    return
  }
  praticaLoading.value = true
  const [dettaglio, passi] = await Promise.all([
    execute(() => store.fetchDetail(praticaId)),
    execute(() => store.loadPercorso(praticaId)),
  ])
  if (!versionePratica.isCurrent(versione)) return
  praticaLoading.value = false
  if (dettaglio !== null) pratica.value = dettaglio
  // Mai letta e illeggibile (tolta, fuori perimetro): non c'e' niente da
  // mostrare. Gia' a video, resta com'era.
  else if (!pratica.value) store.selectedPraticaId = null
  if (passi !== null) percorso.value = passi
}

// --- I link d'arrivo ---
// La home (PraticheHome) non esegue azioni di business: apre la dashboard in
// uno stato preimpostato.
// - `tipo_prestazione_id` → la lente sul tipo; `0` la azzera («Tutte le
//   pratiche»).
// - `pratica_id` (+ `flusso_id`) → la pratica selezionata col suo percorso,
//   e il flusso d'origine evidenziato (la coda di lavoro della home).
// - il solo `flusso_id` → la pratica si chiede al backend: e' il BERSAGLIO di
//   un errore (`FLUSSO:<id>`, `core/bersagli.js`), che ha in mano il solo
//   flusso. Prima di 2026-08-24 un `?flusso_id=` da solo non faceva niente.
// ⭐ `useIngressoDaQuery` (2026-12-08, D15 di brief-fe-content-tab-piu-schede-
//    stessa-pagina, giro 5 gruppo 4): guard sulla rotta, `watch` e
//    `onActivated`, una `replace` per tutti i parametri, e il link lo consuma
//    solo la scheda attiva. Prima era una copia a mano in `onActivated`, e
//    `tipo_prestazione_id` e `pratica_id` restavano nell'URL.

// Scopo: la lente sul tipo portata dal link: l'id, `null` («tutte»: il valore
//        0), o `undefined` se il valore non e' leggibile (non si tocca niente).
function tipoArrivato(grezzo) {
  if (grezzo === '0' || grezzo === 0) return null
  return idNellaForma(grezzo, FORME_ID.INTERO) ?? undefined
}

// Scopo: applica la lente sul tipo. `ricarica` quando la lista puo' essere gia'
//        caricata: la SearchTable in cache non ricarica da sola.
function applicaTipo(tipo, { ricarica }) {
  if (tipo === undefined || store.filters.tipo_prestazione_id === tipo) return
  store.filters.tipo_prestazione_id = tipo
  store.filters.offset = 0
  if (ricarica) store.fetchList()
}

// Scopo: rilegge la pratica a video (D18): e' lo stato di una
//        pratica che altri fanno avanzare.
function rileggiPratica() {
  if (store.selectedPraticaId) return leggiPratica(store.selectedPraticaId)
}

// Scopo: il link apre una pratica? Se no, il percorso a video lo rilegge chi
//        lo applica: un link che arriva salta `alRientro`.
function apreUnaPratica(arrivati) {
  return Boolean(idNellaForma(arrivati.pratica_id, FORME_ID.INTERO)
    || idNellaForma(arrivati.flusso_id, FORME_ID.INTERO))
}

// Scopo: la pratica portata dal link, col flusso d'origine evidenziato.
function apriPraticaArrivata(grezzo, arrivati) {
  const praticaId = idNellaForma(grezzo, FORME_ID.INTERO)
  if (!praticaId) return
  selezionaPratica(praticaId, idNellaForma(arrivati.flusso_id, FORME_ID.INTERO))
}

// Scopo: il solo `flusso_id`: si chiede al backend dove vive il flusso.
// ⚠️ Con una `pratica_id` leggibile accanto, il flusso e' solo quello da
//    evidenziare, e lo applica `apriPraticaArrivata`.
// ⚠️ `silent`: se il flusso non esiste o la RLS lo nasconde, l'operatore resta
//    dov'e' senza un toast che parla di un id che non ha mai visto. E' il
//    degrado dichiarato del bersaglio — un'offerta, non una promessa.
async function apriFlussoArrivato(grezzo, arrivati) {
  if (idNellaForma(arrivati.pratica_id, FORME_ID.INTERO)) return
  const flussoId = idNellaForma(grezzo, FORME_ID.INTERO)
  if (!flussoId) return
  const res = await execute(() => getPraticaDiFlusso(flussoId), { silent: true })
  if (!res?.pratica_id) {
    // Resta la pratica a video: il rientro e' comunque un rientro.
    rileggiPratica()
    return
  }
  selezionaPratica(res.pratica_id, flussoId)
}

const { arrivatiAlMontaggio } = useIngressoDaQuery({
  nomeRotta: 'pratiche-gestione',
  gestori: {
    tipo_prestazione_id: (grezzo, arrivati) => {
      applicaTipo(tipoArrivato(grezzo), { ricarica: true })
      // La lente della home non apre una pratica: il percorso a video si
      // rilegge qui, perche' con il link `alRientro` non gira.
      if (!apreUnaPratica(arrivati)) rileggiPratica()
    },
    pratica_id: apriPraticaArrivata,
    flusso_id: apriFlussoArrivato,
  },
  // ⭐ Il percorso si rilegge a ogni rientro (D18). Prima succedeva solo se la
  //    pratica era arrivata dal link, perche' `pratica_id` restava nell'URL; e
  //    al rimontaggio (`onMounted`). Un link che arriva lo carica lui: la
  //    pratica che apre, oppure quella a video (la lente, un flusso che il
  //    backend non trova).
  alRientro: rileggiPratica,
})

// ⭐ La lente del link prima del primo caricamento: la SearchTable figlia
//    carica nel suo `onMounted`, prima dei gestori. Applicata qui, la lista
//    carica una volta e gia' filtrata; il gestore poi trova il valore uguale e
//    non ricarica (`arrivatiAlMontaggio`, regola del 2 con Fatture).
applicaTipo(tipoArrivato(arrivatiAlMontaggio.tipo_prestazione_id), { ricarica: false })

// Pratica in stato terminale (CHIUSA/ANNULLATA): sola lettura. La scheda lo sa
// da se'; serve al drawer del passo, che ne sta fuori.
const praticaTerminale = computed(
  () => STATI_PRATICA_TERMINALI.includes(pratica.value?.stato_codice_interno),
)

// --- FlussoDrawer ---
const flussoDrawerVisible = ref(false)
const flussoSelezionato = ref(null)

// Azione sul percorso in corso: blocca i click (anti doppia creazione).
const percorsoBusy = ref(false)

// Rilegge un passo che non si sta lavorando (per id → carica il dettaglio).
async function onOpenFlussoById(flussoId) {
  percorsoBusy.value = true
  try {
    const res = await execute(() => getFlusso(store.selectedPraticaId, flussoId))
    if (res !== null) {
      flussoSelezionato.value = res
      flussoDrawerVisible.value = true
    }
  } finally {
    percorsoBusy.value = false
  }
}

// L'emittente della pratica selezionata, in query sulla creazione di un flusso
// (vedi `createFlusso`).
function emittenteDellaPratica() {
  const id = pratica.value?.emittente_fiscale_id
  return id ? { emittente_fiscale_id: id } : {}
}

// Scopo: inizia un passo. Riletto il percorso, il passo si lavora sul posto. Il
//        guard prerequisiti DB (esito-aware, BEFORE INSERT) rifiuta con errore
//        parlante se non e' abilitato.
async function onCreateFlusso(templateFlussoId) {
  percorsoBusy.value = true
  try {
    const res = await execute(
      () => createFlusso(
        store.selectedPraticaId, { template_flusso_id: templateFlussoId }, emittenteDellaPratica(),
      ),
      { successMessage: t('pratiche.flusso_creato') }
    )
    if (res !== null) {
      annunciaPraticaCambiata()
      await rileggiPratica()
    }
  } finally {
    percorsoBusy.value = false
  }
}

// Scopo: un passo o la pratica sono cambiati. Il completamento di un passo puo'
//        aver chiuso la pratica (trgfn_flussi_autochiusura_pratica): si rilegge
//        tutto, e la lista lo sa dall'annuncio.
async function onPassoCambiato() {
  await rileggiPratica()
  annunciaPraticaCambiata()
}

async function onFlussoSaved() {
  flussoDrawerVisible.value = false
  await onPassoCambiato()
}

// --- Attività UI di dominio aperte da un flusso (data-driven, registry) ---
// L'azione "apri documento" sul flusso (azione_ui_key) è risolta dal registry
// Registro delle attivita' UI (uiActivityRegistry, iscritto dai domini): nessun drawer hardcoded qui. Il componente è dinamico,
// le props e il gancio post-save arrivano dalla voce di registry.
const activityVisible = ref(false)
const activityComponent = shallowRef(null)
const activityProps = ref({})
const activityEntry = ref(null)
const activityCtx = ref(null)
// Flag anti-richiamo: l'aggancio ROOT documento↔pratica va fatto una volta
// (l'auto-save bozza emette `saved` più volte). L'aggancio BE è comunque idempotente.
const activityLinked = ref(false)

// Apertura da FlussoDrawer: risolve l'attività dal registry e apre il drawer.
// Carica il componente (lazy) PRIMA di montarlo, poi attiva `visible` al tick
// successivo: il drawer monta con visible=false e il suo watch(visible) — che
// NON è immediate — scatta sulla transizione false→true (resetForm/pre-fill).
// Aggancio per-flusso: il documento si lega al flusso d'origine, che quindi DEVE
// esistere ed essere IN_CORSO quando si apre. Garantiamo l'invariante: crea il
// flusso se lo step non e' istanziato, lo avvia se DA_ESEGUIRE. Ritorna il
// flusso_id effettivo, o null se l'utente/guard interrompe (non si apre).
async function ensureFlussoInCorso(payload) {
  let flussoId = payload.flussoId
  if (!flussoId) {
    const created = await execute(
      () => createFlusso(
        store.selectedPraticaId, { template_flusso_id: payload.templateFlussoId }, emittenteDellaPratica(),
      ),
      { successMessage: t('pratiche.flusso_creato') }
    )
    if (created === null) return null
    annunciaPraticaCambiata()
    flussoId = created.flusso_id
  }
  // Stato AUTOREVOLE dal BE, non da payload: il percorso puo' essere stantio (il
  // flusso e' avanzato in un'altra sessione) e un flusso appena creato potrebbe
  // non essere DA_ESEGUIRE se il template lo avvia da se'. Avviamo solo se lo
  // stato reale e' DA_ESEGUIRE: IN_CORSO si usa com'e'; COMPLETATO/ANNULLATO
  // riapre in sola lettura il documento gia' agganciato (niente avvio, niente
  // transizione invalida che abortirebbe l'apertura).
  const flusso = await execute(() => getFlusso(store.selectedPraticaId, flussoId))
  if (flusso === null) return null
  if (flusso.stato_codice_interno === STATO_FLUSSO.DA_ESEGUIRE) {
    const avviato = await execute(
      () => cambiaStatoFlusso(store.selectedPraticaId, flussoId, { nuovo_stato: STATO_FLUSSO.IN_CORSO }),
    )
    if (avviato === null) return null
    annunciaPraticaCambiata()
  }
  return flussoId
}

async function onOpenAttivita(payload) {
  const entry = getUiActivity(payload?.key)
  if (!entry) return
  if (percorsoBusy.value) return
  percorsoBusy.value = true
  try {
    const mod = await entry.loadComponent()
    // Garantiamo il flusso d'origine IN_CORSO prima di aprire il documento.
    const flussoId = await ensureFlussoInCorso(payload)
    if (flussoId == null) return
    const ctx = { ...payload, flussoId }
    // Riapertura: se QUESTO flusso ha gia' un documento ROOT, lo apriamo in EDIT
    // invece di crearne uno nuovo (il lucchetto unico per-flusso a DB impedisce
    // comunque il doppione). Resolver opzionale e best-effort.
    const existingId = entry.resolveExisting ? await entry.resolveExisting(ctx) : null
    // Step a valle (es. SMISTAMENTO): il documento DEVE gia' esistere. Niente
    // fallback in create (eviterebbe un documento orfano): errore parlante e stop.
    if (entry.requiresExisting && existingId == null) {
      notify.error(t('pratiche.attivita_documento_mancante'))
      return
    }
    activityEntry.value = entry
    activityCtx.value = ctx
    activityProps.value = entry.buildProps(ctx, existingId)
    // Documento gia' agganciato → niente re-aggancio (onSaved e' comunque
    // idempotente, ma cosi' evitiamo il toast "collegato" a ogni salvataggio).
    activityLinked.value = existingId != null
    activityComponent.value = markRaw(mod.default)
    activityVisible.value = false
    await nextTick()
    activityVisible.value = true
  } finally {
    percorsoBusy.value = false
  }
  // Il percorso riflette il flusso ora avviato/creato.
  rileggiPratica()
}

// Salvataggio del documento: gancio post-save del registry (es. collega ROOT),
// una sola volta, poi rinfresca il percorso (riflette M2/handler a valle).
async function onActivitySaved(result) {
  const entry = activityEntry.value
  // Id robusto: l'evento 'saved' del drawer ha forme diverse (update/emissione/
  // create) → il registry sa estrarlo (savedId). Senza, il collegamento saltava
  // sul ramo update (result.id assente → solo preventivo_id).
  const savedId = entry?.savedId ? entry.savedId(result) : result?.id
  if (entry?.onSaved && savedId && !activityLinked.value) {
    const ok = await execute(
      () => entry.onSaved(savedId, activityCtx.value),
      { successMessage: t(entry.linkedMessage || 'pratiche.preventivo_collegato') }
    )
    if (ok !== null) activityLinked.value = true
  }
  await onPassoCambiato()
  // Salvataggio/emissione concludono l'interazione col documento → chiudi il
  // drawer attivita' (mirror dello standalone, dove il parent chiude su @saved).
  // Riapribile dall'affordance del percorso (riprende il ROOT agganciato).
  activityVisible.value = false
}

// --- Creazione ---
// ⭐ La pratica appena creata diventa quella selezionata: con quella di prima
//    ancora a video, il passo si creava sulla pratica sbagliata.
async function onCreata(creata) {
  drawer.close()
  store.filters.offset = 0
  if (store.hasSearched) await store.fetchList()
  if (creata?.id) selezionaPratica(creata.id)
}

// Copre anche il cambio da altri componenti.
watch(() => store.selectedPraticaId, (id, oldId) => {
  if (id === oldId) return
  // La pratica di prima non resta a video se la lettura nuova fallisce.
  pratica.value = null
  percorso.value = []
  leggiPratica(id)
})
</script>

<template>
  <div class="app-page pratiche-dashboard">
    <main class="dashboard-main" :class="{ 'con-pratica': store.selectedPraticaId }">
      <div class="dashboard-lista">
        <PraticheSearchTable
          :pratica-aperta="store.selectedPraticaId"
          @new="drawer.openCreate"
          @row-click="(riga) => selezionaPratica(riga.id)"
        />
      </div>

      <section
        v-if="store.selectedPraticaId"
        class="dashboard-pratica app-drawer-content app-riquadro"
        :aria-label="t('pratiche.pratica')"
      >
        <PraticaScheda
          v-if="pratica"
          ref="scheda"
          :pratica="pratica"
          con-salva
          @ricarica="rileggiPratica"
        >
          <template #uscita>
            <Button
              v-tooltip.bottom="t('pratiche.chiudi_pratica')"
              :aria-label="t('pratiche.chiudi_pratica')"
              :icon="MANAGE_ICONS.CANCEL"
              severity="secondary"
              text
              rounded
              data-test="chiudi-pratica"
              @click="chiudiPratica"
            />
          </template>
          <template #lavoro>
            <PraticaPercorso
              ref="lavoro"
              :percorso="percorso"
              :loading="praticaLoading"
              :pratica="pratica"
              :busy="percorsoBusy"
              :selected-flusso-id="selectedFlussoId"
              @cambiata="onPassoCambiato"
              @open-flusso="onOpenFlussoById"
              @create-flusso="onCreateFlusso"
              @open-attivita="onOpenAttivita"
            />
          </template>
        </PraticaScheda>
        <div v-else class="app-loading">
          <i :class="STATUS_ICONS.CARICAMENTO" />
        </div>
      </section>
    </main>

    <!-- Creazione. Preset B6: col filtro tipo attivo la pratica nuova parte gia'
         su quel tipo (default visibile e modificabile, non un lock). -->
    <PraticaDrawer
      :visible="drawer.state.visible"
      @update:visible="v => drawer.state.visible = v"
      :mode="drawer.state.mode"
      :pratica-id="drawer.state.itemId"
      :preset-tipo-prestazione-id="store.filters.tipo_prestazione_id"
      @saved="onCreata"
      @cancelled="drawer.close"
    />

    <!-- Un passo che non si sta lavorando: si rilegge qui. -->
    <FlussoDrawer
      :visible="flussoDrawerVisible"
      @update:visible="v => flussoDrawerVisible = v"
      :flusso="flussoSelezionato"
      :pratica-id="store.selectedPraticaId"
      :readonly="praticaTerminale"
      @saved="onFlussoSaved"
      @open-attivita="onOpenAttivita"
    />

    <!-- Drawer documento collegato (data-driven): componente risolto dal registry
         registro delle attivita' UI in base all'azione_ui_key del flusso. Per il
         preventivo, praticaId+praticaContext (da buildProps) nascondono l'azione
         accetta e pre-compilano/bloccano cliente+istanza; l'accettazione passa
         dal flusso M2. -->
    <component
      :is="activityComponent"
      v-if="activityComponent"
      v-bind="activityProps"
      :visible="activityVisible"
      @update:visible="v => activityVisible = v"
      @saved="onActivitySaved"
    />

  </div>
</template>

<style scoped>
/* Il riquadro della pagina: menu e agenda lo stringono, e lista e pratica si
   dispongono su di lui, non sulla finestra. */
.pratiche-dashboard {
  container: pratiche / inline-size;
}

.dashboard-main {
  flex: 1;
  min-height: 0;
  display: grid;
  grid-template: minmax(0, 1fr) / minmax(0, 1fr);
  gap: 1rem;
}
.dashboard-main.con-pratica {
  /* La lista un po' piu' larga: ha le colonne, la pratica va a capo. */
  grid-template-columns: minmax(0, 11fr) minmax(0, 9fr);
}

/* ⚠️ Colonna flex: `.app-tab-content` (la radice della lista) prende l'altezza
   dal `flex: 1`. In un blocco sarebbe alta quanto le righe, e quelle in fondo
   sparirebbero senza barra di scorrimento. */
.dashboard-lista {
  display: flex;
  flex-direction: column;
  min-width: 0;
  min-height: 0;
  overflow: hidden;
}

.dashboard-pratica {
  min-width: 0;
  min-height: 0;
  padding: 1rem;
  overflow-y: auto;
  border: 1px solid var(--app-border-color);
  border-radius: var(--app-border-radius);
  background: var(--app-surface-bg);
}

/* Sotto, la pratica avrebbe meno di 28rem: prende il posto della lista, e la
   croce riporta indietro. ⚠️ Il numero e' scritto qui perche' una
   `@container` non accetta `var()`. */
@container pratiche (max-width: 62rem) {
  .dashboard-main.con-pratica {
    grid-template-columns: minmax(0, 1fr);
  }
  .dashboard-main.con-pratica .dashboard-lista {
    display: none;
  }
}
</style>
