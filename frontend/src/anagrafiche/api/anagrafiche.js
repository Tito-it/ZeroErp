// Client API per il modulo Anagrafiche — gestione geografica.
// URL REST standard: POST = crea, PATCH = aggiorna (nessun verbo nel path).
// Ref: docs/it/dev/api.md

import api from '../../core/api'

const BASE = '/anagrafiche'

// --- Indirizzi dettaglio ---

export function listIndirizzi(params = {}) {
  return api.get(`${BASE}/indirizzi/`, { params })
}

export function getIndirizzo(id) {
  return api.get(`${BASE}/indirizzi/${id}/`)
}

export function createIndirizzo(payload) {
  return api.post(`${BASE}/indirizzi/`, payload)
}

export function updateIndirizzo(id, payload) {
  return api.patch(`${BASE}/indirizzi/${id}/`, payload)
}

// --- Codici postali ---

export function listCodiciPostali(params = {}) {
  return api.get(`${BASE}/codici-postali/`, { params })
}

export function createCodicePostale(payload) {
  return api.post(`${BASE}/codici-postali/`, payload)
}

export function updateCodicePostale(id, payload) {
  return api.patch(`${BASE}/codici-postali/${id}/`, payload)
}

export function lookupCodiciPostaliByComune(comuneId) {
  return api.get(`${BASE}/codici-postali/`, { params: { comune_id: comuneId, limit: 200 } })
}

// --- Toponomastica ---

export function listToponomastica(params = {}) {
  return api.get(`${BASE}/toponomastica/`, { params })
}

export function createToponomastica(payload) {
  return api.post(`${BASE}/toponomastica/`, payload)
}

export function updateToponomastica(id, payload) {
  return api.patch(`${BASE}/toponomastica/${id}/`, payload)
}

// --- Comuni ---

export function listComuni(params = {}) {
  return api.get(`${BASE}/comuni/`, { params })
}

export function createComune(payload) {
  return api.post(`${BASE}/comuni/`, payload)
}

// --- Province ---

export function listProvince(params = {}) {
  return api.get(`${BASE}/province/`, { params })
}

export function lookupProvince() {
  return api.get(`${BASE}/province/lookup/`)
}

export function createProvincia(payload) {
  return api.post(`${BASE}/province/`, payload)
}

export function updateProvincia(id, payload) {
  return api.patch(`${BASE}/province/${id}/`, payload)
}

// --- Regioni ---

export function listRegioni(params = {}) {
  return api.get(`${BASE}/regioni/`, { params })
}

export function createRegione(payload) {
  return api.post(`${BASE}/regioni/`, payload)
}

export function updateRegione(id, payload) {
  return api.patch(`${BASE}/regioni/${id}/`, payload)
}

export function lookupRegioni(params = {}) {
  return api.get(`${BASE}/regioni/lookup/`, { params })
}

// --- Stati ---

export function listStati(params = {}) {
  return api.get(`${BASE}/stati/`, { params })
}

export function createStato(payload) {
  return api.post(`${BASE}/stati/`, payload)
}

export function updateStato(id, payload) {
  return api.patch(`${BASE}/stati/${id}/`, payload)
}

// --- Soggetti ---

export function listSoggetti(params = {}) {
  return api.get(`${BASE}/soggetti/`, { params })
}

// Scopo: Export CSV/Excel della lista soggetti (DEF-1).
//        `params` accetta gli stessi filtri del list endpoint
//        (search/tipo_soggetto_dettaglio_id/order_*) + obbligatorio
//        `formato` ('csv' | 'xlsx'). Risposta come Blob per download
//        diretto. Errori: 422 se >10.000 righe (caller deve gestire).
export function exportSoggetti(params = {}) {
  return api.get(`${BASE}/soggetti/export/`, {
    params,
    responseType: 'blob',
  })
}

export function getSoggetto(id) {
  return api.get(`${BASE}/soggetti/${id}/`)
}

export function createSoggetto(payload) {
  return api.post(`${BASE}/soggetti/`, payload)
}

export function updateSoggetto(id, payload) {
  return api.patch(`${BASE}/soggetti/${id}/`, payload)
}

// Scopo: TUTTI i motivi per cui il soggetto non passerebbe alla natura
//        proposta, coi valori proposti di P.IVA e flag (chiave assente = il
//        valore salvato). Il rifiuto del PATCH ne porta solo il primo.
//        Una LETTURA in POST: il corpo porta la P.IVA, che non va nell'URL.
export function getMotiviCambioNatura(soggettoId, payload) {
  return api.post(`${BASE}/soggetti/${soggettoId}/cambio-natura/motivi/`, payload)
}

