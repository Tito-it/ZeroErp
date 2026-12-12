// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Il DELTA di `attivo` e `obsoleto_dal` per il PATCH di un'anagrafica
//        che si ritira: solo cio' che e' cambiato rispetto alla fotografia.
//        I due campi a video sono il BB `AttivoRitiroCampi`.
// Note: ⭐ La data si confronta come stringa `YYYY-MM-DD`: due `Date` dello
//       stesso giorno sono oggetti diversi, e il confronto diretto manderebbe
//       un ritiro non toccato (e coi guard `E_MAG_RITIRO_*` un rifiuto).
//       `null` = ritiro tolto, la voce torna in uso.
// ------------------------------------------------------------
import { toDateString } from './date'

/**
 * @param {{attivo: boolean, obsoleto_dal: Date|string|null}} form
 * @param {{attivo: boolean, obsoleto_dal: Date|string|null}} originale - la fotografia del form
 * @returns {{attivo?: boolean, obsoleto_dal?: string|null}} solo le chiavi cambiate
 */
export function deltaAttivoRitiro(form, originale) {
  const delta = {}
  if (form.attivo !== originale.attivo) delta.attivo = form.attivo
  const ritiro = toDateString(form.obsoleto_dal)
  if (ritiro !== toDateString(originale.obsoleto_dal)) delta.obsoleto_dal = ritiro
  return delta
}
