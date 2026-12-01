// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la voce che il record HA GIA', letta dal suo dettaglio, per la prop
//        `voceCorrente` di `LookupSelect`. La tendina propone le sole voci in
//        uso (attive, non ritirate, ammesse, libere): quella che il record ha
//        e che intanto e' uscita dall'elenco resta sua, e senza questa voce il
//        campo apparirebbe vuoto con un valore dentro.
//
//   voceDalDettaglio(dettaglio, {
//     valore: 'garanzia_tipo',           // la chiave del dettaglio col valore
//     valueField: 'codice_interno',      // la chiave della voce (= `valueField` della tendina)
//     campi: {                           // chiave della voce → chiave del dettaglio
//       codice: 'garanzia_tipo_codice',
//       descrizione: 'garanzia_tipo_descrizione',
//     },
//   })
//   → { codice_interno, codice, descrizione }, oppure null senza valore
//     (dettaglio assente, valore null, undefined o stringa vuota).
//
// ⚠️ `codice` e' il codice A VIDEO (quello che `show-code` mostra), non il
//    `codice_interno`: dove il catalogo tiene le due colonne, il dettaglio deve
//    portare quella a video (fino al 2026-11-22 le copie del regime fiscale
//    mettevano l'interno al posto del codice).
// ⭐ Regola del 2 (ok Tid 2026-12-01): sostituisce `voceRegimeFiscale` (che
//    era gia' l'estrazione di due copie) e le voci scritte a mano in
//    `ClienteDrawer` (tipo di garanzia), `ArticoloDrawer` (causale onere),
//    `TitoloIvaDrawer` (tipo di titolo) e `MagazzinoDocumentoSelect`.
// ------------------------------------------------------------

export function voceDalDettaglio(dettaglio, { valore, valueField = 'id', campi = {} }) {
  const v = dettaglio?.[valore]
  if (v == null || v === '') return null
  const voce = { [valueField]: v }
  for (const [chiaveVoce, chiaveDettaglio] of Object.entries(campi)) {
    voce[chiaveVoce] = dettaglio[chiaveDettaglio]
  }
  return voce
}

// Il regime fiscale come lo portano i dettagli di emittente e fornitore
// (`regime_fiscale_rf` e' il `codice_interno`, il valore della combo
// `config.regimi_fiscali`): due consumatori, una forma sola.
export const VOCE_REGIME_FISCALE = Object.freeze({
  valore: 'regime_fiscale_rf',
  valueField: 'codice_interno',
  campi: Object.freeze({
    codice: 'regime_fiscale_codice',
    descrizione: 'regime_fiscale_descrizione',
  }),
})
