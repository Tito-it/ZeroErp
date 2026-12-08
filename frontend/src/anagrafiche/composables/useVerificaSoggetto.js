// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: IL GESTO «VERIFICA» DEL SOGGETTO nato da un'iscrizione (punto 7 di
//        brief-db-accessi-area-clienti, 2026-12-08): chi lo vede, la conferma,
//        la chiamata al verbo `anagrafiche.fn_verifica_soggetto`. Due superfici
//        lo usano: la scheda del soggetto e la proposta dopo la creazione di un
//        cliente su un soggetto da verificare.
// ⛔ Le regole le giudica il verbo: il livello `TUTTO` sul cliente
//    (`fn_guard_livello`) e un conto del soggetto con l'azienda di chi agisce
//    (`E_SOGGETTO_VERIFICA_FUORI_AZIENDA`). Qui il livello serve solo a
//    NASCONDERE il gesto a chi non ce l'ha; il motivo di un gesto spento lo
//    porta il dettaglio (`can_verifica_soggetto_*`).
// ------------------------------------------------------------

import { computed } from 'vue'
import { useI18n } from 'vue-i18n'
import { useAuthStore } from '../../stores/auth'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useConfirmAction } from '../../core/composables/useConfirmAction'
import { READONLY_DOMAINS, READONLY_MODELS, MANAGE_ICONS } from '../../core/constants'
import { verificaSoggetto } from '../api/anagrafiche'

export function useVerificaSoggetto() {
  const { t } = useI18n()
  const auth = useAuthStore()
  const { execute, loading } = useApiHandler()
  const { confirmAction } = useConfirmAction()

  // Il gesto si mostra a chi ha `TUTTO` sul cliente: lo stesso livello che il
  // verbo chiede.
  const puoVerificare = computed(() =>
    !auth.isObjectReadonly(READONLY_DOMAINS.ANAGRAFICHE, READONLY_MODELS.CLIENTE)
    && !auth.isObjectBlocked(READONLY_DOMAINS.ANAGRAFICHE, READONLY_MODELS.CLIENTE))

  // Scopo: chiede conferma e verifica. `messaggio`: la frase della conferma
  //        (la scheda e la proposta dopo il cliente dicono cose diverse).
  //        `onVerificato(esito)` dopo la risposta buona.
  function chiediVerifica(soggettoId, { messaggio, onVerificato } = {}) {
    if (!soggettoId) return
    confirmAction({
      header: t('anagrafiche.soggetti.verifica'),
      message: messaggio || t('anagrafiche.soggetti.verifica_conferma'),
      acceptLabel: t('anagrafiche.soggetti.verifica'),
      acceptIcon: MANAGE_ICONS.CONFIRM,
      onAccept: async () => {
        const esito = await execute(
          () => verificaSoggetto(soggettoId),
          { successMessage: t('anagrafiche.soggetti.verificato') },
        )
        if (esito !== null && typeof onVerificato === 'function') onVerificato(esito)
      },
    })
  }

  return { puoVerificare, chiediVerifica, loading }
}
