// Costanti dominio vendite condivise FE.
// Mantenere allineate con `apps/vendite/services/_approvazioni_prezzo_constants.py`
// (BE) e con i seed DB (`config.stati_doc_preventivi`,
// `config.azioni_processo`).

import { aspettoAzione } from '../core/aspettoAzioni'
import { SORGENTE_CODES } from '../documenti/constants'

// Stati di workflow approvazione prezzo applicabili al campo
// `vendite.preventivi_righe.stato_approvazione_prezzo` (ENUM nativo
// `config.stato_approvazione_prezzo`).
export const STATO_APPROVAZIONE = Object.freeze({
  PENDING: 'PENDING',
  APPROVED: 'APPROVED',
  REJECTED: 'REJECTED',
})

// Stato di emissione di una riga di commessa
// (`vendite.commesse_attivita.stato_emissione`, CHECK
// `chk_commesse_attivita_stato_emissione` — verificato sul DB 2026-07-29).
// NON_EMESSA = ancora lavorabile; EMESSA = ha generato la sua
// `attivita_fatturabili` ed e' in viaggio verso la fattura; ANNULLATA = riga
// manuale tolta dal giro senza cancellarla (il valore che TUTTE le porte verso
// fattura e cockpit gia' filtrano, cfr. brief-annullamento-righe-manuali-commessa).
// ⚠️ Gemello cromatico in `core/utils/severity.js` (`STATO_EMISSIONE_ATTIVITA_MAP`):
// le due liste vanno tenute allineate a mano — `core/` non puo' importare da un
// dominio, quindi la derivazione automatica non e' praticabile.
export const STATO_EMISSIONE_ATTIVITA = Object.freeze({
  NON_EMESSA: 'NON_EMESSA',
  EMESSA: 'EMESSA',
  ANNULLATA: 'ANNULLATA',
})

// Esito di esecuzione dentro un lotto di fatturazione. UN vocabolario per DUE
// livelli — `fatturazione_lotti_fatture.stato_esecuzione` (la fattura prodotta)
// e `fatturazione_lotti_gruppi.stato_esecuzione` (il documento preso in carico,
// che una fattura può non essere mai diventata): la D-2 di
// `brief-db-esito-gruppo-lotto` tiene i due CHECK identici, perché «due colonne
// che rispondono alla stessa domanda a due livelli non possono parlare due
// lingue».
// ⚠️ Specchio, non autorità: a enforcare sono `chk_lotti_gruppi_stato_esecuzione`
// e `chk_fatturazione_lf_stato_esecuzione`. Vive qui per la stessa ragione degli
// altri enum del file — un typo non romperebbe niente a runtime: la riga
// smetterebbe di accendersi e la lista sembrerebbe semplicemente sana.
// ⛔ `null` NON è un valore di questo vocabolario: significa «nessuno l'ha
// detto» — il documento non è stato tentato in quel lotto — e NON «è andata
// bene». Chi rende deve tenere distinti i due casi.
// ⚠️ Gemello cromatico in `core/utils/severity.js`
// (`STATO_ESECUZIONE_LOTTO_MAP`), da tenere allineato a mano: `core/` non può
// importare da un dominio.
export const STATO_ESECUZIONE_LOTTO = Object.freeze({
  PENDING: 'PENDING',
  RUNNING: 'RUNNING',
  COMPLETED: 'COMPLETED',
  ERRORE: 'ERRORE',
  // ⭐ Solo sul livello DOCUMENTO (2026-09-08): l'operatore ha tolto questo
  // documento dal giro. Una FATTURA non lo può avere — quando un documento
  // esce, la sua bozza viene cancellata e la riga di ponte sparisce.
  ESCLUSO: 'ESCLUSO',
})

