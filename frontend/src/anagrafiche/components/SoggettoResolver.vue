<script setup>
// Scopo: Sotto-drawer universale "Cerca o Crea Soggetto".
// Data-driven: chiama config-resolver per tipo ruolo, adatta ricerca.
// Creazione soggetto delegata a SoggettoDrawer (zero duplicazione).
// Riusabile per operatori, clienti, fornitori, qualsiasi ruolo.
import { ref, watch, computed, onUnmounted, nextTick } from 'vue'
import { useI18n } from 'vue-i18n'
import { DRAWER_WIDTH, MANAGE_ICONS, READONLY_MODELS, RICERCA, STATUS_ICONS } from '../../core/constants'
import { termineCorto } from '../../core/utils/listParams'
import { listSoggetti, getConfigResolver, listSoggettoContatti } from '../api/anagrafiche'
import { useFetchVersion } from '../../core/composables/useFetchVersion'
import { useFigliSoggetto } from '../composables/useFigliSoggetto'
import SoggettoDrawer from './SoggettoDrawer.vue'
import AppDrawer from '../../core/components/AppDrawer.vue'
import InputText from 'primevue/inputtext'
import SoggettoMessageBanner from '../../core/components/SoggettoMessageBanner.vue'
import Button from 'primevue/button'
import Message from 'primevue/message'



const { t } = useI18n()
const { bloccato, motivoNascita, aggiornaPermessi } = useFigliSoggetto()

const props = defineProps({
  visible: Boolean,
  tipoRuoloCodice: { type: String, default: '' }
})


const emit = defineEmits(['update:visible', 'soggetto-selezionato', 'soggetto-creato', 'annullato'])

const selectedSoggetto = ref(null)
const configResolver = ref(null)
const configLoading = ref(false)
// La config del ruolo non si e' potuta leggere: si dice, e si riprova.
const configErrore = ref(false)

// Sotto-drawer creazione soggetto (delega a SoggettoDrawer)
const creaDrawerVisible = ref(false)

// Ricerca soggetti — risultati resi come lista INLINE nel drawer (no overlay):
// un AutoComplete flottante dentro un Drawer PrimeVue confligge col focus-trap
// e il pannello si chiude al primo movimento del mouse. La lista inline non si
// chiude mai e resta selezionabile.
const searchQuery = ref('')
// I soggetti come li rende la ricerca: il giudizio sul ruolo lo aggiunge
// `suggestions`, qui sotto.
const trovati = ref([])
const searchLoading = ref(false)
const searched = ref(false)
let debounceTimer = null

// Scopo: la soglia della ricerca. ⭐ E' quella del catalogo della lista che il
//        resolver interroga (`anagrafiche.soggetti`: `listSoggetti` cerca col
//        BB di quella lista), e la config del resolver la porta in
//        `min_search_length` (brief-db-be-fe-ricerca-soglia-per-lista §6 b).
//        Finche' la config non e' arrivata vale il ripiego di progetto.
// ⛔ Mai un numero scritto qui: con una soglia piu' bassa di quella del
//    catalogo il BB ignorerebbe il termine, e la lista inline proporrebbe i
//    primi soggetti NON filtrati come se corrispondessero.
const minSearchLength = computed(() => configResolver.value?.min_search_length ?? RICERCA.MIN_CARATTERI)
// Il termine come lo legge il backend (il BB fa lo stesso `strip`): la soglia
// si misura su questo, non sul testo della casella — « ab» sono tre caratteri
// nella casella e due per il BB.
const termine = computed(() => searchQuery.value.trim())
// «Sto ancora digitando»: la regola comune (`termineCorto`), sulla soglia qui sopra.
const termineValido = computed(
  () => !!termine.value && !termineCorto(termine.value, { minCaratteri: minSearchLength.value }),
)

// Scopo: ricerca debounced su input testo; popola `trovati` per la lista inline.
function onSearchInput() {
  clearTimeout(debounceTimer)
  const query = termine.value
  if (!termineValido.value) {
    trovati.value = []
    searched.value = false
    return
  }
  searchLoading.value = true
  debounceTimer = setTimeout(async () => {
    try {
      const res = await listSoggetti({ search: query, limit: 10 })
      trovati.value = res.data?.data?.results || []
    } catch {
      trovati.value = []
    } finally {
      searchLoading.value = false
      searched.value = true
    }
  }, 300)
}

