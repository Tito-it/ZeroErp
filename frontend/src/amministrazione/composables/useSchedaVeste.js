// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Da una VESTE della lista «Altri accessi» alla scheda del soggetto che
//        la governa (brief-db-be-fe-area-accessi, A-4): le vesti cliente e
//        fornitore si invitano, reinviano e disattivano dalla loro scheda in
//        anagrafiche, non dall'amministrazione.
// Note: ⭐ Regola in un posto solo: la usano il kebab della riga e il drawer.
//       ⚠️ `cliente_ids` e' un ARRAY (§7.4 del brief: un soggetto_ruolo puo'
//       avere piu' schede cliente, una per istanza utility). Decisione presa
//       qui: con UNA si apre quella scheda; con piu' d'una (o nessuna) si apre
//       la scheda del SOGGETTO, che le elenca tutte — scegliere un id sarebbe
//       scegliere a caso. Lo stesso per `fornitore_ids`: il fornitore e' una
//       riga per azienda (brief-db-fornitore-per-azienda), e la veste del
//       portale e' una per tutte.
//       Si arriva come dalla ricerca universale: contesto globale (il chip) e
//       la lista con la scheda da aprire (`ingressoListaTipoRuolo`, `?open=`;
//       frontend-standards §«Ricerca universale → lista filtrata»).
//       ⚠️ Fino al 2026-11-30 la vista apriva il drawer dal CONTESTO, e
//       restando sulla lista d'arrivo non lo apriva (D-BE-T13-3).
// ------------------------------------------------------------
import { useRouter } from 'vue-router'
import { TIPO_RUOLO } from '../../core/constants'
import { ingressoListaTipoRuolo, rottaListaTipoRuolo } from '../../core/navigation'
import { useContextStore } from '../../stores/context'

// Scopo: la destinazione di una veste — `{ rotta, tipoRuolo, entitaId }` —
//        o `null` se la veste non ha un soggetto da aprire.
export function destinazioneVeste(veste) {
  if (!veste?.soggetto_id) return null
  const clienti = veste.cliente_ids || []
  if (clienti.length === 1) {
    return { rotta: rottaListaTipoRuolo(TIPO_RUOLO.CLIENTE), tipoRuolo: TIPO_RUOLO.CLIENTE, entitaId: clienti[0] }
  }
  const fornitori = veste.fornitore_ids || []
  if (fornitori.length === 1) {
    return { rotta: rottaListaTipoRuolo(TIPO_RUOLO.FORNITORE), tipoRuolo: TIPO_RUOLO.FORNITORE, entitaId: fornitori[0] }
  }
  return { rotta: rottaListaTipoRuolo(null), tipoRuolo: null, entitaId: null }
}

export function useSchedaVeste() {
  const router = useRouter()
  const ctx = useContextStore()

  // Scopo: apre la scheda del soggetto della veste (cliente, fornitore o
  //        soggetto), impostando il contesto che la lista d'arrivo legge.
  function apriSchedaVeste(veste) {
    const dest = destinazioneVeste(veste)
    if (!dest) return
    ctx.setContext({
      tipo_ruolo_codice: dest.tipoRuolo,
      soggetto_id: veste.soggetto_id,
      soggetto_ruolo_id: veste.soggetto_ruolo_id,
      entita_id: dest.entitaId,
      label: veste.soggetto || '',
    })
    router.push(ingressoListaTipoRuolo(dest.tipoRuolo, {
      entitaId: dest.entitaId,
      soggettoId: veste.soggetto_id,
    }))
  }

  return { apriSchedaVeste }
}