// Le schede del drawer del lotto (`LottoDrawer`), per `value` dei `Tabs`.
// ⭐ Vivono qui e non nel template perché sono un CONTRATTO fra due sedi: il
// template le dichiara, e `scegliRamoBanner` (la funzione pura del banner)
// decide su QUALE atterra il link del lotto fermo. Scritte a mano in entrambe,
// una rinomina lascerebbe la pagina SENZA PANNELLO e senza errore — il caso
// dei tab condizionali di frontend-standards §Pattern Tab-View.
export const LOTTO_SCHEDE = Object.freeze({
  DOCUMENTI: 'fatture',
  PRESI_IN_CARICO: 'gruppi',
  TASK: 'task',
  SEGNALAZIONI: 'segnalazioni',
  STORIA: 'storia',
})

// Natura della riga di commessa (`commesse_attivita.tipo_movimento`): filtro
// della lista attivita' e colonna «Movimento».
// ⚠️ Specchio, non autorita': a enforcare e' il CHECK
// `chk_commesse_attivita_tipo_movimento`. Vive qui per la stessa ragione degli
// altri enum di questo file — un typo in un literal non romperebbe niente a
// runtime: filtrerebbe zero righe e la lista sembrerebbe semplicemente vuota.
export const TIPO_MOVIMENTO_ATTIVITA = Object.freeze({
  NORMALE: 'NORMALE',
  RETTIFICA: 'RETTIFICA',
  ONERE: 'ONERE',
})

// Stato di approvazione di una riga di commessa
// (`vendite.commesse_attivita.stato_approvazione`). Gemello dell'asse
// emissione qui sopra — stessa avvertenza: la mappa cromatica vive in
// `core/utils/severity.js` (`STATO_APPROVAZIONE_ATTIVITA_MAP`) e va tenuta
// allineata a mano. ⚠️ NON confondere con `STATO_APPROVAZIONE` (PENDING/
// APPROVED/REJECTED): quello e' il workflow di approvazione PREZZO.
export const STATO_APPROVAZIONE_ATTIVITA = Object.freeze({
  BOZZA: 'BOZZA',
  APPROVATA: 'APPROVATA',
  RIFIUTATA: 'RIFIUTATA',
})

// Il codice che il frontend CHIEDE nel cambio stato di una versione di listino
// (l'attivazione): e' lo stato del documento, `config.stati_doc_listino_versioni`.
// ⚠️ A video non va lui ma lo stato visibile, qui sotto.
export const STATO_VERSIONE_LISTINO = Object.freeze({
  ATTIVA: 'ATTIVA',
})

// Lo stato VISIBILE di una versione di listino (`stato_visibile` nella risposta
// del backend): lo calcola il DB dalle date
// (`vendite.fn_listino_versione_stato_visibile`). Colore ed etichetta nel core:
// `statoVersioneListinoSeverity`, `etichettaStatoVersioneListino`.
export const STATO_VISIBILE_VERSIONE_LISTINO = Object.freeze({
  IN_BOZZA: 'IN_BOZZA',
  FUTURA: 'FUTURA',
  IN_VIGORE: 'IN_VIGORE',
  FINITA: 'FINITA',
})

// Le `action_key` dei passaggi manuali della versione di listino (meta della
// matrice `config.transizioni_stati_listino_versioni`), come arrivano in
// `azioni_permesse`. Oggi uno solo: BOZZA -> ATTIVA.
export const PASSAGGI_VERSIONE_LISTINO = Object.freeze({
  ATTIVA: 'attiva',
})

// I codici del registro delle azioni di riga (`useAzioneRiga`) per i verbi
// della versione di listino: il registro dice QUALI colonne della riga portano
// il motivo del verbo spento. ⚠️ Non sono le `action_key` di
// `PASSAGGI_VERSIONE_LISTINO` qui sopra (quelle dicono se il passaggio e'
// permesso): due vocabolari, due costanti.
export const AZIONE_RIGA_VERSIONE_LISTINO = Object.freeze({
  ATTIVA: 'ATTIVA_VERSIONE_LISTINO',
  ELIMINA: 'ELIMINA_VERSIONE_LISTINO',
  CHIUDI: 'CHIUDI_VERSIONE_LISTINO',
  // Le scritture dentro la versione (brief-db-stati-documento-dal-vocabolario
  // §6.27, §6.28): fuori dalla bozza nessuna, col motivo del DB.
  AGGIUNGI_RIGA: 'AGGIUNGI_RIGA_LISTINO',
  VARIA_PREZZI: 'VARIA_PREZZI_LISTINO',
  PREZZI_BUNDLE: 'PREZZI_BUNDLE_LISTINO',
  PERIODICITA_KIT: 'PERIODICITA_KIT_LISTINO',
})