onUnmounted(() => clearTimeout(debounceTimer))

// Scopo: le nature di DETTAGLIO che il ruolo ammette oggi (il backend le legge
//        dal BB del DB, lo stesso del guard della nascita del ruolo). `null`
//        finche' la config non e' arrivata; un elenco VUOTO vuol dire «nessuna
//        natura ammessa» (il ruolo e' vincolato e oggi non ne ammette), mai
//        «nessun filtro»: il ruolo libero il backend lo rende gia' con ogni
//        natura (R-A-2 di brief-db-accessi-area-clienti, 2026-12-09).
// ⛔ Fino al 2026-12-21 l'elenco vuoto diventava `null`, e «Crea nuovo»
//    proponeva TUTTE le nature per un ruolo che non ne ammette nessuna: il DB
//    rifiutava al salvataggio.
const tipiAmmessiIds = computed(() => {
  const dettagli = configResolver.value?.tipi_soggetto_dettaglio
  return dettagli ? dettagli.map(d => d.id) : null
})
const nessunaNaturaAmmessa = computed(() => tipiAmmessiIds.value?.length === 0)

// Scopo: i soggetti trovati, ciascuno col giudizio sul ruolo: natura di
//        dettaglio non ammessa (non si sceglie) e ruolo gia' presente (avviso).
// ⚠️ «Gia' presente» per chi guarda: il backend rende i soli ruoli che si
//    vedono (il fornitore e il reseller di un'altra azienda no). Fino al
//    2026-12-27 il fornitore di un'altra azienda risultava «gia' registrato».
// ⭐ Calcolato, non scritto all'arrivo della ricerca: se la ricerca torna
//    prima della config, il giudizio si rifa' quando la config arriva. Fino
//    al 2026-12-21 restava quello dato a config assente, cioe' tutti spenti.
// ⛔ Fino al 2026-12-20 si confrontava la natura (PF/PG/ENTE): il reseller
//    ammette la persona fisica ma non il privato, e un privato si poteva
//    scegliere per poi vederlo rifiutato dal DB al salvataggio (D-R-32 di
//    brief-db-reseller §6.6.8).
// ⭐ Il soggetto SENZA natura non riceve nessun ruolo (D-R-36, 2026-12-21), e
//    ha il suo motivo: non e' il tipo a non andare, manca. E' la frase di
//    `E_RUOLO_NATURA_TIPO_DET_NULL`, il rifiuto del guard.
// ⛔ Senza un ruolo (il resolver della pratica) non c'e' niente da giudicare:
//    si sceglie ogni soggetto. Fino al 2026-12-21 li' erano tutti spenti con
//    «Tipo soggetto non ammesso per questo ruolo».
const suggestions = computed(() => {
  const ammessi = new Set(tipiAmmessiIds.value ?? [])
  const ruoloCodice = props.tipoRuoloCodice
  const ruolo = configResolver.value?.tipo_ruolo_descrizione || ruoloCodice
  // ⚠️ Config del ruolo in lettura o non letta: il soggetto non si sceglie, ma
  //    SENZA un motivo sulla sua natura, che nessuno ha giudicato. Fino al
  //    2026-12-21 diceva «Tipo soggetto non ammesso» anche qui.
  const nonGiudicato = !!ruoloCodice && !configResolver.value
  // Il motivo per cui il soggetto non si sceglie, o null.
  const motivoNatura = (s) => {
    if (!ruoloCodice) return null
    if (s.tipo_soggetto_dettaglio_id == null) return t('resolver.natura_mancante', { ruolo })
    if (nonGiudicato) return null
    return ammessi.has(s.tipo_soggetto_dettaglio_id) ? null : t('resolver.natura_blocked')
  }
  return trovati.value.map(s => {
    const ruoloTrovato = (s.ruoli || []).find(r => r.codice === ruoloCodice)
    const motivo = motivoNatura(s)
    return {
      ...s,
      _motivoNatura: motivo,
      _bloccato: nonGiudicato || !!motivo,
      _ruoloDuplicato: !!ruoloTrovato,
      _ruoloDescrizione: ruoloTrovato?.descrizione,
    }
  })
})