// Scopo: Elimina a mano i dati societari del soggetto (409 se la natura li
//        richiede). Risposta `{eliminati}`: falso = non c'era niente.
export function deleteSoggettoDatiSocietari(soggettoId) {
  return api.delete(`${BASE}/soggetti/${soggettoId}/dati-societari/`)
}

// «Verifica» il soggetto nato da un'iscrizione: `fn_verifica_soggetto` spegne
// `da_verificare`. Rende `{ verificato }` (false = era gia' spento).
export function verificaSoggetto(soggettoId) {
  return api.post(`${BASE}/soggetti/${soggettoId}/verifica/`)
}

export function listSoggettoContatti(soggettoId) {
  return api.get(`${BASE}/soggetti/${soggettoId}/contatti/`)
}

export function createSoggettoContatto(soggettoId, payload) {
  return api.post(`${BASE}/soggetti/${soggettoId}/contatti/`, payload)
}

export function updateSoggettoContatto(soggettoId, contattoId, payload) {
  return api.patch(`${BASE}/soggetti/${soggettoId}/contatti/${contattoId}/`, payload)
}

export function deleteSoggettoContatto(soggettoId, contattoId) {
  return api.delete(`${BASE}/soggetti/${soggettoId}/contatti/${contattoId}/`)
}

// «Rendi predefinito»: il predefinito di prima nel contesto perde il segno da se' (DB).
export function rendiPredefinitoSoggettoContatto(soggettoId, contattoId) {
  return api.post(`${BASE}/soggetti/${soggettoId}/contatti/${contattoId}/predefinito/`, {})
}

export function listSoggettoIndirizzi(soggettoId) {
  return api.get(`${BASE}/soggetti/${soggettoId}/indirizzi/`)
}

// Il picker dei tipi di indirizzo del soggetto salvato: ogni tipo, gli esclusi
// col motivo (il tipo gia' presente, quello che la natura non prevede).
export function listSoggettoTipiIndirizzo(soggettoId) {
  return api.get(`${BASE}/soggetti/${soggettoId}/indirizzi/tipi/`)
}

export function createSoggettoIndirizzo(soggettoId, payload) {
  return api.post(`${BASE}/soggetti/${soggettoId}/indirizzi/`, payload)
}

export function replaceSoggettoIndirizzo(soggettoId, indirizzoSoggettoId, payload) {
  return api.put(`${BASE}/soggetti/${soggettoId}/indirizzi/${indirizzoSoggettoId}/`, payload)
}

export function deleteSoggettoIndirizzo(soggettoId, indirizzoSoggettoId) {
  return api.delete(`${BASE}/soggetti/${soggettoId}/indirizzi/${indirizzoSoggettoId}/`)
}

export function listSoggettoRuoli(soggettoId) {
  return api.get(`${BASE}/soggetti/${soggettoId}/ruoli/`)
}

export function assignSoggettoRuolo(soggettoId, payload) {
  return api.post(`${BASE}/soggetti/${soggettoId}/ruoli/`, payload)
}

export function generaCF(payload) {
  return api.post(`${BASE}/soggetti/genera-cf/`, payload)
}

export function validaCFPIVA(payload) {
  return api.post(`${BASE}/soggetti/valida-cf-piva/`, payload)
}

export function checkIndirizzoDuplicato(payload) {
  return api.post(`${BASE}/indirizzi/check-duplicato/`, payload)
}

// --- Stati ---

export function lookupStati() {
  return api.get(`${BASE}/stati/lookup/`)
}

// --- Conti bancari soggetto ---

// ============================================================
//  Titoli IVA del soggetto (I7 / D10)
//  Il documento registrato che SOSTITUISCE l'aliquota ordinaria di una riga.
//  Proprietario il soggetto, destinatario l'emittente (D10-bis).
// ============================================================

// ⚠️ `params` porta limit/offset/order_by/order_dir: la lista PAGINA dal
//    2026-09-02, come ogni altra lista configurabile.
export function listSoggettoTitoliIva(soggettoId, params = {}) {
  return api.get(`${BASE}/soggetti/${soggettoId}/titoli-iva/`, { params })
}

