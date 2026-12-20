// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: «Chi guarda non vede la posta d'azienda perche' non ha scelto
//        un'azienda»: il super admin in modalita' globale. La posta si vede
//        dentro UN'azienda scelta, anche da lui (D-15 e D-31 di
//        brief-db-email-documenti-stampati): senza, il DB gli da' le sole mail
//        di sistema, e una lista del registro gli torna vuota o parziale.
// Note: ⭐ Serve a DIRLO a video («scegli un'azienda») sopra una lista del
//       registro, invece di un vuoto muto. ⛔ Non decide che cosa si vede: lo
//       decide la RLS. Qui c'e' solo la condizione dell'avviso.
//       ⭐ Regola del 2 (ok Tid, 2026-12-20): era scritta uguale in
//       `EmailLogLista` e in `EmailStoricoLista`.
//       ⚠️ Chi non e' super admin ha una sola azienda (`UNIQUE` su
//       `user_emittenti_fiscali`): non ha niente da scegliere, e l'avviso non
//       lo riguarda.
//
// Uso:
//   const senzaAzienda = usePostaSenzaAzienda()
//   <Message v-if="senzaAzienda" …>{{ t('core.email_storico.scegli_azienda') }}</Message>
// ------------------------------------------------------------
import { computed } from 'vue'
import { useAuthStore } from '../../stores/auth'

export function usePostaSenzaAzienda() {
  const auth = useAuthStore()
  return computed(() => auth.isSuperAdmin && auth.emittenteScritturaId == null)
}
