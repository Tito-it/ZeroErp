// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: quali file si possono VEDERE nel browser, e come: PDF, immagini,
//        testo. Un formato che non e' qui (Word, Excel) si scarica soltanto.
// Note: ⛔ Elenco chiuso, e non «quello che il browser sa aprire»: un HTML
//       mostrato da un `blob:` gira con l'origine dell'applicazione, cioe' con
//       la sessione di chi guarda. Per la stessa ragione `perAnteprima`
//       RISCRIVE il tipo del blob con quello deciso qui.
// ------------------------------------------------------------
export const ANTEPRIMA = Object.freeze({ PDF: 'pdf', IMMAGINE: 'immagine', TESTO: 'testo' })

const PER_MIME = Object.freeze({
  'application/pdf': ANTEPRIMA.PDF,
  'image/png': ANTEPRIMA.IMMAGINE,
  'image/jpeg': ANTEPRIMA.IMMAGINE,
  'image/gif': ANTEPRIMA.IMMAGINE,
  'image/webp': ANTEPRIMA.IMMAGINE,
  'image/svg+xml': ANTEPRIMA.IMMAGINE,
  'text/plain': ANTEPRIMA.TESTO,
  'text/csv': ANTEPRIMA.TESTO,
  'text/css': ANTEPRIMA.TESTO,
})
const MIME_PER_ESTENSIONE = Object.freeze({
  pdf: 'application/pdf',
  png: 'image/png',
  jpg: 'image/jpeg',
  jpeg: 'image/jpeg',
  gif: 'image/gif',
  webp: 'image/webp',
  svg: 'image/svg+xml',
  txt: 'text/plain',
  csv: 'text/csv',
  css: 'text/css',
})

// Il MIME noto: quello dichiarato, o in mancanza quello dell'estensione.
function mimeNoto(nome, mime) {
  const dichiarato = (mime || '').split(';')[0].trim().toLowerCase()
  if (PER_MIME[dichiarato]) return dichiarato
  // Un tipo dichiarato e diverso (HTML, Word) vale: il nome non lo smentisce.
  if (dichiarato && dichiarato !== 'application/octet-stream') return null
  const estensione = /\.([^.]+)$/.exec(nome || '')?.[1]?.toLowerCase()
  return MIME_PER_ESTENSIONE[estensione] ?? null
}

// Scopo: come si mostra il file (`ANTEPRIMA.*`), `null` se non si mostra.
export function tipoAnteprima(nome, mime) {
  return PER_MIME[mimeNoto(nome, mime)] ?? null
}

// Scopo: il blob da mostrare, col solo tipo deciso qui.
export function perAnteprima(blob, nome) {
  const mime = mimeNoto(nome, blob?.type)
  return mime ? new Blob([blob], { type: mime }) : null
}
