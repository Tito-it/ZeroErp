// Macchina CRUD di una collezione editabile inline dell'editor delle definizioni
// (salvataggio + eliminazione con conferma + toggle attivo + azioni di riga).
// Estratta alla 2ª occorrenza (regola del 2): condivisa da useStepFigliCollection
// (figli per-nodo) e useArchiCollection (archi del grafo).
//
// ⭐ LA LISTA E IL FORM SONO DELLA SHELL (2026-12-14, R-C2 di piano-migrazione-
// primevue-5, ok Tid). Le righe non arrivano piu' annidate dal dettaglio: ogni
// sotto-collezione e' una lista configurabile (`ListaConFormInline`, montata da
// `CollectionEditorPanel`), che possiede anche la macchina del form
// (`useFormInline`). Qui restano solo i verbi del dominio, e la shell si COLLEGA
// (`collega(() => shell)`, lo fa il pannello): `formMode` e `rigaInModifica`
// sono quelli della shell, letti attraverso il collegamento; dopo un
// salvataggio, un'eliminazione o un toggle si chiude il form e si rilegge la
// lista con i verbi della shell (`chiudiForm`, `cambiata`).
// ⛔ Fino a quella data la collezione aveva una `useFormInline` sua: con la
//    shell sarebbero state due macchine dello stesso form, e quella che il
//    tab guardava non sarebbe stata quella che la lista apriva.
//
// Uso:
//   const coll = useEditableCollection({
//     create: (payload) => api.create(defId(), kind, payload),
//     update: (id, payload) => api.update(defId(), kind, id, payload),
//     del:    (id) => api.remove(defId(), kind, id),
//     messages: { created, saved, deleted },
//     confirmDelete: (row) => t('...'),
//   })
//   <CollectionEditorPanel :coll="coll" …>   ← collega la shell
//
// ⭐ `campiErrati` (dal 2026-11-22) e' quello del SUO `useApiHandler`, cioe'
// dell'`execute` con cui salva: il tab lo lega agli input
// (`:invalid="campiErrati.includes('esito_richiesto')"`).
// ⛔ Fino a quella data i tab lo ricevevano come prop dalla vista
// (`DefinizioneEditorView`), che ha un `useApiHandler` suo: la prop restava
// vuota e nessun campo dei tab diventava mai rosso. Il campo in errore si legge
// dall'istanza che ha fatto la chiamata, non da un'altra.
// ⚠️ `campiErrati` e' del FORM: lo riempie solo `save`. Il toggle `attivo` e
// l'eliminazione partono da una riga dell'elenco, che puo' non essere quella
// nel form, e hanno un `useApiHandler` loro: il loro rifiuto parla col toast.
// E si azzera a ogni apertura o chiusura del form, perche' `useApiHandler` lo
// azzera solo alla chiamata dopo: il campo di un rifiuto non resta rosso su
// un'altra riga.
import { computed, ref, shallowRef, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useConfirmAction } from '../../core/composables/useConfirmAction'
import { MANAGE_ICONS } from '../../core/constants'

export function useEditableCollection({ create, update, del, messages, confirmDelete }) {
  const { t } = useI18n()
  const { execute, campiErrati } = useApiHandler()
  const { execute: executeRiga } = useApiHandler()
  const { confirmAction } = useConfirmAction()

  // Il getter della shell collegata. ⚠️ Una ref e non una variabile: chi legge
  // `formMode` prima del collegamento (il `watch` del tab, al setup) deve
  // ricalcolare quando il collegamento arriva.
  const sorgente = shallowRef(null)
  function collega(getter) {
    sorgente.value = getter
  }
  function shell() {
    return sorgente.value?.() ?? null
  }

  // ⚠️ Dall'expose della shell, gia' scartati dai ref (defineExpose).
  const formMode = computed(() => shell()?.formMode ?? null)
  const rigaInModifica = computed(() => shell()?.rigaInModifica ?? null)
  const saving = ref(false)
  watch([formMode, rigaInModifica], () => { campiErrati.value = [] })

  // Scopo: chiude il form e rilegge la lista (i verbi della shell).
  function chiudiForm() {
    shell()?.chiudiForm()
  }
  function cambiata() {
    shell()?.cambiata()
  }

  async function save(payload) {
    const id = rigaInModifica.value?.id
    saving.value = true
    try {
      const res = await execute(
        id ? () => update(id, payload) : () => create(payload),
        { successMessage: id ? messages.saved : messages.created },
      )
      if (res !== null) {
        chiudiForm()
        cambiata()
      }
    } finally {
      saving.value = false
    }
  }

  function remove(row) {
    confirmAction({
      header: t('confirm.delete_title'),
      message: confirmDelete(row),
      onAccept: async () => {
        const res = await executeRiga(() => del(row.id), { successMessage: messages.deleted })
        if (res === null) return
        if (rigaInModifica.value?.id === row.id) chiudiForm()
        cambiata()
      },
    })
  }

  // Toggle rapido attivo/inattivo (PATCH attivo). Silenzioso (no toast success).
  async function toggleAttivo(row) {
    const res = await executeRiga(() => update(row.id, { attivo: !row.attivo }), {})
    if (res !== null) cambiata()
  }

  // Azioni riga standard (Modifica / Elimina) condivise da tutti i tab.
  function buildRowActions(row) {
    return [
      { key: 'edit', label: t('common.edit'), icon: MANAGE_ICONS.EDIT, command: () => shell()?.apriRiga(row) },
      { key: 'delete', label: t('common.delete'), icon: MANAGE_ICONS.DELETE, severity: 'danger', command: () => remove(row) },
    ]
  }

  return {
    collega, formMode, rigaInModifica, chiudiForm, saving, campiErrati,
    save, remove, toggleAttivo, buildRowActions,
  }
}
