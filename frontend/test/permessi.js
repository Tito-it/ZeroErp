// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: L'utente collegato coi suoi LIVELLI, nello store `auth` vero: per i
//        test dei componenti che leggono il permesso su un'area o su un
//        oggetto (`useReadonlyMode`, `useFigliSoggetto`).
// Note: ⚠️ Senza utente ogni area vale BLOCCATO (fail-closed dello store): un
//       componente montato senza questo si mostra spento, e il test racconta
//       un permesso che non voleva provare.
//       ⚠️ Scrive nella Pinia ATTIVA: si chiama DOPO `setActivePinia`.
//       ⚠️ I livelli li FISSA il test: la rilettura del profilo
//       (`aggiornaPermessi`, che i drawer di nascita chiamano all'apertura,
//       D-SO-17) qui non legge niente. Con `core/api` finto, il profilo letto
//       sarebbe la risposta finta, e il test perderebbe i livelli che prova.
//
// Uso:
//   setActivePinia(createPinia())
//   utenteConPermessi({ aree: { anagrafiche: 'TUTTO' }, oggetti: { 'anagrafiche.indirizzo': 'LETTURA' } })
// ------------------------------------------------------------

import { useAuthStore } from '../src/stores/auth'

// Scopo: mette nello store un operatore coi livelli dati, nella forma di /me/.
export function utenteConPermessi({ aree = {}, oggetti = {}, superAdmin = false } = {}) {
  const auth = useAuthStore()
  auth.user = { is_super_admin: superAdmin, permessi_area: aree, permessi_oggetto: oggetti }
  auth.aggiornaPermessi = () => Promise.resolve()
  return auth
}
