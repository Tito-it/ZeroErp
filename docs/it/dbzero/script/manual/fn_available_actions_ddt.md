## 📘 Documentazione Concettuale – Funzione `script.fn_available_actions_ddt`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — il documento
> * [config.stati_doc_ddt](/dbzero/config/tabelle/stati_doc_ddt) — il vocabolario degli stati: i significati, il PDF, la nota di stato
> * [config.transizioni_stati_ddt](/dbzero/config/tabelle/transizioni_stati_ddt) — la matrice dei passaggi
>
> Approfondimento funzioni:
>
> * [script.fn_doc_azioni_permesse](/dbzero/script/funzioni/fn_doc_azioni_permesse) — i passaggi manuali che l'utente può fare dallo stato corrente
> * [script.fn_check_ddt_emittibile](/dbzero/script/funzioni/fn_check_ddt_emittibile) — i motivi che spengono l'emissione
> * [vendite.fn_ddt_push_diagnosi](/dbzero/vendite/funzioni/fn_ddt_push_diagnosi) — la fonte unica del push verso la commessa, letta una volta
> * [script.fn_check_ddt_rendibile](/dbzero/script/funzioni/fn_check_ddt_rendibile) — se dalla bolla si genera un reso
> * [script.fn_doc_testata_in_stato](/dbzero/script/funzioni/fn_doc_testata_in_stato) — che cosa della testata si modifica nello stato
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — il ciclo di vita della bolla
> * [Modello del documento di vendita](/guide/modello-documento-di-vendita#6-chi-puo-il-permesso-sul-passaggio) — chi può: il permesso sul passaggio
> * [Linee guida SQL](/linee-guida-sql) — §12: la capability e le sue regole

---

### 🎯 Scopo Principale

La capability della bolla di vendita per il dettaglio dell'API: quali passaggi di stato proporre, quali spegnere e perché, se la bolla si manda alla commessa o genera un reso, e che cosa si può ancora modificare.

È il lato lettura del guard dei passaggi della bolla: legge la stessa matrice e le stesse check, così il pulsante non promette ciò che il database rifiuterà.

---

### Le azioni vengono dalla matrice, filtrate dal permesso

Le azioni sono i passaggi **manuali** della matrice dallo stato corrente, letti da `script.fn_doc_azioni_permesse`: righe vive, `manuale`, con `action_key` e `label_key` nel `meta`.

Un passaggio che porta un'azione di processo sulla sua riga della matrice (l'emissione chiede `emetti_ddt`) si **nasconde** a chi non ha l'azione. Uno stato che non lo permette, invece, **spegne** l'azione e dice perché: l'azione resta nell'elenco con `enabled` falso e il primo motivo (`reason`, `reason_key`).

Ogni azione porta anche la destinazione col suo codice e la sua descrizione leggibile, se chiede conferma e l'aspetto. Le azioni sono in ordine di destinazione, come le ordina il vocabolario.

---

### I motivi, per destinazione

* Verso lo stato di **emissione**: i motivi di `script.fn_check_ddt_emittibile`, la stessa check del guard; il primo diventa `reason`, e l'elenco intero va in `reasons`.
* Verso le altre destinazioni: se il passaggio nel `meta` chiede le righe e la bolla non ha righe attive, il motivo è `DOCUMENTO_SENZA_RIGHE`.

---

### Il push verso la commessa, in una lettura

Se la bolla si può mandare alla commessa, alle azioni si aggiunge `push_commessa`, accesa e con conferma; la chiave `can_push_commessa` dice lo stesso, col suo motivo quando è falsa.

La risposta viene da **una** lettura di `vendite.fn_ddt_push_diagnosi`, la stessa da cui deriva l'elenco delle bolle da mandare: il flag è vero se almeno una riga non ha motivo, quindi coincide per costruzione con ciò che il push farà. Se è falso, il motivo segue una precedenza: prima la riga già instradata (`DDT_GIA_INVIATO`), poi quella già fatturata (`DDT_GIA_FATTURATO`), poi il motivo di rango più basso della diagnosi (la bolla si fattura dall'ordine, è di solo trasporto, la merce è in viaggio), e per il resto `DDT_NON_PUSHABILE`.

La diagnosi guarda le sole righe attive.