// Scopo: export CSV/Excel della lista dei titoli IVA del soggetto (DEF-1).
// ⚠️ `formato` e non `format`: quest'ultimo e' un parametro magico di DRF e
//    collide col content negotiation (`feedback_drf_format_magic_param`).
//    Risposta Blob: errore 422 se il dataset supera il cap.
export function exportSoggettoTitoliIva(soggettoId, params = {}) {
  return api.get(`${BASE}/soggetti/${soggettoId}/titoli-iva/export/`, {
    params,
    responseType: 'blob',
  })
}

// Scopo: i tipi di titolo IVA che la natura del soggetto ammette (lookup del
// drawer, brief-db-dati-fiscali-e-societari-del-soggetto parte D). Envelope
// `{ results: [...] }`, con `ha_plafond`. La regola resta nel guard del DB.
export function lookupTipiTitoloIvaAmmessi(soggettoId) {
  return api.get(`${BASE}/soggetti/${soggettoId}/titoli-iva/tipi/lookup/`)
}

export function getSoggettoTitoloIva(soggettoId, titoloId) {
  return api.get(`${BASE}/soggetti/${soggettoId}/titoli-iva/${titoloId}/`)
}

export function createSoggettoTitoloIva(soggettoId, payload) {
  return api.post(`${BASE}/soggetti/${soggettoId}/titoli-iva/`, payload)
}

export function updateSoggettoTitoloIva(soggettoId, titoloId, payload) {
  return api.patch(`${BASE}/soggetti/${soggettoId}/titoli-iva/${titoloId}/`, payload)
}

export function deleteSoggettoTitoloIva(soggettoId, titoloId) {
  return api.delete(`${BASE}/soggetti/${soggettoId}/titoli-iva/${titoloId}/`)
}

// Ambiti: l'oggetto su cui il titolo si applica (D12). ⚠️ Non e' un'etichetta:
// e' la condizione di applicabilita', valutata riga per riga dal risolutore.
// ⚠️ `params` porta il conteggio accanto alle righe: la lista si monta non
//    paginata, e li' `count` e' l'asserzione che le righe siano tutte.
export function listTitoloIvaAmbiti(soggettoId, titoloId, params = {}) {
  return api.get(
    `${BASE}/soggetti/${soggettoId}/titoli-iva/${titoloId}/ambiti/`, { params },
  )
}

export function createTitoloIvaAmbito(soggettoId, titoloId, payload) {
  return api.post(`${BASE}/soggetti/${soggettoId}/titoli-iva/${titoloId}/ambiti/`, payload)
}

export function deleteTitoloIvaAmbito(soggettoId, titoloId, ambitoId) {
  return api.delete(`${BASE}/soggetti/${soggettoId}/titoli-iva/${titoloId}/ambiti/${ambitoId}/`)
}

// Registro movimenti del plafond (D5). ⛔ In POST si scrive SOLO una forzatura
// manuale: fatture e note di credito le produce la fatturazione (I4).
// ⚠️ PAGINATO (lista 65): un registro append-only cresce a ogni fattura.
export function listTitoloIvaMovimenti(soggettoId, titoloId, params = {}) {
  return api.get(
    `${BASE}/soggetti/${soggettoId}/titoli-iva/${titoloId}/movimenti/`, { params },
  )
}

export function createTitoloIvaForzatura(soggettoId, titoloId, payload) {
  return api.post(`${BASE}/soggetti/${soggettoId}/titoli-iva/${titoloId}/movimenti/`, payload)
}

// Annulla un movimento con il CONTRO-MOVIMENTO (Q7). ⛔ Non e' una DELETE:
// l'annullo aggiunge una riga di segno opposto che punta a quella annullata —
// il registro resta append-only e la traccia resta.
export function annullaTitoloIvaMovimento(soggettoId, titoloId, movimentoId, payload) {
  return api.post(
    `${BASE}/soggetti/${soggettoId}/titoli-iva/${titoloId}/movimenti/${movimentoId}/annulla/`,
    payload,
  )
}

// Presidio cross-soggetto: i titoli il cui consumo ha superato il tetto (Q4).
export function listTitoliIvaSfondati(params = {}) {
  return api.get(`${BASE}/titoli-iva/sfondati/`, { params })
}

export function listSoggettoContiBancari(soggettoId) {
  return api.get(`${BASE}/soggetti/${soggettoId}/conti-bancari/`)
}

