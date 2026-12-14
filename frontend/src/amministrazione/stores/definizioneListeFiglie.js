// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Gli store delle sette liste figlie di un'edizione di workflow (liste
//        120-126, R-C2 di piano-migrazione-primevue-5, 2026-12-14), consumati
//        da `DefinizioneEditorView` (gli step) e dai sei tab attraverso
//        `CollectionEditorPanel` → `ListaConFormInline`.
// Note: ⭐ Il padre e' nel PATH: la definizione, e per i figli di uno step
//       anche lo step (`parentField: ['definizioneId', 'stepId']`).
//       ⭐ Padre COMPOSTO con l'emittente (`emittenteParam`): le liste hanno
//       `perimetro_emittente = t`, e l'emittente dell'edizione scioglie il
//       cancello nella configurazione. L'edizione preset un emittente non ce
//       l'ha: la vista passa `PADRE_SENZA_EMITTENTE` (vedi `emittenteLista`
//       dello store dell'editor). In query la view lo ignora: l'edizione e'
//       gia' nel path.
//       ⭐ Uno store PER ISTANZA (`storePerIstanza`): due editor aperti in due
//       schede non si rubano le righe.
// ------------------------------------------------------------

import { defineStore } from 'pinia'
import { useListaStoreCore } from '../../core/composables/useListaStoreCore'
import { storePerIstanza } from '../../core/stores/storePerIstanza'
import { listFigliDefinizione, listFigliStep } from '../api/definizioniWorkflow'

// Scopo: lo store di una lista figlia, dato come legge la pagina e il padre.
function storeFiglia(nome, fetchPage, parentField) {
  return storePerIstanza(
    `amministrazione-definizione-${nome}`,
    (id) => defineStore(id, () => useListaStoreCore({
      fetchPage,
      parentField,
      emittenteParam: 'emittente_fiscale_id',
      // L'edizione e' gia' scelta quando l'editor la mostra.
      startsEmpty: false,
    }), { userScoped: true }),
  )
}

const PADRE_DEFINIZIONE = ['definizioneId']
const PADRE_STEP = ['definizioneId', 'stepId']

// Scopo: la lettura di una lista figlia della definizione o dello step.
const diDefinizione = (tipo) => (definizioneId, params) => listFigliDefinizione(definizioneId, tipo, params)
const diStep = (tipo) => (definizioneId, stepId, params) => listFigliStep(definizioneId, stepId, tipo, params)

export const useDefinizioneStepListaStore = storeFiglia('steps', diDefinizione('steps'), PADRE_DEFINIZIONE)
export const useStepCanaliListaStore = storeFiglia('canali', diStep('canali'), PADRE_STEP)
export const useStepHandlerEventiListaStore = storeFiglia('handler-eventi', diStep('handler-eventi'), PADRE_STEP)
export const useStepCompetenzeListaStore = storeFiglia('competenze', diStep('competenze'), PADRE_STEP)
export const useStepPrerequisitiListaStore = storeFiglia('prerequisiti', diStep('prerequisiti'), PADRE_STEP)
export const useDefinizioneFormuleTempoListaStore = storeFiglia(
  'formule-tempo', diDefinizione('archi/formule-tempo'), PADRE_DEFINIZIONE,
)
export const useDefinizioneRegoleGenerazioneListaStore = storeFiglia(
  'regole-generazione', diDefinizione('archi/regole-generazione'), PADRE_DEFINIZIONE,
)
