// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Scopo: La fonte delle letture (BB `fonteLetture`) della pagina ANONIMA
//        dell'iscrizione da se' (brief-db-accessi-area-clienti §5.15.16 A):
//        gli elenchi dal modulo della porta (`GET /auth/iscrizione/modulo/`),
//        le ricerche dagli endpoint anonimi, nessuno degli aiuti che rivelano
//        chi esiste (Tid, 2026-12-08).
// Note: A parte da `fonteLetture` perche' la vuole solo la pagina pubblica:
//       i form dell'operatore non caricano il client dell'iscrizione.
// ------------------------------------------------------------
import {
  cercaComuniIscrizione, codiciPostaliIscrizione, stradarioGeneraleIscrizione,
  stradarioIscrizione,
} from '../api/iscrizione'

// Una lista gia' in mano, nella forma di una risposta API (`res.data.data.results`).
function risposta(results) {
  return Promise.resolve({ data: { data: { results } } })
}

// Scopo: La fonte, dal modulo. Stessa forma delle API dell'operatore: i form
//        non sanno quale fonte hanno.
// ⚠️ `leggiModulo` e' un GETTER, non il modulo: la pagina fornisce la fonte nel
//    suo setup (`provide` vale solo li'), e il modulo arriva dopo, dal server.
//    I form si montano a modulo arrivato.
export function fonteIscrizione(leggiModulo) {
  const modulo = () => leggiModulo() || {}
  const perNatura = (id) => modulo().per_natura?.[String(id)] || {}
  return Object.freeze({
    searchComuni: cercaComuniIscrizione,
    lookupCodiciPostaliByComune: codiciPostaliIscrizione,
    searchStradario: stradarioIscrizione,
    searchStradarioGenerale: stradarioGeneraleIscrizione,
    lookupStati: () => risposta(modulo().stati || []),
    lookupProvince: () => risposta(modulo().province || []),
    lookupTipiSoggettoDettaglio: () => risposta(modulo().nature || []),
    lookupTipiIndirizzoNatura: (id) => risposta(perNatura(id).tipi_indirizzo || []),
    // Il ruolo non c'e' ancora: la pagina chiede per natura.
    lookupTipiIndirizzoTipoRuolo: null,
    lookupFormeGiuridiche: (id) => risposta(perNatura(id).forme_giuridiche || []),
    generaCF: null,
    validaCFPIVA: null,
    checkIndirizzoDuplicato: null,
  })
}