// Scopo: perche' «Crea nuovo» e' spento, o niente. Chi non scrive i figli
//        della nascita (D-SO-17), oppure un ruolo che oggi non ammette nessuna
//        natura: il form non avrebbe un tipo da proporre. O la config non si e'
//        letta: il form proporrebbe ogni natura, e il DB rifiuterebbe.
const motivoCrea = computed(() => motivoNascita.value
  || (configErrore.value ? t('resolver.config_non_letta') : undefined)
  || (nessunaNaturaAmmessa.value ? t('resolver.nessuna_natura_ammessa') : undefined))
// Default tipo soggetto (pre-seleziona nel SoggettoDrawer):
// 1) backend risolve via config.parameters DEFAULT_TIPO_SOGGETTO_DETTAGLIO_<RUOLO>
// 2) fallback: primo tipo ammesso (se backend ritorna null)
const tipoDefaultId = computed(() => {
  const dettagli = configResolver.value?.tipi_soggetto_dettaglio
  if (!dettagli || !dettagli.length) return null
  return configResolver.value?.default_tipo_soggetto_dettaglio_id ?? dettagli[0].id
})

// Scopo: legge la config del ruolo, all'apertura e dal «Riprova» dell'avviso.
//        Parte da vuota: quella di un altro ruolo non giudica questo.
// ⚠️ BB `useFetchVersion`: la risposta di un'apertura lasciata non sovrascrive.
const configFv = useFetchVersion()
async function caricaConfig() {
  const mia = configFv.tag()
  configResolver.value = null
  configErrore.value = false
  configLoading.value = !!props.tipoRuoloCodice
  if (!props.tipoRuoloCodice) return
  try {
    const res = await getConfigResolver(props.tipoRuoloCodice)
    if (configFv.isCurrent(mia)) configResolver.value = res.data.data
  } catch {
    if (configFv.isCurrent(mia)) configErrore.value = true
  } finally {
    if (configFv.isCurrent(mia)) configLoading.value = false
  }
}

// Ogni apertura riparte da zero.
// ⚠️ `immediate`: il resolver puo' nascere GIA' aperto. I drawer lo montano solo
//    in creazione (`v-if="!isEdit"`): da una scheda in modifica a «Nuovo» si
//    rimonta con `visible` gia' vero, e senza `immediate` la config non si
//    leggeva: ogni soggetto spento, senza un motivo (fino al 2026-12-27).
watch(() => props.visible, (val) => {
  if (!val) return
  // «Crea nuovo» dipende dai livelli sui figli: si rileggono (D-SO-17).
  aggiornaPermessi()
  selectedSoggetto.value = null
  searchQuery.value = ''
  trovati.value = []
  searched.value = false

  caricaConfig()
}, { immediate: true })

// Scopo: selezione di una riga della lista inline. Natura bloccata = non
// selezionabile; ruolo duplicato = solo avviso (lo stesso soggetto puo' avere
// piu' istanze dello stesso ruolo).
function onPick(s) {
  if (!s || s._bloccato) return
  selectedSoggetto.value = s
}

async function confermaSelezionato() {
  if (!selectedSoggetto.value) return
  const s = selectedSoggetto.value
  // Cerca email dai contatti del soggetto (best-effort, non blocca). Coi
  // contatti BLOCCATI non si chiedono: l'email resta da scrivere.
  let email = null
  if (!bloccato(READONLY_MODELS.CONTATTO)) {
    try {
      const res = await listSoggettoContatti(s.id)
      const contatti = res.data?.data?.results || []
      const conEmail = contatti.find(c => c.email)
      if (conEmail) email = conEmail.email
    } catch { /* ignora — email resta null */ }
  }
  emit('soggetto-selezionato', {
    id: s.id,
    ragione_sociale: s.ragione_sociale_completa,
    cognome: s.cognome || null,
    nome: s.nome || null,
    cf: s.codice_fiscale,
    piva: s.partita_iva,
    email,
    ruoli: s.ruoli || [],
    tipo_soggetto_dettaglio_id: s.tipo_soggetto_dettaglio_id || null,
    // Chi crea un ruolo su un soggetto da verificare si vede proporre la
    // verifica (punto 7): il segno viaggia con la scelta.
    da_verificare: !!s.da_verificare
  })
  emit('update:visible', false)
}

