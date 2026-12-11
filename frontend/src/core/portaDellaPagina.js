// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: LA PORTA DELLA PAGINA, per chi deve sapere chi entra da qui: il form
//        di login (quale canale chiamare) e la richiesta di reset (che cosa
//        chiedere). Dalla porta di un'azienda entrano i suoi clienti e i
//        fornitori, dalla pagina senza porta gli operatori.
// Note: la consegna `main.js` all'avvio, prima del mount, con la risposta di
//       `GET /core/porta/` (`leggiPortaDellaPagina`): la porta la decide il
//       DB, qui non si deduce niente dal percorso. Non cambia finche' la
//       pagina non si ricarica.
//       ⚠️ Una porta SOLO HOST ha la base `/`: quella pagina e' anche la pagina
//       dell'operatore, che su quell'host non ne ha un'altra. Le due cose
//       stanno insieme (`paginaAncheOperatore`).
//       ⭐ Prima della consegna, o se la domanda e' fallita, vale «nessuna
//       porta»: la pagina dell'operatore.
// ------------------------------------------------------------

import { CANALE_LOGIN } from './constants'

const SENZA_PORTA = Object.freeze({ base: '/', porta: false })
let corrente = SENZA_PORTA

// Scopo: consegna la porta della pagina (una volta, da `main.js`).
export function registraPortaDellaPagina(porta) {
  corrente = porta ?? SENZA_PORTA
}

// Scopo: la key del canale di login della pagina: PORTALE da una porta, ADMIN
//        senza.
export function canaleDellaPagina() {
  return corrente.porta ? CANALE_LOGIN.PORTALE.key : CANALE_LOGIN.ADMIN.key
}

// Scopo: vero se da questa pagina entra l'operatore: senza porta, o su una
//        porta solo host.
export function paginaAncheOperatore() {
  return !corrente.porta || corrente.base === '/'
}
