// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: DAL RIFIUTO ALLA RICHIESTA. Chi e' fermato da una regola che rimanda a
//        un amministratore chiede dal toast dell'errore. Qui il pulsante e lo
//        stato del dialog, che e' uno per tutta l'app (`App.vue`), come
//        l'ospite del bersaglio: il toast compare sopra qualunque schermata.
//        Guida: docs/it/guide/gestione-pratiche.md.
// ------------------------------------------------------------
import { ref } from 'vue'
import i18n from './i18n'
import { MANAGE_ICONS } from './constants'

// ⚠️ Un codice e non una `ui_action`: oggi il rifiuto che rimanda a un
//    amministratore e' uno solo (Q-RA-4 di Tid, 2026-12-27). Al secondo, il
//    segnale va a catalogo nel database, non in un elenco qui.
const CODICE_RIFIUTO = 'E_MODIFICA_RISERVATA_AMMINISTRATORE'

export const richiestaVisibile = ref(false)
// { target_tipo, target_chiave, codice_rifiuto, campo }
export const richiestaOggetto = ref(null)

// Scopo: il pulsante «Chiedi all'amministratore», in un elenco di zero o una
//        azione per `useNotify.errorConAzioni`.
//        Senza bersaglio nessun pulsante: la richiesta non direbbe su che cosa.
//        ⚠️ Il bersaglio serve grezzo: conta anche un tipo che nessuna
//        schermata sa aprire.
export function azioniRichiestaAmministratore({ codice, bersagli, campi }, authStore) {
  const bersaglio = bersagli?.[0]
  if (codice !== CODICE_RIFIUTO || !bersaglio || !authStore?.isOperatoreInterno) return []
  return [{
    label: i18n.global.t('core.richiesta_amministratore.chiedi'),
    icon: MANAGE_ICONS.SEND,
    esegui: () => {
      richiestaOggetto.value = {
        target_tipo: bersaglio.tipo,
        target_chiave: bersaglio.id,
        codice_rifiuto: codice,
        campo: campi?.[0] ?? null,
      }
      richiestaVisibile.value = true
    },
  }]
}