function passaACreazione() {
  creaDrawerVisible.value = true
}

// Callback da SoggettoDrawer: soggetto creato con successo
// nextTick per dare tempo a PrimeVue di chiudere il sotto-drawer prima del resolver
async function onSoggettoCreatoDaDrawer(data) {
  creaDrawerVisible.value = false
  await nextTick()
  emit('soggetto-creato', data)
  emit('update:visible', false)
}

</script>

<template>
  <!-- Il chrome e' di AppDrawer dal 2026-10-03
       (work-done/analisi-fe-chrome-drawer.md). -->
  <!-- Footer «Chiudi» dal 2026-10-03 (AppDrawer): prima si usciva solo dalla
       X. L'uscita emette `annullato`, che il padre gia' ascoltava. -->
  <AppDrawer
    :visible="props.visible"
    :title="t('anagrafiche.soggetti.soggetto')"
    :icon="MANAGE_ICONS.RICERCA"
    :action="t('resolver.action_search')"
    :width="DRAWER_WIDTH.COMPLEX"
    :proteggi-corpo="false"
    footer="chiudi"
    @update:visible="(v) => emit('update:visible', v)"
    @cancel="emit('annullato')"
  >
    <!-- Senza la config non si sa quali tipi il ruolo ammette: niente si sceglie
         e niente si crea, finche' non la si rilegge. -->
    <Message v-if="configErrore" severity="warn" :closable="false">
      <div>{{ t('resolver.config_non_letta') }}</div>
      <Button :label="t('common.retry')" :icon="MANAGE_ICONS.RELOAD"
        size="small" class="mt-025" @click="caricaConfig" />
    </Message>

    <div class="form-field">
      <label>{{ t('resolver.search_label') }}</label>
      <span class="p-input-icon-right resolver-search">
        <InputText
          v-model="searchQuery"
          :placeholder="t('resolver.search_placeholder', minSearchLength, { n: minSearchLength })"
          autofocus
          @input="onSearchInput"
        />
        <i v-if="searchLoading || configLoading" class="resolver-search-icon" :class="STATUS_ICONS.CARICAMENTO" />
      </span>

      <!-- Risultati INLINE: nessun overlay, l'elenco resta aperto e selezionabile -->
      <ul v-if="suggestions.length" class="resolver-results" role="listbox">
        <li
          v-for="option in suggestions"
          :key="option.id"
          class="resolver-suggestion"
          :class="{
            'resolver-blocked': option._bloccato,
            'resolver-picked': selectedSoggetto && selectedSoggetto.id === option.id
          }"
          role="option"
          :aria-selected="selectedSoggetto && selectedSoggetto.id === option.id"
          @click="onPick(option)"
        >
          <div class="resolver-suggestion-name">
            <strong>{{ option.ragione_sociale_completa }}</strong>
            <span class="resolver-suggestion-tipo">{{ option.tipo_descrizione }}</span>
            <!-- Nato da un'iscrizione, non ancora verificato (punto 7 di
                 brief-db-accessi-area-clienti). -->
            <span v-if="option.da_verificare" class="app-lookup-badge">
              {{ t('anagrafiche.soggetti.da_verificare') }}
            </span>
          </div>
          <div class="resolver-suggestion-detail">
            <span v-if="option.codice_fiscale">CF: {{ option.codice_fiscale }}</span>
            <span v-if="option.partita_iva" class="ml-05">P.IVA: {{ option.partita_iva }}</span>
          </div>
          <div v-if="option._ruoloDuplicato" class="resolver-warning">
            <i :class="STATUS_ICONS.ERRORE" />
            {{ t('resolver.already_role', { ruolo: option._ruoloDescrizione || tipoRuoloCodice }) }}
          </div>
          <div v-else-if="option._motivoNatura" class="resolver-warning">
            <i :class="STATUS_ICONS.ESCLUSO" />
            {{ option._motivoNatura }}
          </div>
        </li>
      </ul>
      <small
        v-else-if="searched && !searchLoading && termineValido"
        class="resolver-empty"
      >
        {{ t('resolver.no_results') }}
      </small>
    </div>

    <!-- Soggetto selezionato -->
    <div v-if="selectedSoggetto" >
      <SoggettoMessageBanner
        :ragione-sociale="selectedSoggetto.ragione_sociale_completa"
        :id-fiscale="selectedSoggetto.codice_fiscale || selectedSoggetto.partita_iva"
      />
      <div>
        <Button :label="t('resolver.confirm_selection')" :icon="MANAGE_ICONS.CONFIRM"
          @click="confermaSelezionato" />
      </div>
    </div>

    <!-- Link per creazione nuovo -->
    <!-- ⛔ La nascita del soggetto scrive contatto e indirizzi: senza permesso
         su di loro «Crea nuovo» e' spento, col motivo (D-SO-17); cosi' per un
         ruolo che oggi non ammette nessuna natura. Il tooltip sta
         sull'involucro: un pulsante spento non riceve il passaggio del mouse. -->
    <div class="resolver-create-link">
      <span v-tooltip.bottom="motivoCrea" class="app-action-tooltip-wrap">
        <Button :label="t('resolver.create_new')" :icon="MANAGE_ICONS.ADD"
          :disabled="!!motivoCrea || configLoading" :loading="configLoading" text severity="primary" @click="passaACreazione" />
      </span>
    </div>

    <!-- Sotto-drawer: SoggettoDrawer standard (zero duplicazione) -->
    <SoggettoDrawer
      :visible="creaDrawerVisible"
      mode="create"
      :tipo-default-id="tipoDefaultId"
      :tipi-ammessi-ids="tipiAmmessiIds"
      @update:visible="v => creaDrawerVisible = v"
      @saved-with-data="onSoggettoCreatoDaDrawer"
    />
  </AppDrawer>
