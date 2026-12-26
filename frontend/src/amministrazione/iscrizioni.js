// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: LE ISCRIZIONI DI AMMINISTRAZIONE — cio' che il dominio aggiunge alle
//        schermate degli altri (frontend-standards §«Confini fra domini»).
//        La procedura di recupero dei numeri vive accanto al registro di
//        numerazione, in amministrazione: la lista dei recuperi fatti, in
//        vendite, non la conosce, e il gesto ci arriva da qui. Lo carica
//        `main.js` all'avvio.
// ------------------------------------------------------------
import { MANAGE_ICONS } from '../core/constants'
import { contribuisci, PUNTI_ESTENSIONE } from '../core/estensioni'
import { AZIONE_RECUPERA_NUMERI_FATTURE } from './constants'

// «Recupera numeri» sulla lista dei recuperi (richiesta di Tid, 2026-12-25):
// lo stesso gesto della riga del contatore, con registro e contatore da
// scegliere. ⚠️ Il contesto e' la PAGINA e non una riga: `{ ricarica }`.
contribuisci(PUNTI_ESTENSIONE.RECUPERI_NUMERI_AZIONI, {
  chiave: 'recupera-numeri',
  label: 'amministrazione.registri_numerazione.recupero.azione',
  icon: MANAGE_ICONS.RIPORTA_A_BOZZA,
  action: AZIONE_RECUPERA_NUMERI_FATTURE,
  drawer: () => import('./components/RecuperoNumeriSceltaDialog.vue'),
  props: ({ ricarica }) => ({ onRecuperato: ricarica }),
})
