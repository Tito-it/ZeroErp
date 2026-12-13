// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: LE ISCRIZIONI DI ANAGRAFICHE — cio' che il dominio aggiunge alle
//        schermate degli altri (frontend-standards §«Confini fra domini»).
//        Lo carica `main.js`.
// ------------------------------------------------------------

import { contribuisci, PUNTI_ESTENSIONE } from '../core/estensioni'

// Il link «Iscriviti» sotto il login della porta: l'iscrizione da se' del
// cliente (architettura-multi-face-auth §8.2). Si mostra solo se la porta la
// tiene aperta.
contribuisci(PUNTI_ESTENSIONE.LOGIN_PORTA_LINK, {
  chiave: 'iscrizione',
  componente: () => import('./components/IscrizioneLinkLogin.vue'),
})