</template>

<style scoped>
/* Campo ricerca: input full-width con spinner a destra */
.resolver-search {
  position: relative;
  display: block;
}
.resolver-search-icon {
  position: absolute;
  right: 0.75rem;
  top: 50%;
  transform: translateY(-50%);
  color: var(--app-text-muted);
}

/* Lista risultati inline (sostituisce l'overlay AutoComplete) */
.resolver-results {
  list-style: none;
  margin: 0.5rem 0 0;
  padding: 0;
  max-height: 320px;
  overflow-y: auto;
  border: 1px solid var(--app-drawer-section-border);
  border-radius: 6px;
}

.resolver-suggestion {
  padding: 0.5rem 0.75rem;
  cursor: pointer;
  border-bottom: 1px solid var(--app-drawer-section-border);
}
.resolver-suggestion:last-child {
  border-bottom: none;
}
.resolver-suggestion:hover {
  background: var(--app-card-hover-bg);
}
.resolver-picked {
  background: var(--app-card-hover-bg);
  box-shadow: inset 3px 0 0 0 var(--app-accent-color);
}
.resolver-empty {
  display: block;
  margin-top: 0.5rem;
  color: var(--app-text-muted);
}

.resolver-suggestion-name {
  display: flex;
  align-items: center;
  gap: 0.5rem;
}

.resolver-suggestion-tipo {
  font-size: var(--app-font-size-sm);
  color: var(--app-text-muted);
}

.resolver-suggestion-detail {
  font-size: var(--app-font-size-sm);
  color: var(--app-text-muted);
  margin-top: 0.15rem;
}

.resolver-blocked {
  opacity: 0.5;
  cursor: not-allowed;
}
.resolver-blocked:hover {
  background: transparent;
}

.resolver-warning {
  font-size: var(--app-font-size-sm);
  color: var(--app-warning-color);
  margin-top: 0.2rem;
}

.resolver-warning i {
  margin-right: 0.25rem;
}

.resolver-create-link {
  border-top: 1px solid var(--app-border-color);
  padding-top: 1rem;
}
</style>
