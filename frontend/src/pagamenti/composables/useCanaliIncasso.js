// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: L'elenco dei canali di incasso IN USO (attivi e non ritirati) da mettere in
//        una tendina, e l'etichetta con cui si leggono.
// Note: ⭐ Estratto il 2026-08-28 alla rilettura critica (regola del 2): lo
//       chiedevano gia' in due — l'apertura di una distinta e la conferma di un
//       rimborso — con la stessa pagina, lo stesso filtro e lo stesso terzetto
//       di stati. La seconda copia e' il momento in cui una delle due smette di
//       aggiornarsi.
//       ⛔ I tre stati («ci sono» · «non ce ne sono» · «non li ho letti») li
//       tiene il BB `useLetturaTreStati`: qui resta solo la DOMANDA.
//       ⚠️ Si ricarica a ogni apertura di chi lo usa: un canale configurato un
//       minuto fa deve comparire senza ricaricare la pagina.
//       ⛔ `attivo` non basta: un canale usato si RITIRA (`obsoleto_dal`) e
//       resta acceso. Una distinta nuova su un canale ritirato il database la
//       rifiuta (`E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`). Chi invece FILTRA le
//       distinte gia' fatte vuole tutti i canali, e non passa di qui.
// ------------------------------------------------------------

import { computed } from 'vue'

import { RISULTATI, useLetturaTreStati } from '../../core/composables/useLetturaTreStati'
import { listEntiIncasso } from '../api/pagamenti'

// Quanti canali si chiedono in una volta. ⚠️ E' il MASSIMO che il backend
// accetta (`limit` max 200): una tendina di configurazione non si pagina, e
// se un giorno i canali superassero questo numero la tendina ne nasconderebbe
// una parte **senza dirlo** — e allora smette di essere una tendina.
const CANALI_PER_TENDINA = 200

export function useCanaliIncasso() {
  const { dati: canali, caricati, errore, loading, carica, azzera } = useLetturaTreStati(
    () => listEntiIncasso({ attivo: true, ritirato: false, limit: CANALI_PER_TENDINA }),
    { estrai: RISULTATI, vuoto: [] },
  )
  // Scopo: come si legge un canale nella tendina. Il codice e' unico dentro
  //        l'AZIENDA, e due aziende possono chiamare uguale il loro canale:
  //        quando l'elenco ne porta piu' d'una, il nome la dice.
  const piuAziende = computed(
    () => new Set(canali.value.map((c) => c.emittente_soggetto_ruolo_id)).size > 1,
  )
  const etichettaCanale = (c) => {
    const azienda = c?.emittente_codice || c?.emittente_ragione_sociale
    return piuAziende.value && azienda ? `${c.descrizione} · ${azienda}` : (c?.descrizione ?? '')
  }
  return { canali, caricati, errore, loading, carica, azzera, etichettaCanale }
}
