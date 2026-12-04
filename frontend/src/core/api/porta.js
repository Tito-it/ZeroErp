// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: La BASE della pagina, cioe' il percorso della porta da cui si entra
//        (`GET /api/v1/core/porta/`, P-PERCORSO-2 di brief-db-accessi-area-
//        clienti, §5.14.6 punto 5, 2026-12-04). `main.js` la chiede prima di
//        montare l'app e ci crea il router (`creaRouter(base)`): su
//        `portale.it/Rossi/login` la base e' `/Rossi/`.
// Note: ⭐ La chiamata passa dall'istanza `api`, che mette il percorso della
//       pagina nell'header (`applicaPercorsoPagina`): l'host lo vede il
//       backend, e la porta la decide il DB.
//       ⚠️ Se la domanda fallisce (rete, freno) la base e' `/`, detto in
//       console: la pagina dell'operatore resta usabile, e una porta con un
//       percorso mostra «pagina non trovata» come prima del 2026-12-04.
//       Nessuna deduzione dal percorso: una rotta sconosciuta diventerebbe un
//       prefisso, e sarebbe una seconda copia della regola della porta.
// ------------------------------------------------------------

import api from '../api'

const BASE_SENZA_PORTA = '/'

// Scopo: la base della pagina (`/Rossi/`, oppure `/`).
export async function leggiBaseDellaPorta() {
  try {
    const risposta = await api.get('/core/porta/')
    const base = risposta.data?.data?.base
    return typeof base === 'string' && base.startsWith('/') ? base : BASE_SENZA_PORTA
  } catch (errore) {
    console.error('Base della porta non letta: la pagina parte da «/»', errore)
    return BASE_SENZA_PORTA
  }
}