// Le azioni di riga di una RIGA di listino (superficie
// `vendite.vw_listini_righe_azioni`): la modifica (ed eliminazione) e la
// rettifica, ognuna col suo motivo.
export const AZIONE_RIGA_RIGA_LISTINO = Object.freeze({
  MODIFICA: 'MODIFICA_RIGA_LISTINO',
  RETTIFICA: 'RETTIFICA_RIGA_LISTINO',
})

// Le frecce «sposta su» / «sposta giu'» delle righe di preventivo, ordine, DDT
// e reso (registro `config.azioni_riga`, `SALI_RIGA_*` / `SCENDI_RIGA_*`;
// brief-db-righe-documento-posizione-descrizione-note §14.4): il registro dice
// quali colonne della vista di dettaglio portano il motivo della freccia
// spenta. Le riceve `RigheMasterDetailTable` (`azioniSposta`).
export const AZIONE_RIGA_SPOSTA = Object.freeze({
  PREVENTIVO: Object.freeze({ su: 'SALI_RIGA_PREVENTIVO', giu: 'SCENDI_RIGA_PREVENTIVO' }),
  ORDINE: Object.freeze({ su: 'SALI_RIGA_ORDINE', giu: 'SCENDI_RIGA_ORDINE' }),
  DDT: Object.freeze({ su: 'SALI_RIGA_DDT', giu: 'SCENDI_RIGA_DDT' }),
  RESO: Object.freeze({ su: 'SALI_RIGA_RESO', giu: 'SCENDI_RIGA_RESO' }),
})

// «Conferma la vendita» a un cliente sospeso, su ordine e bolla, e «fai
// ripartire la conferma per mail» di un ordine del negozio (registro
// `config.azioni_riga`, 32 … 34). Le usa `useVenditaAzioni`.
export const AZIONE_RIGA_VENDITA = Object.freeze({
  CONFERMA_ORDINE: 'CONFERMA_VENDITA_ORDINE',
  CONFERMA_DDT: 'CONFERMA_VENDITA_DDT',
  RIPARTI_MAIL: 'RIPARTI_CONFERMA_MAIL_ORDINE',
})
// Chi conferma la vendita: la stessa azione, su ordine e bolla.
export const AZIONE_CONFERMA_VENDITA = 'emetti_ordine'

// Codici azione di processo (`config.azioni_processo.permission_codename`).
// Usati con `auth.isActionAllowed(...)` per gating UI lato FE.
export const PRICING_ACTIONS = Object.freeze({
  OVERRIDE: 'prezzo_override_manuale',
  APPROVE: 'approva_prezzo_override',
})

// Azione «Invia a commessa» quando il blob la NEGA (`can_push_commessa` false
// + motivo): la forma del pulsante, uguale per DDT e ordine — cambia solo la
// `label_key` del dominio. Si passa a `useEntityCapabilities().azioneNegata`.
// ⭐ Icona e colore dalla mappa del verbo: negato o no, e' lo stesso pulsante.
export const AZIONE_PUSH_COMMESSA = Object.freeze({
  key: 'push_commessa',
  severity: aspettoAzione('push_commessa').severity,
  icon: aspettoAzione('push_commessa').icona,
})

// ⛔ `STATO_PREVENTIVO` RITIRATA il 2026-11-15 (brief-db-stati-documento-dal-
//    vocabolario FE-G3 e simmetria del 2026-11-14): il drawer riconosce
//    emissione, accettazione e annullo dal verbo (`key`) e lo smistamento da
//    `in_smistamento` della capability; il codice non ha piu' lettori. ⚠️ Non
//    e' la `STATO_PREVENTIVO` di `core/constants.js` (gli esiti della pratica).

