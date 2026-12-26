// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Scopo: Client API delle pagine ANONIME dell'iscrizione da se' del cliente
//        (manuale `api_iscrizione`, brief-db-accessi-area-clienti §5.15.16 A):
//        il modulo della porta e le sue ricerche, la domanda, e la porta del
//        link (`PORTA_ISCRIZIONE`: verifica e conferma).
// Note: ⭐ L'azienda la dice la porta: il client manda gia' l'host e
//       l'header della pagina (`X-Pagina-Percorso`, `core/api.js`). Nessun
//       campo del corpo nomina l'azienda.
// ------------------------------------------------------------
import api from '../../core/api'
import { corpoPassword } from '../../core/api/attivazioneVeste'

const BASE = '/auth/iscrizione'

export function getModuloIscrizione() {
  return api.get(`${BASE}/modulo/`)
}

// Scopo: vero se il modulo della porta permette una domanda. L'iscrizione e'
//        chiusa se l'azienda non tiene aperta nessuna utility (il DB direbbe
//        `E_ISCRIZIONE_CHIUSA` alla domanda), oppure se il ruolo cliente oggi
//        non ammette nessuna natura (il DB direbbe `E_RUOLO_NATURA_NON_AMMESSA`
//        a ogni scelta: decisione di Tid, 2026-12-09).
// Note: una regola sola per la pagina `/iscrizione` (che lo dice prima di far
//       scrivere) e per il link «Iscriviti» del login della porta (che non
//       porta a una pagina chiusa). Estratta il 2026-12-12, regola del 2.
export function iscrizioneAperta(modulo) {
  return Boolean(modulo)
    && (modulo.utilities || []).length > 0
    && (modulo.nature || []).length > 0
}

export function cercaComuniIscrizione(search, limit = 20) {
  return api.get(`${BASE}/comuni/`, { params: { search, limit } })
}

export function codiciPostaliIscrizione(comuneId) {
  return api.get(`${BASE}/codici-postali/`, { params: { comune_id: comuneId, limit: 200 } })
}

export function stradarioIscrizione(comuneId, search, limit = 20) {
  return api.get(`${BASE}/stradario/`, { params: { comune_id: comuneId, search, limit } })
}

export function stradarioGeneraleIscrizione(search, limit = 30) {
  return api.get(`${BASE}/stradario-generale/`, { params: { search, limit } })
}

export function inviaDomandaIscrizione(payload) {
  return api.post(`${BASE}/`, payload)
}

// Scopo: La porta del link dell'email (`/iscrizione/:token`) per il BB
//        `AttivazioneVestePage`, col contratto di `core/api/attivazioneVeste.js`.
//        Il token sta nel corpo, come nelle altre porte; la conferma ha tre esiti, e solo
//        `CONFERMATA` porta al login (`RICHIESTA`: decide l'azienda;
//        `RIFIUTATA`: niente accesso). La frase dell'esito e' del BE.
export const ESITO_CONFERMATA = 'CONFERMATA'
export const PORTA_ISCRIZIONE = Object.freeze({
  i18n: 'iscrizione',
  valida: (token) => api.post(`${BASE}/link/`, { token }),
  conferma: (token, password) => api.post(`${BASE}/conferma/`, { token, ...corpoPassword(password) }),
  esito: (res) => {
    const data = res?.data?.data || {}
    return { messaggio: data.message, versoLogin: data.esito === ESITO_CONFERMATA }
  },
})
