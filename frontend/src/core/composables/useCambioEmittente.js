// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il cambio dell'emittente di lavoro, chiesto prima e detto per intero:
//        che cosa si vedra' e quante schede modificate si perdono. Poi lo store
//        sostituisce la sessione e riparte dal boot.
// Note: regola del 2, 2026-12-27: era in `EmittenteAttivoSelect`; la seconda
//       occorrenza e' la richiesta all'amministratore, che si lavora dentro
//       l'azienda di chi l'ha mandata.
// ------------------------------------------------------------
import { ref } from 'vue'
import { useI18n } from 'vue-i18n'
import { useAuthStore } from '../../stores/auth'
import { useTabsStore } from '../../stores/tabs'
import { useApiHandler } from './useApiHandler'
import { useConfirmAction } from './useConfirmAction'

export function useCambioEmittente() {
  const { t } = useI18n()
  const auth = useAuthStore()
  const tabs = useTabsStore()
  const { confirmAction } = useConfirmAction()
  const { execute } = useApiHandler()

  const inCorso = ref(false)

  // Scopo: conferma e applica il cambio. `emittenteId` null = «Tutti gli
  //        emittenti». Il messaggio nomina la destinazione: «confermi?» da
  //        solo non dice cosa si sta per fare.
  function chiediCambio(emittenteId, nome = '') {
    const schedeSporche = tabs.hasDirtyTabs()
      ? tabs.tabs.filter(x => x.dirty).length
      : 0

    confirmAction({
      header: t('core.emittente_attivo.conferma_titolo'),
      message: [
        emittenteId === null
          ? t('core.emittente_attivo.conferma_globale')
          : t('core.emittente_attivo.conferma_emittente', { nome }),
        schedeSporche > 0
          ? t('core.emittente_attivo.conferma_schede_modificate', { n: schedeSporche })
          : t('core.emittente_attivo.conferma_schede')
      ].join(' '),
      onAccept: async () => {
        inCorso.value = true
        try {
          // Via `execute`, non chiamata nuda: dentro `onAccept` un reject
          // muore silenzioso (memoria feedback_useconfirmaction_destructuring)
          // e l'utente non saprebbe perche' non e' successo niente.
          await execute(
            () => auth.cambiaEmittenteAttivo(emittenteId),
            { errorMessage: t('core.emittente_attivo.cambio_errore') }
          )
        } finally {
          inCorso.value = false
        }
      }
    })
  }

  return { inCorso, chiediCambio }
}
