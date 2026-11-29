// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: «Per chi entri?» — la VESTE della sessione quando la persona ne ha più
//        d'una sulla stessa porta (un referente di più clienti, un cliente che
//        è anche fornitore). B5 di brief-db-accessi-area-clienti §5.5.8.
//          - sceltaVesteLogin()      → il passo della scelta del login: apre la
//                                      sessione (access nel corpo, refresh nel
//                                      cookie). Lo chiama solo lo store auth;
//          - listVestiDiSessione()   → in sessione, le altre vesti della porta;
//          - cambiaVesteDiSessione() → in sessione, una sessione NUOVA nella
//                                      veste scelta (la vecchia si chiude):
//                                      riceve l'access nuovo, che chi chiama
//                                      DEVE tenere prima di ripartire.
// ------------------------------------------------------------
import api from '../api'

// Scopo: il passo della scelta del login, sulla porta del canale: la sfida
//        della scelta e la veste scelta dall'elenco.
export function sceltaVesteLogin(path, sfida, identitaId) {
  return api.post(path, { sfida, identita_id: identitaId })
}

// Scopo: le altre vesti con cui si può entrare dalla porta della sessione
//        (`[{ identita_id, ruolo_applicativo, denominazione }]`), vuoto se la
//        persona ne ha una sola.
export async function listVestiDiSessione() {
  const response = await api.get('/core/me/veste/')
  return response.data?.data?.altre ?? []
}

// Scopo: entra per un altro soggetto. Torna `{ access }` della sessione nuova.
export async function cambiaVesteDiSessione(identitaId) {
  const response = await api.post('/core/me/veste/', { identita_id: identitaId })
  return response.data?.data ?? null
}