export function createSoggettoContoBancario(soggettoId, payload) {
  return api.post(`${BASE}/soggetti/${soggettoId}/conti-bancari/`, payload)
}

export function updateSoggettoContoBancario(soggettoId, cbId, payload) {
  return api.patch(`${BASE}/soggetti/${soggettoId}/conti-bancari/${cbId}/`, payload)
}

export function deleteSoggettoContoBancario(soggettoId, cbId) {
  return api.delete(`${BASE}/soggetti/${soggettoId}/conti-bancari/${cbId}/`)
}

// --- Conti bancari lookup ---

// Scopo: il ritiro del conto del REGISTRO (non del legame): `obsoleto_dal`
//        data = ritirato da quel giorno, `null` = di nuovo in uso. Il conto e'
//        uno per IBAN, condiviso fra i soggetti (brief-db-ritiro-conto-bancario).
export function updateContoBancario(contoId, payload) {
  return api.patch(`${BASE}/conti-bancari/${contoId}/`, payload)
}

export function lookupContiBancari(search) {
  return api.get(`${BASE}/conti-bancari/lookup/`, { params: { search } })
}

export function lookupBankBranches(search) {
  return api.get(`${BASE}/bank-branches/lookup/`, { params: { search } })
}

// --- Domande d'iscrizione (la coda dell'operatore, R-B6-1) ---
// Manuale: docs/it/backend/anagrafiche/manual/api_iscrizioni_operatore.md.

// La coda: `stato` (IN_ATTESA | RICHIESTA | CONFERMATA | RIFIUTATA), ricerca,
// paginazione e ordinamento della lista `anagrafiche.iscrizioni`.
export function listIscrizioni(params = {}) {
  return api.get(`${BASE}/iscrizioni/`, { params })
}

// Una domanda con i dati dichiarati e gli indirizzi decodificati.
export function getIscrizione(id) {
  return api.get(`${BASE}/iscrizioni/${id}/`)
}

// Approva: rende `{ esito, invito }` — `invito` null se non e' partito niente.
export function approvaIscrizione(id) {
  return api.post(`${BASE}/iscrizioni/${id}/approva/`)
}

// Rifiuta col testo dell'operatore (obbligatorio: lo rifiuta il DB col campo `motivo`).
export function rifiutaIscrizione(id, motivo) {
  return api.post(`${BASE}/iscrizioni/${id}/rifiuta/`, { motivo })
}

// --- Clienti ---

export function listClienti(params = {}) {
  return api.get(`${BASE}/clienti/`, { params })
}

// Scopo: Export CSV/Excel della lista clienti (DEF-1).
//        `params` accetta gli stessi filtri del list endpoint
//        (search/utility_id/stato_cliente_id/order_*) + obbligatorio
//        `format` ('csv' | 'xlsx'). Risposta come Blob per download
//        diretto. Errori: 422 se >10.000 righe (caller deve gestire).
export function exportClienti(params = {}) {
  return api.get(`${BASE}/clienti/export/`, {
    params,
    responseType: 'blob',
  })
}

export function getCliente(id) {
  return api.get(`${BASE}/clienti/${id}/`)
}

// Scopo: i valori che il form di un fornitore NUOVO propone (la valuta
// dell'azienda di chi lavora, come nei documenti).
export function getFornitoreFormDefaults() {
  return api.get(`${BASE}/fornitori/form-defaults/`)
}

// Scopo: i valori che il form di un cliente NUOVO propone (oggi il tipo di
// garanzia, dal parametro GARANZIA_TIPO_PROPOSTO letto dal DB come lo legge il
// DEFAULT della colonna).
export function getClienteFormDefaults() {
  return api.get(`${BASE}/clienti/form-defaults/`)
}

// Scopo: le forniture non chiuse che un soggetto ha gia' con l'azienda di
// lavoro: il form di un cliente nuovo chiede se l'indirizzo vale anche per loro.
export function listAltreFornitureCliente(soggettoId) {
  return api.get(`${BASE}/clienti/altre-forniture/`, { params: { soggetto_id: soggettoId } })
}

export function createCliente(payload) {
  return api.post(`${BASE}/clienti/`, payload)
}

export function updateCliente(clienteId, payload) {
  return api.patch(`${BASE}/clienti/${clienteId}/`, payload)
}

