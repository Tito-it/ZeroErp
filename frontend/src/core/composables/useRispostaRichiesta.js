// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la risposta a una richiesta all'amministratore da un elenco di voci: la
//        richiesta in lavorazione, e gli agganci per il suo dialog.
//        `<RispostaAmministratoreDialog v-bind="dialogRisposta" />`
// Note: ⚠️ il dialog si monta una volta accanto agli elenchi, non dentro una
//       voce: un aggiornamento di sfondo toglierebbe la voce, e con lei il testo
//       che l'amministratore sta scrivendo.
// ------------------------------------------------------------
import { computed, ref } from 'vue'
import { TAB_ENTITIES } from '../constants'
import { useTabEvents } from './useTabEvents'

export function useRispostaRichiesta() {
  const { emitDataChanged } = useTabEvents()
  const visibile = ref(false)
  const richiesta = ref(null)

  function rispondi(quale) {
    richiesta.value = quale
    visibile.value = true
  }

  // Chiuso il dialog si annuncia la pratica, e chi la mostra rilegge, qualunque
  // sia l'esito: dopo un rifiuto («non e'
  // piu' aperta») la riga a video e' vecchia, e il messaggio dice di ricaricare.
  const dialogRisposta = computed(() => ({
    visible: visibile.value,
    richiesta: richiesta.value,
    'onUpdate:visible': (aperto) => {
      visibile.value = aperto
      if (!aperto) emitDataChanged(TAB_ENTITIES.PRATICA, richiesta.value?.pratica_id)
    },
  }))

  return { rispondi, dialogRisposta }
}