// Destinazione effettiva di smistamento riga preventivo
// (`config.nature_vendita.destinazione_tipo`, natura NULL = pregresso →
// COMMESSA lato DB). Guida il ROUTING di "Smista selezionate" nel
// PreventiviSmistamentoDialog: merce → ordine, servizi → commessa.
// ⭐ I valori sono codici di `config.sorgenti` (FK dal 2026-10-19,
//    brief-db-grammatica-unica-documenti lotto 2b): si leggono da
//    `SORGENTE_CODES`, non si riscrivono. Le chiavi dicono il ramo.
export const DESTINAZIONE_SMISTAMENTO = Object.freeze({
  ORDINE: SORGENTE_CODES.ORDINE_VENDITA,
  COMMESSA: SORGENTE_CODES.COMMESSA,
})

// Stato autorevole di smistamento riga preventivo (colonna derivata
// `stato_smistamento` di `vw_preventivi_smistamento_righe`). RESIDUA = non
// smistata (unica selezionabile); A_ORDINE = stato finale ramo merce;
// IN_COMMESSA/EMESSA_AF/FATTURATA = progressivi ramo commessa.
export const STATO_SMISTAMENTO = Object.freeze({
  RESIDUA: 'RESIDUA',
  A_ORDINE: 'A_ORDINE',
  IN_COMMESSA: 'IN_COMMESSA',
  EMESSA_AF: 'EMESSA_AF',
  FATTURATA: 'FATTURATA',
})

// ⛔ `STATO_CONTRATTO` RITIRATA il 2026-11-15 (brief-db-stati-documento-dal-
//    vocabolario FE-C1 … FE-C4, FE-G2): lucchetto, azioni, banner e campo
//    `valido_al` leggono la capability (chiavi `can_edit_*`, `key` del verbo,
//    marche dello stato); il codice non ha piu' lettori.

// Stati della testata di commessa (`vendite.stati_commessa.codice_interno`)
// che il frontend NOMINA: solo l'annullo, che passa dalla conferma dei legami
// (brief-db-annullo-a-valle-riapre-a-monte). Le altre azioni di stato
// arrivano data-driven dalle capability e non si nominano qui.
// ⚠️ Femminile, a differenza dei documenti (ANNULLATO): e' il codice del DB.
export const STATO_COMMESSA = Object.freeze({
  ANNULLATA: 'ANNULLATA',
})

// La natura del legame del lettore dei legami (`vendite.fn_documento_legami`),
// che la finestra di conferma dell'annullo distingue: CONSUMO e PROVENIENZA si
// riaprono, ANNULLO si annulla con il documento (gli oneri della commessa).
// ⛔ Il documento che si annulla e l'origine del legame NON si nominano qui:
// sono codici di `config.sorgenti`, cioe' `SORGENTE_CODES` di
// `documenti/constants` (dal 2026-10-19, grammatica unica: lotto 2a il
// documento, `DOCUMENTO_LEGAMI` ritirato; lotto 2b l'origine, `ORIGINE_LEGAME`
// ritirato).
export const NATURA_LEGAME = Object.freeze({
  CONSUMO: 'CONSUMO',
  PROVENIENZA: 'PROVENIENZA',
  ANNULLO: 'ANNULLO',
})

// Forma di un contratto, DERIVATA (non persistita) da `contratti.listino_id`:
// con un listino di riferimento o interamente negoziato. La emette il backend
// nel contesto pricing (`ContrattiRepository.resolve_contesto_pricing_contratto`,
// campo `forma`) e la ricava allo stesso modo il form della testata. Una sede
// per i due drawer che la leggono (regola del 2, 2026-10-04).
export const FORMA_CONTRATTO = Object.freeze({
  CON_LISTINO: 'con_listino',
  SENZA_LISTINO: 'senza_listino',
})

