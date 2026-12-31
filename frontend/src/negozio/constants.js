// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: le costanti del negozio dell'area clienti, lato operatore.
// ------------------------------------------------------------

// Le azioni di processo dell'area «Negozio»
// (`config.azioni_processo.permission_codename`), per `useActionPermission`.
// ⛔ Non `PRICING_ACTIONS.OVERRIDE`: quello e' il prezzo manuale sui documenti
//    di vendita, e ha il tetto sull'area vendite.
export const NEGOZIO_ACTIONS = Object.freeze({
  RISPONDI_PREZZO: 'rispondi_prezzo_negozio',
})
