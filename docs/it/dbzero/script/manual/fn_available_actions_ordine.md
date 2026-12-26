## 📘 Documentazione Concettuale – Funzione `script.fn_available_actions_ordine`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — il documento
> * [config.stati_doc_ordini](/dbzero/config/tabelle/stati_doc_ordini) — il vocabolario degli stati: i significati, il PDF, la nota di stato
> * [config.transizioni_stati_ordini](/dbzero/config/tabelle/transizioni_stati_ordini) — la matrice dei passaggi
>
> Approfondimento funzioni:
>
> * [script.fn_doc_azioni_permesse](/dbzero/script/funzioni/fn_doc_azioni_permesse) — i passaggi manuali che l'utente può fare dallo stato corrente
> * [vendite.trgfn_ordini_guard_transizione](/dbzero/vendite/funzioni/trgfn_ordini_guard_transizione) — il guard che rifiuta il passaggio, con le stesse check
> * [script.fn_check_ordine_annullabile](/dbzero/script/funzioni/fn_check_ordine_annullabile), [script.fn_check_ordine_confermabile](/dbzero/script/funzioni/fn_check_ordine_confermabile), [script.fn_check_prezzi_autorizzati](/dbzero/script/funzioni/fn_check_prezzi_autorizzati) — i motivi che spengono annullo e conferma
> * [vendite.fn_list_ordini_da_pushare](/dbzero/vendite/funzioni/fn_list_ordini_da_pushare) — quando l'ordine si manda alla commessa
> * [script.fn_check_ordine_data_consegna_confermata](/dbzero/script/funzioni/fn_check_ordine_data_consegna_confermata) — quando si sposta la data di consegna confermata
> * [script.fn_check_ordine_evadibile](/dbzero/script/funzioni/fn_check_ordine_evadibile) — quando si genera la bolla di evasione
> * [script.fn_doc_testata_in_stato](/dbzero/script/funzioni/fn_doc_testata_in_stato) — che cosa della testata si modifica nello stato
>
> Guide:
>
> * [Gestione ordini](/guide/gestione-ordini) — il ciclo di vita dell'ordine
> * [Modello del documento di vendita](/guide/modello-documento-di-vendita#6-chi-puo-il-permesso-sul-passaggio) — chi può: il permesso sul passaggio
> * [Linee guida SQL](/linee-guida-sql) — §12: la capability e le sue regole

---

### 🎯 Scopo Principale

La capability dell'ordine di vendita per il dettaglio dell'API: quali passaggi di stato proporre, quali spegnere e perché, se l'ordine si manda alla commessa o genera una bolla, se si sposta la data di consegna confermata, e che cosa si può ancora modificare.

È il lato lettura: il passaggio lo valida, all'esecuzione, il guard dell'ordine, che legge la stessa matrice e le stesse check.

---

### Le azioni vengono dalla matrice, filtrate dal permesso

Le azioni sono i passaggi **manuali** della matrice dallo stato corrente, letti da `script.fn_doc_azioni_permesse`: righe vive, `manuale`, con `action_key` e `label_key` nel `meta`.

Un passaggio che porta un'azione di processo sulla sua riga della matrice (per esempio l'annullo dell'ordine confermato) si **nasconde** a chi non ha l'azione. Uno stato che non lo permette, invece, **spegne** l'azione e dice perché: l'azione resta nell'elenco con `enabled` falso, il primo motivo (`reason`, `reason_key`) e l'elenco intero (`reasons`).

Ogni azione porta anche la destinazione col suo codice e la sua descrizione leggibile, se chiede conferma e l'aspetto. Le azioni sono in ordine di destinazione, come le ordina il vocabolario.

---

### I motivi, per destinazione

I motivi si sommano, in quest'ordine:

1. verso lo stato **d'annullo**: i motivi di `script.fn_check_ordine_annullabile`;
2. verso lo stato di **emissione** (la conferma): i motivi di `script.fn_check_ordine_confermabile` e, solo dallo stato iniziale, quelli dei prezzi non autorizzati (`script.fn_check_prezzi_autorizzati`). Il prezzo vale solo dalla bozza, come nel guard: il rientro nello stato confermato da una evasione è automatico e non conferma niente di nuovo;
3. su qualunque passaggio che nel `meta` chiede le righe, se l'ordine non ha righe attive: il motivo `DOCUMENTO_SENZA_RIGHE`.

Quali stati sono l'iniziale, l'emissione e l'annullo lo dice il vocabolario, non il codice dello stato.

---

### Il push verso la commessa

`push_commessa` non è un passaggio di stato: si aggiunge in coda alle azioni, accesa e con conferma, quando l'ordine ha almeno una riga da mandare secondo `vendite.fn_list_ordini_da_pushare`, la stessa lettura del push. Vale anche dopo la spedizione: la fatturazione alla conferma non dipende dall'evasione.

Quando non si propone, `can_push_commessa` è falso e il motivo segue una precedenza: l'ordine è nello stato iniziale, è annullato, si fattura dalla bolla e non dalla conferma, ha righe già instradate, ha righe già fatturate, o non ha righe da mandare. «Già fatturato» si legge dall'attività della commessa emessa, non dallo stato dell'ordine.

---

### La data di consegna confermata

Dopo la conferma le righe non si toccano più, salvo la data di consegna confermata, che si sposta finché c'è merce da evadere. `can_edit_data_consegna_confermata`, col motivo, la chiave e i valori:

* nello stato iniziale è falso col motivo `ORDINE_IN_BOZZA`: in bozza la data si scrive modificando la riga;
* negli altri stati viene da `script.fn_check_ordine_data_consegna_confermata`, che legge gli stati ammessi dal montaggio del lucchetto delle righe d'ordine.

---

### La bolla di evasione

`can_genera_ddt`, col primo motivo e i suoi valori, viene da `script.fn_check_ordine_evadibile`, la stessa check da cui il verbo che genera la bolla rifiuta. Il drawer accende «Genera bolla» da qui, non da una lista di stati sua.

---

### Che cosa dice, oltre alle azioni

* `can_change_state` — vero se c'è almeno un passaggio di stato, anche spento: la barra compare per mostrare il pulsante grigio col suo motivo. Il push non conta: un ordine senza passaggi ma da mandare alla commessa ha `can_change_state` falso e `push_commessa` fra le azioni.
* `can_edit_testata` e `non_editable_fields` — dal montaggio del lucchetto di testata, letto da `script.fn_doc_testata_in_stato`, comprese le colonne di una regola condizionale che vale per questo ordine.
* `can_edit_righe`, `can_edit_indirizzi` — se righe e indirizzi si scrivono nello stato, dal lucchetto montato sulle rispettive tabelle.
* `pdf` — che cosa offre il pulsante della stampa nello stato.
* `stato_info_key` — la nota che lo stato dichiara nel suo `meta`.
* `stato_codice` — il codice interno dello stato corrente.

Restituisce `NULL` se l'ordine non si legge: il «non trovato» lo dà il backend.

---

### ⚠️ Che cosa oggi non copre

* Il motivo «senza righe» porta il codice `E_ORDINE_CONFERMA_SENZA_RIGHE`; nel contratto lo stesso motivo ha il codice vuoto e nel preventivo un altro codice. Anche la precedenza fra i motivi cambia da documento a documento, quindi il primo motivo mostrato non segue una regola comune.
* `can_change_state` conta anche le azioni spente, come la regola delle capability chiede; commessa e lotto contano solo quelle accese e il preventivo non emette la chiave: la stessa chiave ha tre significati fra i documenti.

---

### Test

* `db/pgtap/script/test-fn-available-actions-ordine-v1.sql`, `db/pgtap/script/test-fn-available-actions-ordine-v2.sql` — le azioni per stato, il push e i suoi motivi.
* `db/pgtap/vendite/test-ordine-al-modello-v1.sql` — l'ordine sul modello del documento: la matrice, il permesso sul passaggio, la capability.
* `db/pgtap/vendite/test-ordine-stati-dal-vocabolario-v1.sql` — gli stati letti dal vocabolario.
* `db/pgtap/script/test-available-actions-requires-righe-v1.sql` — il motivo «senza righe».
* `db/pgtap/vendite/test-data-consegna-confermata-lock-vivo-v1.sql` — la data di consegna confermata dal montaggio del lucchetto.
* `db/pgtap/vendite/test-push-list-gia-inviato-v1.sql` — le righe già instradate.

---

### Note di migrazione

* 2026-06-05 — nasce, con le azioni lette dalla matrice dei passaggi; il vecchio flag della conferma diventa un'azione.
* 2026-07-10 — il push vale anche dopo la spedizione; il motivo «già evaso» lascia il posto a «già fatturato», letto dall'attività della commessa.
* 2026-09-24 — «Conferma» spento finché un prezzo non è autorizzato.
* 2026-10-10 — testata e colonne ferme lette dal montaggio del lucchetto; entra la data di consegna confermata.
* 2026-10-11 — entra `can_edit_indirizzi`.
* 2026-10-27 — i passaggi permessi arrivano da `script.fn_doc_azioni_permesse`, col permesso sul passaggio.
* 2026-12-06 — `non_editable_fields` comprende le regole condizionali che valgono per il documento.

---

{% include-markdown "signature-core.md" %}
