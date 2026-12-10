// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: LE NOTE NEL DRAWER DI UN DOCUMENTO CON RIGHE (2026-12-09, regola del
//        2, ok Tid; §7 riga 3 di brief-db-righe-documento-posizione-descrizione-note).
//        Preventivo, ordine, DDT e reso avevano lo stesso blocco scritto a mano:
//        il pulsante «Gestisci note» col contatore, l'apertura del sotto-drawer
//        sulle note del documento o di UNA riga («Note della riga» dalla
//        tabella), e il rinfresco dopo un salvataggio.
//
// ⭐ DOPO UNA NOTA SCRITTA SI RINFRESCANO DUE COSE: il pallino del pulsante
//    (il totale che il sotto-drawer emette con `saved`, BB `useContatoreNote`)
//    e le RIGHE, che le note di riga le mostrano sopra e sotto (BB
//    `NoteDiRiga`). Dimenticare il secondo lascia a video la nota di prima.
//
// Uso nel drawer di un documento:
//   const { righeTableRef, ... } = useRigheDocumento({ ... })
//   const note = useNoteDocumento({
//     dettaglio: () => detail.value,
//     righe: () => righeTableRef.value,
//   })
//   // nelle azioni:   note.contatore.azione({ label, command: () => note.apri() })
//   // nella tabella:  @note-riga="note.apri"
//   <VenditeNoteDrawer v-model:visible="note.visibile.value" :riga="note.riga.value"
//                      @saved="note.onSalvate" … />
// ------------------------------------------------------------

import { ref, toValue } from 'vue'

import { useContatoreNote } from './useContatoreNote'

// Scopo: stato del sotto-drawer delle note e contatore del documento.
//   `dettaglio`: getter, ref o valore del dettaglio (ne legge `contatori.note`).
//   `righe`: getter o ref del componente tabella righe; dopo un salvataggio se
//            ne chiama `loadRighe()`, se c'e'.
export function useNoteDocumento({ dettaglio = null, righe = null } = {}) {
  const contatore = useContatoreNote(dettaglio)
  const visibile = ref(false)
  // La riga di cui si guardano le note, o null: tutte le note del documento.
  const riga = ref(null)

  function apri(rigaScelta = null) {
    riga.value = rigaScelta
    visibile.value = true
  }

  function onSalvate(totale) {
    contatore.aggiorna(totale)
    toValue(righe)?.loadRighe?.()
  }

  return { contatore, visibile, riga, apri, onSalvate }
}
