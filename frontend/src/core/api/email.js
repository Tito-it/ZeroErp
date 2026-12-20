// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Client API delle email dell'operatore — endpoint sotto /core/email/:
//        il registro (lettura, ogni operatore) e la bozza della mail di un
//        documento stampato (scrittura, azione `invia_email`).
// Note: ⭐ La lista del log, il suo dettaglio, il lookup degli stati e il
//       download di un allegato sono aperti a ogni operatore (skip d'area):
//       chi vede quale mail lo decide la RLS per ambito. ⛔ La lista e'
//       OFFSET-based ({count, results}), non page-based.
//       ⭐ Le scritture della bozza chiedono l'azione `invia_email`, che non ha
//       un tetto d'area (D-30, D-33 di brief-db-email-documenti-stampati).
// ------------------------------------------------------------
import api from '../api'

// GET log delle email nel perimetro di chi chiede. params: search, stato,
// pratica_id, data_da, data_a (YYYY-MM-DD), order_by, order_dir, limit, offset;
// i filtri dello storico: soggetto_ruolo_id (la controparte),
// documento_generato_id (una stampa), sorgente_codice + sorgente_id (tutte le
// stampe di un documento, insieme), solo_mie (l'autore).
export function listEmailLog(params) {
  return api.get('/core/email/log/', { params })
}

// GET gli stati possibili di una mail nel log: {results: [{codice,
// descrizione, ordering}]}, nell'ordine dichiarato dal backend.
export function lookupEmailLogStati() {
  return api.get('/core/email/log/stati/')
}

// GET una mail del registro, col testo partito e i suoi allegati.
export function getEmailLog(logId) {
  return api.get(`/core/email/log/${logId}/`)
}

// GET (blob) il file di un allegato, della bozza o di una mail partita.
export function downloadEmailAllegato(allegatoId) {
  return api.get(`/core/email/allegati/${allegatoId}/download/`, { responseType: 'blob' })
}

// ── La bozza della mail di un documento stampato ─────────────────────────────

// POST la bozza dalla stampa: testo del template INVIO_DOCUMENTO, file della
// stampa allegati, destinatario predefinito. → {bozza, destinatari_proposti}.
// ⚠️ Scrive: ogni chiamata e' una bozza nuova (l'interceptor mette
// l'Idempotency-Key).
export function creaBozzaDaDocumento(documentoGeneratoId) {
  return api.post('/core/email/bozze/da-documento/', { documento_generato_id: documentoGeneratoId })
}

// GET la bozza coi suoi allegati.
export function getBozza(outboxId) {
  return api.get(`/core/email/outbox/${outboxId}/`)
}

// PATCH destinatario, destinatari_cc (lista), oggetto, corpo_html, corpo_testo.
export function modificaBozza(outboxId, payload) {
  return api.patch(`/core/email/outbox/${outboxId}/`, payload)
}

// POST conferma e spedisce: → la bozza dopo l'esito (SENT, SIMULATA, o READY
// finche' il sistema riprova).
export function inviaBozza(outboxId) {
  return api.post(`/core/email/outbox/${outboxId}/send/`)
}

// POST annulla la bozza (DRAFT → CANCELLED).
export function annullaBozza(outboxId) {
  return api.post(`/core/email/outbox/${outboxId}/cancel/`)
}

// POST (multipart) allega un file caricato dal disco.
export function allegaFileBozza(outboxId, file) {
  const form = new FormData()
  form.append('file', file)
  return api.post(`/core/email/outbox/${outboxId}/allegati/`, form, {
    headers: { 'Content-Type': 'multipart/form-data' },
  })
}

// POST allega un file di una stampa (idempotente).
export function allegaDocumentoBozza(outboxId, documentoGeneratoFileId) {
  return api.post(`/core/email/outbox/${outboxId}/allegati/documento/`, {
    documento_generato_file_id: documentoGeneratoFileId,
  })
}

// DELETE toglie un allegato dalla bozza.
export function togliAllegatoBozza(allegatoId) {
  return api.delete(`/core/email/allegati/${allegatoId}/`)
}
