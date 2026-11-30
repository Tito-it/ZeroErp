// Composable condiviso per il caricamento dettaglio row expansion nella ricerca universale.
// Usato da ClienteDetail, FornitoreDetail e GenericDetail per evitare duplicazione.

import { ref, watch } from 'vue'
import { dettaglioRicercaSoggetto } from '../api/ricerca'
import { useApiHandler } from './useApiHandler'

// Scopo: gestisce il caricamento lazy del dettaglio soggetto per tipo ruolo
// dal backend (fn_get_search_detail). Ritorna detailRows reattivi e stato loading.
export function useSearchDetail(props) {
  const { execute, loading } = useApiHandler()
  const detailRows = ref([])

  async function loadDetail() {
    if (!props.row?.soggetto_id) return
    const params = { tipo_ruolo_id: props.row.tipo_ruolo_id }
    const data = await execute(
      () => dettaglioRicercaSoggetto(props.row.soggetto_id, params),
      { silent: true }
    )
    if (data?.righe) {
      // ⭐ Il ramo generico del DB (ruoli senza un ramo proprio: vettore, PSP…)
      //    porta l'id dell'entita' FUORI dalle righe, in
      //    `entita_detail.righe[].entita_id` (`script.fn_get_entita_ruolo_detail`:
      //    `{tipo_ruolo, righe: [{…colonne, entita_id}]}`). Lo si copia su
      //    ciascuna riga, perche' «imposta contesto» unisce riga padre e riga di
      //    dettaglio (`DetailActions`) e la lista d'arrivo apre il drawer da
      //    quell'id (T13, 2026-11-30).
      // ⚠️ Fino alla verifica del 2026-11-30 si leggeva `entita_detail.entita_id`,
      //    che il DB non scrive: il drawer dalla ricerca non si apriva mai.
      // ⛔ Solo con UNA entita' per il ruolo (vettore e PSP: unici sul ruolo).
      //    Con piu' righe l'id non si indovina: la lista si apre senza drawer.
      const righeEntita = data.entita_detail?.righe ?? []
      const entitaId = righeEntita.length === 1 ? (righeEntita[0].entita_id ?? null) : null
      detailRows.value = entitaId == null
        ? data.righe
        : data.righe.map((r) => ({ entita_id: entitaId, ...r }))
    }
  }

  watch(() => props.row?.soggetto_id, (val) => { if (val) loadDetail() }, { immediate: true })

  return { detailRows, loading }
}