// Scopo: il reseller del cliente (brief-db-reseller §6.5). Il picker: i
// reseller dell'azienda del billing account del cliente, accesi e non
// ritirati (`{results: [{id, codice, descrizione}]}`).
export function lookupResellersCliente(clienteId) {
  return api.get(`${BASE}/clienti/${clienteId}/reseller/lookup/`)
}

// Scopo: da' il reseller al cliente (`null` lo toglie): il DB scrive la
// famiglia intera del billing account e risponde quanti ne ha cambiati.
export function assegnaResellerCliente(clienteId, resellerId) {
  return api.post(`${BASE}/clienti/${clienteId}/reseller/`, { reseller_id: resellerId })
}

// Lista utility "guidate da emittente" per un BA esistente.
// Refactor operatore-emittenti, sez. 3 del WIP. Ritorna utility ammesse
// per il ruolo del soggetto del BA filtrate sull'emittente associato +
// parametri override (is_personalizzata_per_ef, soglie, arrotondamento).
// ruolo: 'CL' (cliente) | 'FO' (fornitore) | 'GE' (gestore).
export function listUtilitiesPerBillingAccount(billingAccountId, ruolo) {
  return api.get(`${BASE}/billing-account/${billingAccountId}/utilities/`, {
    params: { ruolo },
  })
}

// --- Fornitori ---

export function listFornitori(params = {}) {
  return api.get(`${BASE}/fornitori/`, { params })
}

// Scopo: Export CSV/Excel della lista fornitori (DEF-1).
//        `params` accetta gli stessi filtri del list endpoint
//        (search/stato_fornitore_id/order_*) + obbligatorio
//        `formato` ('csv' | 'xlsx'). Risposta come Blob per download
//        diretto. Errori: 422 se >10.000 righe (caller deve gestire).
export function exportFornitori(params = {}) {
  return api.get(`${BASE}/fornitori/export/`, {
    params,
    responseType: 'blob',
  })
}

export function getFornitore(id) {
  return api.get(`${BASE}/fornitori/${id}/`)
}

export function createFornitore(payload) {
  return api.post(`${BASE}/fornitori/`, payload)
}

export function updateFornitore(fornitoreId, payload) {
  return api.patch(`${BASE}/fornitori/${fornitoreId}/`, payload)
}

// --- Vettori (T13: la nascita dalla madre del DB, `anagrafiche.fn_crea_vettore`) ---

export function listVettori(params = {}) {
  return api.get(`${BASE}/vettori/`, { params })
}

// Scopo: Export CSV/Excel della lista vettori (blob: niente useApiHandler).
export function exportVettori(params = {}) {
  return api.get(`${BASE}/vettori/export/`, { params, responseType: 'blob' })
}

export function getVettore(id) {
  return api.get(`${BASE}/vettori/${id}/`)
}

export function createVettore(payload) {
  return api.post(`${BASE}/vettori/`, payload)
}

export function updateVettore(id, payload) {
  return api.patch(`${BASE}/vettori/${id}/`, payload)
}

// --- Reseller (brief-db-reseller §6.5 punto 4: la nascita dalla madre del DB,
//     `anagrafiche.fn_crea_reseller`, per l'azienda di lavoro; il ritiro con
//     `obsoleto_dal` nella PATCH) ---

export function listResellers(params = {}) {
  return api.get(`${BASE}/resellers/`, { params })
}

// Scopo: Export CSV/Excel della lista reseller (blob: niente useApiHandler).
export function exportResellers(params = {}) {
  return api.get(`${BASE}/resellers/export/`, { params, responseType: 'blob' })
}

export function getReseller(id) {
  return api.get(`${BASE}/resellers/${id}/`)
}

export function createReseller(payload) {
  return api.post(`${BASE}/resellers/`, payload)
}

export function updateReseller(id, payload) {
  return api.patch(`${BASE}/resellers/${id}/`, payload)
}

// --- Contatti ruolo ---

export function listRuoloContatti(ruoloId, params = {}) {
  return api.get(`${BASE}/ruoli/${ruoloId}/contatti/`, { params })
}

export function createRuoloContatto(ruoloId, payload) {
  return api.post(`${BASE}/ruoli/${ruoloId}/contatti/`, payload)
}

export function updateRuoloContatto(ruoloId, contattoId, payload) {
  return api.patch(`${BASE}/ruoli/${ruoloId}/contatti/${contattoId}/`, payload)
}

export function deleteRuoloContatto(ruoloId, contattoId) {
  return api.delete(`${BASE}/ruoli/${ruoloId}/contatti/${contattoId}/`)
}

