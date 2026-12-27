// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la presa in carico di un flusso, per chi non sta in `pratiche`: la
//        coda di lavoro e la richiesta all'amministratore della home.
// ------------------------------------------------------------
import api from '../api'

export function prendiInCaricoFlusso(flussoId) {
  return api.post(`/pratiche/flussi/${flussoId}/prendi-in-carico/`, {})
}
