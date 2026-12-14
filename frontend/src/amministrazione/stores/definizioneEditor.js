// Store Pinia per il dettaglio strutturale di una singola edizione di workflow
// (editor FE Fase 3). Non e' una lista paginata → non usa createCrudStore: carica
// il payload dettaglio (definizione + steps con figli annidati + archi a livello
// edizione) da GET /definizioni/<id>/ e lo espone all'editor.
//
// FE-3.1 = sola lettura (ispettore). Gli anelli di editing (3.2 step, 3.3 figli,
// 3.4 archi) estenderanno questo store con le sotto-risorse CRUD.
//
// userScoped: contiene dati dell'edizione ispezionata dall'utente → reset al logout.

import { defineStore } from 'pinia'
import { computed, ref } from 'vue'
import { PADRE_SENZA_EMITTENTE } from '../../core/composables/useListaStoreCore'
import { getDefinizioneDettaglio } from '../api/definizioniWorkflow'

export const useDefinizioneEditorStore = defineStore('amm-definizione-editor', () => {
  const definizione = ref(null)
  const steps = ref([])
  const archi = ref({ prerequisiti: [], formule_tempo: [], regole_generazione: [] })
  const loading = ref(false)
  const lastError = ref(false)
  // L'emittente delle liste figlie (R-C2, 2026-12-14): quello dell'edizione, e
  // per il preset `PADRE_SENZA_EMITTENTE` — un padre che un emittente suo non
  // ce l'ha (vedi `definizioneListeFiglie`). `null` finche' l'edizione non c'e'.
  const emittenteLista = computed(() => {
    if (!definizione.value) return null
    return definizione.value.emittente_fiscale_id ?? PADRE_SENZA_EMITTENTE
  })

  async function load(definizioneId) {
    loading.value = true
    lastError.value = false
    try {
      const res = await getDefinizioneDettaglio(definizioneId)
      const data = res.data.data
      definizione.value = data.definizione
      steps.value = data.steps ?? []
      archi.value = data.archi ?? { prerequisiti: [], formule_tempo: [], regole_generazione: [] }
    } catch (e) {
      lastError.value = true
      definizione.value = null
      steps.value = []
      archi.value = { prerequisiti: [], formule_tempo: [], regole_generazione: [] }
      throw e
    } finally {
      loading.value = false
    }
  }

  function reset() {
    definizione.value = null
    steps.value = []
    archi.value = { prerequisiti: [], formule_tempo: [], regole_generazione: [] }
    lastError.value = false
  }

  return { definizione, steps, archi, emittenteLista, loading, lastError, load, reset }
}, { userScoped: true })
