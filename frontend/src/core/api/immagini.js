// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: le chiamate sull'immagine di un soggetto (logo o foto). La stessa
//        immagine ha quattro porte, e quale usare lo dice `fonte`:
//          - PROPRIA:  di chi e' collegato (il soggetto lo sa la sessione);
//          - AZIENDA:  il logo di un'azienda emittente (`id` =
//                      `emittente_fiscale_id`), solo lettura;
//          - AZIENDA_DELL_AREA: il logo dell'azienda da cui si entra
//                      nell'area clienti (la sa la sessione), solo lettura;
//          - SOGGETTO: di un soggetto qualunque (`id` = uuid), col livello sul
//                      soggetto.
//        Le prime tre non chiedono l'area anagrafiche: la barra in alto la
//        vede ogni operatore.
// ------------------------------------------------------------

import api from '../api'

export const FONTE_IMMAGINE = {
  PROPRIA: 'propria',
  AZIENDA: 'azienda',
  AZIENDA_DELL_AREA: 'azienda_dell_area',
  SOGGETTO: 'soggetto',
}

function percorso(fonte, id) {
  if (fonte === FONTE_IMMAGINE.PROPRIA) return '/anagrafiche/immagine-propria/'
  if (fonte === FONTE_IMMAGINE.AZIENDA) return `/anagrafiche/emittenti-fiscali/${id}/logo/`
  if (fonte === FONTE_IMMAGINE.AZIENDA_DELL_AREA) return '/portale/azienda/logo/'
  return `/anagrafiche/soggetti/${id}/immagine/`
}

// GET la miniatura PNG, come Blob.
export function leggiImmagine(fonte, id) {
  return api.get(percorso(fonte, id), { responseType: 'blob' })
}

// PUT (multipart) carica o sostituisce; risponde `{ immagine_sha256 }`.
export function caricaImmagine(fonte, id, file) {
  const form = new FormData()
  form.append('file', file)
  return api.put(percorso(fonte, id), form, {
    headers: { 'Content-Type': 'multipart/form-data' },
  })
}

// DELETE; ripeterla non e' un errore.
export function togliImmagine(fonte, id) {
  return api.delete(percorso(fonte, id))
}
