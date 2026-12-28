// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: cio' che pannello e calendario dell'agenda dicono allo stesso modo di
//        una voce (`pratiche.fn_agenda_voci`): il colore della fascia, il titolo,
//        la chiave, dove si apre.
// ------------------------------------------------------------
import { FASCIA_AGENDA } from '../constants'

// Il colore dice l'urgenza; le altre fasce restano neutre.
const SEVERITY_FASCIA = {
  [FASCIA_AGENDA.RISPOSTA]: 'info',
  [FASCIA_AGENDA.SCADUTA]: 'danger',
  [FASCIA_AGENDA.OGGI]: 'warn',
  [FASCIA_AGENDA.PRESTO]: 'info',
}

export function severityFascia(fascia) {
  return SEVERITY_FASCIA[fascia] ?? 'secondary'
}

// Una richiesta all'amministratore non ha descrizioni: `''`, e chi la mostra
// dice il tipo.
export function titoloVoce(voce) {
  return voce.flusso_descrizione || voce.pratica_descrizione || voce.tipo_prestazione_descrizione || ''
}

export function chiaveVoce(voce) {
  return `${voce.tipo}:${voce.pratica_id}:${voce.flusso_id}`
}

// Scopo: la pratica della voce, sul passo se ne ha uno. Lo stesso link della
//        coda di lavoro (`PraticheHome`).
export function rottaVoce({ flusso_id, pratica_id }) {
  return {
    name: 'pratiche-gestione',
    query: flusso_id ? { pratica_id, flusso_id } : { pratica_id },
  }
}
