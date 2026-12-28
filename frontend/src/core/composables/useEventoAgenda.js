// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: creare e modificare un evento da pannello e calendario: quale evento, e
//        gli agganci per il suo dialog.
//        `<EventoAgendaDialog v-bind="dialogEvento" />`
// Note: ⚠️ il dialog si monta una volta accanto agli elenchi, non dentro una voce,
//       come `useRispostaRichiesta`: un aggiornamento di sfondo toglierebbe la
//       voce, e con lei cio' che si sta scrivendo.
// ------------------------------------------------------------
import { computed, ref } from 'vue'

export function useEventoAgenda() {
  const visibile = ref(false)
  const evento = ref(null)
  const giorno = ref(null)

  function apri(quale, delGiorno) {
    evento.value = quale
    giorno.value = delGiorno
    visibile.value = true
  }

  const dialogEvento = computed(() => ({
    visible: visibile.value,
    evento: evento.value,
    giorno: giorno.value,
    'onUpdate:visible': (aperto) => { visibile.value = aperto },
  }))

  return {
    nuovo: (iso) => apri(null, iso),
    modifica: (quale) => apri(quale, quale.giorno),
    dialogEvento,
  }
}