// Mappa stato→modalita'-PDF di contratti e preventivi ora DATA-DRIVEN via
// capability `pdf` di `fn_available_actions_{contratto,preventivo}`
// (`config.stati_doc_{contratti,preventivi}.pdf_mode`), consumata da
// `EntityPdfButton`: niente piu' liste di stati hardcoded qui.

// Chiave nel meta della pratica APPROVAZIONE_PREZZO che linka la riga
// preventivo target. Coerente col BE
// `_approvazioni_prezzo_constants.META_KEY_RIGA_PREVENTIVO_ID`.
export const META_KEY_RIGA_PREVENTIVO_ID = 'riga_preventivo_id'

// Tipi eccezione su `vendite.contratti_righe.tipo_eccezione` (ENUM nativo
// `vendite.tipo_eccezione_contratto`). Refactor modalita 2026-05-15.
// `DA_LISTINO` non e' un valore della colonna ma una pseudo-origine
// derivata in `fn_contratto_righe_preview` per righe del listino senza
// eccezioni — usata lato FE come marker.
// `ADESIONE` (G-0-ter, 2026-10-29): l'articolo del listino al prezzo del
// listino, senza prezzo sulla riga; e' anche l'origine della sua riga di lista.
export const TIPO_ECCEZIONE = Object.freeze({
  OVERRIDE: 'OVERRIDE',
  ESCLUSIONE: 'ESCLUSIONE',
  AGGIUNTA: 'AGGIUNTA',
  ADESIONE: 'ADESIONE',
  DA_LISTINO: 'DA_LISTINO',
})

// I verbi che una riga del contratto ammette: la colonna `azioni` di
// `vendite.fn_contratto_righe_preview` (capability di riga, §12.5 delle linee
// guida SQL; brief-db-liste-righe-documento D-8.4). Il DB dice QUALI valgono
// per la riga, il drawer li rende: SOVRASCRIVI_PREZZO e MODIFICA sono il click
// sulla riga, gli altri voci del menu.
export const AZIONE_RIGA_CONTRATTO = Object.freeze({
  SOVRASCRIVI_PREZZO: 'SOVRASCRIVI_PREZZO',
  ESCLUDI: 'ESCLUDI',
  MODIFICA: 'MODIFICA',
  RIPRISTINA_LISTINO: 'RIPRISTINA_LISTINO',
  RIPRISTINA_ARTICOLO: 'RIPRISTINA_ARTICOLO',
  RIMUOVI: 'RIMUOVI',
  // L'ADESIONE (`20261029-39`): sulla riga del listino «aderisci», sulla riga
  // aderita «rimuovi adesione» (torna una riga del listino, non addebitata).
  ADERISCI: 'ADERISCI',
  RIMUOVI_ADESIONE: 'RIMUOVI_ADESIONE',
})

// Tipi erogazione su `vendite.contratti_righe.tipo_erogazione` (vocabolario
// `config.erogazioni_fonti`). Il form delle righe mostra quelli che il DB
// dichiara per l'articolo (`fn_documento_riga_erogazioni`), ORARIO compreso.
export const TIPO_EROGAZIONE = Object.freeze({
  CANONE: 'CANONE',
  UNA_TANTUM: 'UNA_TANTUM',
  ORARIO: 'ORARIO',
  CONSUMO: 'CONSUMO',
})

// Fonti quantita su `vendite.contratti_righe.fonte_quantita_attesa`
// (obbligatoria su ogni riga che non e' un'ESCLUSIONE). ⛔ Quali coppie
// (erogazione, fonte) una riga puo' avere NON si scrive qui: lo dice il DB
// dall'articolo (`vendite.fn_documento_riga_erogazioni`, letta dal form delle
// righe), dal 2026-10-07 (brief-db-offerta-emissione-ed-erogazione B-R4).
// ⛔ DERIVATA_COMPONENTI non c'e' piu' (I-D1, 2026-10-21): il vocabolario del DB
// (`config.erogazioni_fonti`) ha le quattro fonti qui sotto.
// `DURATA` (G-9, `20261029-32`): la quantita' la conta il sistema dai giorni o
// dai mesi del periodo; `CANONE/MANUALE` e' ritirata, MANUALE resta per ORARIO
// e CONSUMO.
export const FONTE_QUANTITA_ATTESA = Object.freeze({
  FISSA: 'FISSA',
  MANUALE: 'MANUALE',
  TIMESHEET: 'TIMESHEET',
  LETTURE: 'LETTURE',
  DURATA: 'DURATA',
})