---

### Il reso, dalla stessa check del guard

`can_genera_reso`, col primo motivo e i suoi valori, viene da `script.fn_check_ddt_rendibile`, la check da cui il guard del reso rifiuta: vero su una bolla consegnata che non è un trasferimento. Il drawer accende «Genera reso» da qui, non dallo stato.

---

### Che cosa dice, oltre alle azioni

* `can_change_state` — vero se c'è almeno un passaggio di stato, anche spento: la barra compare per mostrare il pulsante grigio col suo motivo. Il push non conta.
* `can_edit_testata` e `non_editable_fields` — dal montaggio del lucchetto di testata, letto da `script.fn_doc_testata_in_stato`. Il cliente è fermo, anche in bozza, solo se un vincolo lo tiene (la bolla nasce da un ordine o da un reso, o evade già righe d'ordine): lo dice `vendite.fn_ddt_vincoli_cliente`, la stessa funzione del guard.
* `can_edit_righe`, `can_edit_indirizzi` — se righe e indirizzi si scrivono nello stato, dal lucchetto montato sulle rispettive tabelle.
* `pdf` — che cosa offre il pulsante della stampa nello stato.
* `stato_info_key` — la nota che lo stato dichiara nel suo `meta`.
* `stato_codice` — il codice interno dello stato corrente.

Restituisce `NULL` se la bolla non esiste o non è visibile a chi legge: la funzione gira coi permessi del chiamante, sotto la sicurezza di riga.

---

### ⛔ Si pianifica una volta

La funzione porta l'impostazione che le fa usare un piano generico: chiama con un parametro la diagnosi del push, una funzione che si incorpora in una query grande, e in modo automatico il piano veniva rifatto a ogni chiamata.

⚠️ È una proprietà che non si vede nel corpo: una ricreazione della funzione che non la ripete la perde, senza errore e con gli stessi risultati.

---

### ⚠️ Che cosa oggi non copre

* `reasons` porta l'elenco dei motivi solo verso l'emissione, quando ci sono; altrove vale nullo, anche quando l'azione è spenta per mancanza di righe, invece di un elenco (vuoto o col motivo). Nelle capability di ordine, preventivo, contratto e offerta `reasons` è sempre un elenco.
* Verso l'emissione il motivo «senza righe» non si aggiunge: la precedenza fra i motivi cambia da documento a documento, quindi il primo motivo mostrato non segue una regola comune.
* `can_change_state` conta anche le azioni spente, come la regola delle capability chiede; commessa e lotto contano solo quelle accese e il preventivo non emette la chiave: la stessa chiave ha tre significati fra i documenti.

---

### Test

* `db/pgtap/script/test-fn-available-actions-ddt-reason-catch-all-v1.sql` — il push: la bolla mandabile, le righe già instradate o fatturate, la precedenza su una bolla annullata, i motivi di ripiego.
* `db/pgtap/script/test-available-actions-requires-righe-v1.sql` — il motivo «senza righe».
* `db/pgtap/script/test-fn-check-ddt-emittibile-v1.sql` — i motivi dell'emissione.
* `db/pgtap/script/test-fn-available-actions-pdf-v1.sql` — il blocco `pdf` per stato.
* `db/pgtap/vendite/test-ddt-stati-dal-vocabolario-v1.sql` — gli stati letti dal vocabolario.
* `db/pgtap/script/test-plan-cache-mode-piano-generico-v1.sql` — il piano generico.

---

### Note di migrazione

* 2026-07-09 — nasce, sul modello della capability dell'ordine.
* 2026-09-21 — il push passa da quattro letture a una sola della diagnosi.
* 2026-10-10 — testata e colonne ferme lette dal montaggio del lucchetto; entra il piano generico.
* 2026-10-11 — il cliente fermo solo quando un vincolo lo tiene; entra `can_edit_indirizzi`.
* 2026-10-25 — l'emissione chiede l'azione `emetti_ddt` e si nasconde a chi non l'ha.
* 2026-10-27 — i passaggi permessi arrivano da `script.fn_doc_azioni_permesse`.
* 2026-12-06 — `non_editable_fields` comprende le regole condizionali che valgono per il documento.

---

{% include-markdown "signature-core.md" %}
