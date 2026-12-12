// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: La PORTA della pagina: la sua base, cioe' il percorso da cui si entra
//        (`GET /api/v1/core/porta/`, P-PERCORSO-2 di brief-db-accessi-area-
//        clienti, §5.14.6 punto 5, 2026-12-04). `main.js` la chiede prima di
//        montare l'app e ci crea il router (`creaRouter(base)`): su
//        `portale.it/Rossi/login` la base e' `/Rossi/`. Insieme arriva se la
//        pagina E' di una porta (2026-12-11): una porta solo host ha la base
//        `/` come la pagina dell'operatore, e dalla base non si distingue. La
//        tiene `core/portaDellaPagina.js`, che ne ricava il canale di login.
// Note: ⭐ La chiamata passa dall'istanza `api`, che mette il percorso della
//       pagina nell'header (`applicaPercorsoPagina`): l'host lo vede il
//       backend, e la porta la decide il DB.
//       ⚠️ Se la domanda fallisce (rete, freno) la base e' `/`, senza porta, detto in
//       console: la pagina dell'operatore resta usabile, e una porta con un
//       percorso mostra «pagina non trovata» come prima del 2026-12-04.
//       Nessuna deduzione dal percorso: una rotta sconosciuta diventerebbe un
//       prefisso, e sarebbe una seconda copia della regola della porta.
// ------------------------------------------------------------

import api from '../api'

const SENZA_PORTA = Object.freeze({ base: '/', porta: false })

// Scopo: la porta della pagina: `{ base, porta }`, la base col suo percorso
//        (`/Rossi/`, oppure `/`) e se la pagina e' di una porta accesa.
export async function leggiPortaDellaPagina() {
  try {
    const risposta = await api.get('/core/porta/')
    const { base, porta } = risposta.data?.data ?? {}
    if (typeof base !== 'string' || !base.startsWith('/')) return SENZA_PORTA
    return { base, porta: porta === true }
  } catch (errore) {
    console.error('Porta della pagina non letta: la pagina parte da «/»', errore)
    return SENZA_PORTA
  }
}
