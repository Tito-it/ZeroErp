// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: cio' che la cornice dell'area clienti chiede al backend.
// ------------------------------------------------------------
import api from '../../core/api'

// Scopo: l'azienda da cui si entra, `{ nome, immagine_sha256 }`.
export async function getAziendaDellArea() {
  return (await api.get('/portale/azienda/')).data.data
}
