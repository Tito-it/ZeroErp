// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il nome a video di un CONTATORE di un registro: «2026/A», «2026»,
//        oppure «continua» per l'anno 0. Lo usano la procedura di recupero
//        (`RecuperoNumeriDialog`) e la scelta che la precede
//        (`RecuperoNumeriSceltaDialog`).
// ------------------------------------------------------------

export function etichettaContatore(t, { anno, serie }) {
  const nome = anno ? String(anno) : t('amministrazione.registri_numerazione.recupero.anno_continuo')
  return serie ? `${nome}/${serie}` : nome
}
