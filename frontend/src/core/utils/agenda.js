// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: cio' che pannello e calendario dell'agenda dicono allo stesso modo di
//        una voce (`pratiche.fn_agenda_voci`): il colore della fascia, il titolo,
//        la chiave, dove si apre. E di un evento (`pratiche.fn_agenda_eventi`):
//        i giorni che tocca, l'orario, la chiave.
// ------------------------------------------------------------
import { FASCIA_AGENDA } from '../constants'
import { displayDate, displayTime, giorniToccati } from './date'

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

// Scopo: il primo e l'ultimo giorno di un'occorrenza.
function giorniEvento(evento) {
  return evento.giornata_intera
    ? [evento.giorno_dal, evento.giorno_al]
    : giorniToccati(evento.inizio, evento.fine)
}

// Un evento di piu' giorni sta in ognuno di quelli che tocca.
export function eventiDelGiorno(eventi, iso) {
  return eventi.filter((e) => {
    const [dal, al] = giorniEvento(e)
    return dal <= iso && iso <= al
  })
}

// Una serie ha un uid solo: la chiave e' dell'occorrenza.
export function chiaveEvento(evento) {
  return `EVENTO:${evento.evento_uid}:${evento.giorno}`
}

// Scopo: quando, in una riga: «09:00 – 10:00», «Tutto il giorno», o i due giorni
//        se ne tocca piu' d'uno.
export function quandoEvento(evento, t) {
  const [dal, al] = giorniEvento(evento)
  if (evento.giornata_intera) {
    return dal === al ? t('core.agenda.evento.giornata_intera') : `${displayDate(dal)} – ${displayDate(al)}`
  }
  const [inizio, fine] = [displayTime(evento.inizio), displayTime(evento.fine)]
  return dal === al
    ? `${inizio} – ${fine}`
    : `${displayDate(evento.inizio)} ${inizio} – ${displayDate(evento.fine)} ${fine}`
}
