// Scopo: Composable generico per check duplicato indirizzo.
// Riutilizzabile da IndirizzoDrawer e IndirizzoSoggettoForm.
// Chiama POST /indirizzi/check-duplicato/ e ritorna warnings + id esistente.
// Distingue match esatto (indirizzo identico) da match prefix (simile).

import { ref } from 'vue'
import { useFonteLetture } from './fonteLetture'

export function useIndirizzoDuplicato() {
  // Warning info mostrati nel form (solo per match esatti)
  const indirizzoWarnings = ref([])
  // ID dell'indirizzo dettaglio trovato (solo match esatto, per riuso diretto)
  const existingDettaglioId = ref(null)
  // ⛔ Senza la lettura nella fonte (la pagina anonima dell'iscrizione) il
  //    controllo non c'e': direbbe a un anonimo quali indirizzi esistono.
  const fonte = useFonteLetture()

  // Scopo: Check duplicato con tutti i campi civico.
  // Accetta stradario_id (flusso A) oppure stradario_generale_id + comune_id (flusso B).
  async function checkDuplicato(params) {
    indirizzoWarnings.value = []
    existingDettaglioId.value = null
    if (!fonte.checkIndirizzoDuplicato) return
    if (!params.stradario_id && !(params.stradario_generale_id && params.comune_id)) return
    try {
      const res = await fonte.checkIndirizzoDuplicato(params)
      const warnings = res.data.data.warnings || []
      if (warnings.length > 0) {
        const w = warnings[0]
        indirizzoWarnings.value = [w.message]
        if (w.exact_match) {
          // Match esatto: imposta id per riuso diretto
          existingDettaglioId.value = w.indirizzo_dettaglio_id
        }
        // Match prefix: warning visibile ma senza id (non riusabile direttamente)
      }
    } catch {
      indirizzoWarnings.value = []
      existingDettaglioId.value = null
    }
  }

  function resetWarnings() {
    indirizzoWarnings.value = []
    existingDettaglioId.value = null
  }

  return { indirizzoWarnings, existingDettaglioId, checkDuplicato, resetWarnings }
}