// Come si addebitano i canoni (`generazione_canone`, CHECK del DB sulle due
// testate e sulle righe; F-7, 2026-10-29): anticipati, all'inizio del periodo,
// o normali, a periodo finito. Sulla riga vuota = «come la testata».
export const GENERAZIONE_CANONE = Object.freeze({
  INIZIO_PERIODO: 'INIZIO_PERIODO',
  FINE_PERIODO: 'FINE_PERIODO',
})

// I due modi del dialog della data documento (`NumerazioneDataDialog`).
// ⭐ Qui e non dentro il componente: `defineProps` non puo' riferire una
//    costante dichiarata nello scope di `<script setup>` (viene issata fuori),
//    e senza un `validator` un refuso nel valore ricadrebbe in SILENZIO sul
//    modo `NUMERA` — la direzione pericolosa, in cui il dialog di creazione
//    pretende una data e annuncia «niente da numerare» su lotti che non
//    esistono ancora.
export const MODO_DATA_DOCUMENTO = Object.freeze({
  // Si sta per numerare: data obbligatoria, e confermare puo' SPOSTARE le date
  // dei documenti (e rigenerarne le scadenze).
  NUMERA: 'numera',
  // Si stanno per creare i lotti: data FACOLTATIVA — vuota vuol dire «la
  // decide la politica del registro», che non e' «oggi».
  CREAZIONE: 'creazione',
})

// Le colonne della testata che `PreventiviForm` MOSTRA, per
// `useTestataDocumento` (brief-db-testata-dopo-emissione, R-FE-3): la testata
// e' modificabile se almeno una di queste e' aperta nella capability.
// ⚠️ Deve dire gli stessi campi del form: lo presidia
// `campiFormTestata.spec.js`. `competenza_mese` e `fatturazione_immediata` non
// ci sono: si scelgono accettando (dialog di accettazione), non dal form.
export const CAMPI_FORM_TESTATA_PREVENTIVO = Object.freeze([
  'emittente_fiscale_id',
  'billing_account_id',
  'istanza_utility_id',
  'utility_id',
  'valuta_id',
  'termine_pagamento_id',
  'validita_dal',
  'validita_al',
])

// Le colonne della testata del contratto che il form cambia DOPO la bozza,
// per `useTestataDocumento`: i tre riferimenti dell'atto (Q1). ⚠️ Scelta di
// interfaccia, dichiarata: `valido_al`, che il DB apre in ATTIVO, si cambia
// dal dialog «Cessa contratto» e non dal form; in bozza il form e' tutto
// aperto e i suoi campi leggono `isLocked` come prima.
export const CAMPI_FORM_TESTATA_CONTRATTO = Object.freeze([
  'codice_cig',
  'codice_cup',
  'codice_commessa',
])

// L'azione di processo che apre e chiude la correzione di una fattura numerata
// (`config.azioni_processo`); la stessa che il BE dichiara in `post_permission`.
export const AZIONE_CORREGGI_FATTURA = 'correggi_fattura_numerata'

// L'azione di processo di «Dichiara inviata» (`config.azioni_processo`, area
// fatturazione, pericolosa); la stessa che il BE dichiara in `post_permission`.
export const AZIONE_DICHIARA_INVIATE = 'dichiara_fatture_inviate'

// Da dove arriva un ordine (ENUM `config.canale_origine`), nell'ordine del filtro.
// Il canale dell'operatore e' la norma: a video non si segnala.
export const CANALE_OPERATORE = 'ADMIN'
export const CANALI_ORIGINE = Object.freeze([CANALE_OPERATORE, 'SHOP', 'PORTALE'])
