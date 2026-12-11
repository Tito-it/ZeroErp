<script setup>
// Scopo: badge compatti con conteggio indirizzi/contatti/conti bancari.
// Click su un badge apre il drawer corrispondente.
// Riutilizzabile per qualsiasi ruolo (cliente, fornitore, ecc.) e per soggetto.
//
// Context:
//   soggetto-ruolo-id valorizzato → context 'ruolo' (cascata ruolo + soggetto)
//   soggetto-id valorizzato (senza ruolo) → context 'soggetto' (lista piatta)
//   preview=true → drawer in sola lettura (creazione)
import { ref, computed, watch, provide, inject } from 'vue'
import { useI18n } from 'vue-i18n'
import { READONLY_KEY } from '../../core/composables/useReadonlyMode'
import { MANAGE_ICONS, READONLY_MODELS } from '../../core/constants'
import { useFigliSoggetto } from '../composables/useFigliSoggetto'
import {
  listRuoloContatti, listRuoloIndirizzi, listRuoloContiBancari,
  listSoggettoContatti, listSoggettoIndirizzi, listSoggettoContiBancari
} from '../api/anagrafiche'
import ContattiSoggettoDrawer from './ContattiSoggettoDrawer.vue'
import IndirizziSoggettoDrawer from './IndirizziSoggettoDrawer.vue'
import ContiBancariDrawer from './ContiBancariDrawer.vue'
import PuntoEstensione from '../../core/components/PuntoEstensione.vue'
import { PUNTI_ESTENSIONE, precaricaPunto } from '../../core/estensioni'
import Button from 'primevue/button'

const { t } = useI18n()
const { bloccato, motivoBlocco } = useFigliSoggetto()

// Readonly per i sub-drawer aperti dai badge: OR fra parent (split o
// LETTURA area/oggetto, propagato da useReadonlyMode) e preview di
// creazione. Non sovrascrivere il parent: vedi useReadonlyMode.
const parentReadonly = inject(READONLY_KEY, ref(false))
provide(READONLY_KEY, computed(() => parentReadonly.value || props.preview))

const props = defineProps({
  soggettoRuoloId: { type: Number, default: null },
  soggettoId: { type: String, default: null },
  istanzaUtilityId: { type: Number, default: null },
  preview: { type: Boolean, default: false },
  // L'entita' (cliente/fornitore + id) e l'email, per i badge che altri
  // domini contribuiscono all'anteprima (oggi: gli accessi web di portale,
  // §1.6). Senza tipo e id quei badge non compaiono.
  entitaTipoWeb: {
    type: String,
    default: null,
    validator: v => v === null || ['cliente', 'fornitore'].includes(v),
  },
  entitaIdWeb: { type: [Number, String], default: null },
})

// I contributi al punto si caricano ora, non quando il punto si monta.
precaricaPunto(PUNTI_ESTENSIONE.SOGGETTO_ANTEPRIMA_BADGE)

// Scopo: determina il context in base alle prop valorizzate.
const isRuolo = computed(() => !!props.soggettoRuoloId)
const ownerId = computed(() => props.soggettoRuoloId || props.soggettoId)
const drawerContext = computed(() => isRuolo.value ? 'ruolo' : 'soggetto')

const counts = ref({ indirizzi: 0, contatti: 0, conti: 0 })
const loading = ref(false)
const activeDrawer = ref(null) // 'contatti' | 'indirizzi' | 'conti' | null

// I tre figli: la lettura del ruolo e del soggetto, e le due chiavi della
// cascata del ruolo da sommare.
const FIGLI = {
  contatti: {
    modello: READONLY_MODELS.CONTATTO, ruolo: listRuoloContatti, soggetto: listSoggettoContatti,
    chiavi: ['contatti_ruolo', 'contatti_soggetto'],
  },
  indirizzi: {
    modello: READONLY_MODELS.INDIRIZZO, ruolo: listRuoloIndirizzi, soggetto: listSoggettoIndirizzi,
    chiavi: ['indirizzi_ruolo', 'indirizzi_soggetto'],
  },
  conti: {
    modello: READONLY_MODELS.CONTO_BANCARIO, ruolo: listRuoloContiBancari, soggetto: listSoggettoContiBancari,
    chiavi: ['conti_ruolo', 'conti_ereditati'],
  },
}

