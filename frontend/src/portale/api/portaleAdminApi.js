// Scopo: client API admin-side per invito portale cliente/fornitore.
// Gli endpoint vivono sotto /api/v1/anagrafiche/{clienti|fornitori}/{id}/invita-portale/
// (coerenza con il CRUD esistente, vedi api.md §Routing). Il BE delega
// al service InvitoPortaleService dell'app portale.
import api from '../../core/api'

// Scopo: Invita un cliente al portale. `reinvio=true` invalida i token
// precedenti prima di generare il nuovo invito. La veste CLIENTE nasce
// sull'azienda di lavoro dell'operatore (la sceglie il BE: senza, 400
// `E_EMITTENTE_NON_RISOLTO`).
// ⭐ Dal 2026-12-04 niente piu' `invitaClienteShop` / `disattivaShopCliente`:
//    la veste SHOP_CUSTOMER e' ritirata (brief-db-accessi-area-clienti §5.10.5).
export function invitaClientePortale(clienteId, { email, reinvio = false } = {}) {
  return api.post(`/anagrafiche/clienti/${clienteId}/invita-portale/`, {
    email,
    reinvio,
  })
}

// Scopo: Invita un fornitore al portale. Simmetrico a invitaClientePortale.
export function invitaFornitorePortale(fornitoreId, { email, reinvio = false } = {}) {
  return api.post(`/anagrafiche/fornitori/${fornitoreId}/invita-portale/`, {
    email,
    reinvio,
  })
}

// ── Stato + disattivazione veste (§6.2.4 + §6.2.6) ────────────────────

// Scopo: I referenti del cliente: `{ portale: [voce], email_suggerita }`, una
// voce per veste CLIENTE (anche spenta) con `identita_id`, `username`, `email`,
// `stato` (di `script.fn_stato_veste`), `utilizzabile` (di
// `script.fn_veste_utilizzabile`), `valido_dal`/`valido_al`, `token_scade_at`,
// `emittente_soggetto_ruolo_id` e `azienda` (il codice dell'emittente). Elenco vuoto: nessuno invitato. Dal 2026-11-28 (giro 4 del
// brief-db-accessi-area-clienti, D-M7) un cliente ha piu' referenti.
export function getStatoAccessiCliente(clienteId) {
  return api.get(`/anagrafiche/clienti/${clienteId}/stato-accessi/`)
}

// Scopo: I referenti del fornitore (solo `portale`: niente shop B2C).
export function getStatoAccessiFornitore(fornitoreId) {
  return api.get(`/anagrafiche/fornitori/${fornitoreId}/stato-accessi/`)
}

// Scopo: Revoca la veste portale di UN referente del cliente (`identitaId`,
// dalla voce dell'elenco). Idempotente: se gia' spenta ritorna
// `{disattivato: false, stato: "REVOCATA"}` e mette comunque il segno della
// revoca. Invalida i token pendenti — se un invito era in volo, il link smette
// di funzionare; la riapre solo un nuovo invito.
export function disattivaPortaleCliente(clienteId, identitaId) {
  return api.post(`/anagrafiche/clienti/${clienteId}/disattiva-portale/`, { identita_id: identitaId })
}

// Scopo: Revoca la veste portale di un referente del fornitore. Idempotente.
export function disattivaPortaleFornitore(fornitoreId, identitaId) {
  return api.post(`/anagrafiche/fornitori/${fornitoreId}/disattiva-portale/`, { identita_id: identitaId })
}