export function rendiPredefinitoRuoloContatto(ruoloId, contattoId) {
  return api.post(`${BASE}/ruoli/${ruoloId}/contatti/${contattoId}/predefinito/`, {})
}

// --- Conti bancari ruolo ---

export function listRuoloContiBancari(ruoloId, params = {}) {
  return api.get(`${BASE}/ruoli/${ruoloId}/conti-bancari/`, { params })
}

export function createRuoloContoBancario(ruoloId, payload) {
  return api.post(`${BASE}/ruoli/${ruoloId}/conti-bancari/`, payload)
}

export function updateRuoloContoBancario(ruoloId, cbId, payload) {
  return api.patch(`${BASE}/ruoli/${ruoloId}/conti-bancari/${cbId}/`, payload)
}

export function deleteRuoloContoBancario(ruoloId, cbId) {
  return api.delete(`${BASE}/ruoli/${ruoloId}/conti-bancari/${cbId}/`)
}

// --- Indirizzi ruolo ---

export function listRuoloIndirizzi(ruoloId, params = {}) {
  return api.get(`${BASE}/ruoli/${ruoloId}/indirizzi/`, { params })
}

// Il picker dei tipi di indirizzo del ruolo salvato; con `istanza_utility_id`
// quello della sua istanza (la chiave su cui il DB giudica il tipo gia' presente).
export function listRuoloTipiIndirizzo(ruoloId, params = {}) {
  return api.get(`${BASE}/ruoli/${ruoloId}/indirizzi/tipi/`, { params })
}

export function createRuoloIndirizzo(ruoloId, payload) {
  return api.post(`${BASE}/ruoli/${ruoloId}/indirizzi/`, payload)
}

export function updateRuoloIndirizzo(ruoloId, indirizzoId, payload) {
  return api.patch(`${BASE}/ruoli/${ruoloId}/indirizzi/${indirizzoId}/`, payload)
}

// «Copia come…» (R-1): copia un indirizzo in altri tipi, tutto o niente.
// Corpo `{ tipi_indirizzo_codice_interno: [...] }`, risposta `{ ids }`.
export function copiaSoggettoIndirizzo(soggettoId, indirizzoSoggettoId, tipi) {
  return api.post(`${BASE}/soggetti/${soggettoId}/indirizzi/${indirizzoSoggettoId}/copia/`,
    { tipi_indirizzo_codice_interno: tipi })
}

// Le due copie verso il RUOLO portano la chiave di destinazione
// (brief-db-copia-indirizzo-destinazione, D-1): `istanzaUtilityId` e' il
// servizio su cui nasce la copia, `null` il ruolo. La sorgente e' una riga del
// ruolo (in qualunque sua chiave) oppure, col gemello, una riga del soggetto.
export function copiaRuoloIndirizzo(ruoloId, indirizzoId, tipi, istanzaUtilityId = null) {
  return api.post(`${BASE}/ruoli/${ruoloId}/indirizzi/${indirizzoId}/copia/`,
    { tipi_indirizzo_codice_interno: tipi, istanza_utility_id: istanzaUtilityId ?? null })
}

export function copiaSoggettoIndirizzoSuRuolo(ruoloId, indirizzoSoggettoId, tipi, istanzaUtilityId = null) {
  return api.post(`${BASE}/ruoli/${ruoloId}/indirizzi-soggetto/${indirizzoSoggettoId}/copia/`,
    { tipi_indirizzo_codice_interno: tipi, istanza_utility_id: istanzaUtilityId ?? null })
}

// La «modifica» di un indirizzo del ruolo: il BE cancella e riscrive in UNA
// transazione, gemello di `replaceSoggettoIndirizzo`. Due richieste
// (DELETE + POST) non bastano: l'obbligatorio cancellato da solo e' rifiutato.
export function replaceRuoloIndirizzo(ruoloId, indirizzoId, payload) {
  return api.put(`${BASE}/ruoli/${ruoloId}/indirizzi/${indirizzoId}/`, payload)
}

export function deleteRuoloIndirizzo(ruoloId, indirizzoId) {
  return api.delete(`${BASE}/ruoli/${ruoloId}/indirizzi/${indirizzoId}/`)
}

// --- Ruoli config resolver ---

export function getConfigResolver(tipoRuoloCodice) {
  return api.get(`${BASE}/ruoli/${tipoRuoloCodice}/config-resolver/`)
}