// Scopo: il numero di un figlio. BLOCCATO per chi legge: non si chiede (403).
// ⚠️ Ognuno per conto suo: con una `Promise.all` sola, un figlio rifiutato
//    azzerava anche il numero degli altri due.
async function contaFiglio({ modello, ruolo, soggetto, chiavi }) {
  if (bloccato(modello)) return 0
  try {
    if (!isRuolo.value) {
      const dati = (await soggetto(props.soggettoId)).data?.data
      return dati?.results?.length || dati?.length || 0
    }
    const params = props.istanzaUtilityId ? { istanza_utility_id: props.istanzaUtilityId } : {}
    const dati = (await ruolo(props.soggettoRuoloId, params)).data?.data || {}
    return chiavi.reduce((n, k) => n + (dati[k]?.length || 0), 0)
  } catch {
    return 0
  }
}

// Scopo: carica conteggi da API ruolo o soggetto in base al context.
async function fetchCounts() {
  if (!ownerId.value) return
  loading.value = true
  try {
    const [contatti, indirizzi, conti] = await Promise.all(
      [FIGLI.contatti, FIGLI.indirizzi, FIGLI.conti].map(contaFiglio),
    )
    counts.value = { contatti, indirizzi, conti }
  } finally {
    loading.value = false
  }
}

// Scopo: l'etichetta del badge: col numero, che a un figlio BLOCCATO non si dice.
const etichettaBadge = (chiave, testo) =>
  (bloccato(FIGLI[chiave].modello) ? testo : `${counts.value[chiave]} ${testo}`)

watch([() => props.soggettoRuoloId, () => props.soggettoId], () => {
  if (ownerId.value) fetchCounts()
  else counts.value = { indirizzi: 0, contatti: 0, conti: 0 }
}, { immediate: true })

// Aggiorna conteggi quando un drawer si chiude (l'utente potrebbe aver creato/eliminato)
watch(activeDrawer, (newVal, oldVal) => {
  if (oldVal && !newVal) fetchCounts()
})
</script>

<template>
  <div v-if="ownerId" class="preview-badges">
    <span v-tooltip.top="motivoBlocco(FIGLI.indirizzi.modello)">
      <Button
        outlined :icon="MANAGE_ICONS.INDIRIZZI"
        :label="etichettaBadge('indirizzi', t('anagrafiche.clienti.gestisci_indirizzi'))"
        :loading="loading"
        :disabled="bloccato(FIGLI.indirizzi.modello)"
        class="app-badge-anteprima"
        @click="activeDrawer = 'indirizzi'"
      />
    </span>
    <span v-tooltip.top="motivoBlocco(FIGLI.conti.modello)">
      <Button
        outlined :icon="MANAGE_ICONS.CONTI_BANCARI"
        :label="etichettaBadge('conti', t('anagrafiche.clienti.gestisci_conti'))"
        :loading="loading"
        :disabled="bloccato(FIGLI.conti.modello)"
        class="app-badge-anteprima"
        @click="activeDrawer = 'conti'"
      />
    </span>
    <span v-tooltip.top="motivoBlocco(FIGLI.contatti.modello)">
      <Button
        outlined :icon="MANAGE_ICONS.CONTATTI"
        :label="etichettaBadge('contatti', t('anagrafiche.clienti.gestisci_contatti'))"
        :loading="loading"
        :disabled="bloccato(FIGLI.contatti.modello)"
        class="app-badge-anteprima"
        @click="activeDrawer = 'contatti'"
      />
    </span>
    <!-- I badge che altri domini contribuiscono all'anteprima (oggi: gli
         accessi web di portale, §1.6). Ricevono tutte le prop del soggetto
         e decidono da se' se mostrarsi (core/estensioni.js). -->
    <PuntoEstensione
      :punto="PUNTI_ESTENSIONE.SOGGETTO_ANTEPRIMA_BADGE"
      :entita-tipo-web="entitaTipoWeb"
      :entita-id-web="entitaIdWeb"
      :preview="preview"
    />

    <!-- Drawer: readonly se preview=true, editabile se preview=false -->
    <ContattiSoggettoDrawer
      :visible="activeDrawer === 'contatti'"
      @update:visible="v => { if (!v) { activeDrawer = null; fetchCounts() } }"
      :soggetto-id="ownerId"
      :istanza-utility-id="istanzaUtilityId"
      :context="drawerContext"
    />
    <IndirizziSoggettoDrawer
      :visible="activeDrawer === 'indirizzi'"
      @update:visible="v => { if (!v) { activeDrawer = null; fetchCounts() } }"
      :soggetto-id="ownerId"
      :istanza-utility-id="istanzaUtilityId"
      :context="drawerContext"
    />
    <ContiBancariDrawer
      :visible="activeDrawer === 'conti'"
      @update:visible="v => { if (!v) { activeDrawer = null; fetchCounts() } }"
      :owner-id="ownerId"
      :istanza-utility-id="istanzaUtilityId"
      :context="drawerContext"
    />
  </div>
</template>

<style scoped>
.preview-badges {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  padding: 0.5rem 0;
  margin: 0.5rem 0;
}
</style>
