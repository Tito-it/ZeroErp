## 📘 Documentazione Concettuale – Funzione `script.fn_get_snapshot_as_of`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.storico_set_storicizza](/dbzero/config/tabelle/storico_set_storicizza) — il registro dello storico: la classe E dei documenti
>
> Approfondimento funzioni:
>
> * [script.fn_get_record_id_as_of](/dbzero/script/funzioni/fn_get_record_id_as_of) — la gemella: l'id della versione invece del contenuto
> * [script.trgfn_storico_generic](/dbzero/script/funzioni/trgfn_storico_generic) — il trigger che scrive le versioni
>
> Guide:
>
> * [Storicizzazione delle tabelle](/guide/storicizzazione-tabelle) — il modello delle versioni e le funzioni di consultazione

---

### 🎯 Scopo Principale

`script.fn_get_snapshot_as_of` restituisce il contenuto di una riga com'era in un dato istante: la versione dello storico
valida in quel momento e, se manca, la riga di oggi, tranne che per i documenti.

È la lettura alla data che la guida dello storico raccomanda; oggi la usano solo i test.

---

### La versione valida è quella aperta nell'istante chiesto

Chi chiama dice lo schema e il nome della tabella madre, l'id della riga, il nome della colonna che nella tabella di
storico porta quell'id, e l'istante. La tabella di storico ha lo stesso nome della madre, nello schema `storico`. Fra le
versioni della riga vale quella nata prima o nell'istante e chiusa dopo, o ancora aperta; a parità, la più recente.

L'istante è un `timestamptz`: un istante preciso, che non dipende dal fuso della sessione.

---

### Senza versione: la riga di oggi, ma non per un documento

Se nessuna versione è valida nell'istante, la funzione restituisce la riga di oggi della madre, senza la chiave `id`.
Una riga che non esiste dà un risultato vuoto.

⭐ Una tabella in **classe E** del registro dello storico (i documenti, che si storicizzano dall'emissione) non ripiega:
senza una versione valida, in quell'istante il documento non era un fatto (in bozza, o non ancora nato), e il risultato
è vuoto.

---

### ⚠️ Che cosa oggi non copre

* **Non distingue le madri omonime.** La lettura della versione cerca solo l'id della riga, senza `origine_schema`. Una
  tabella di storico condivisa da due madri omonime di schemi diversi (i DDT, gli ordini e le loro righe, d'acquisto e di
  vendita) porta le versioni di entrambe: chiedendo un ordine di vendita si può avere la versione dell'ordine d'acquisto
  con lo stesso id. Lo schema chiesto serve solo al ripiego sulla riga di oggi e ai messaggi. Il filtro su
  `origine_schema`, come quello di `script.trgfn_storico_generic`, è deciso e non ancora fatto.
* **Nessun lettore di produzione**: nessun oggetto del database né il backend la chiama; la chiamano due test.

---

### Codici errore

* `E_QUERY_FAILED_SCHEMA_TABLE` — la tabella di storico non esiste o non ha la colonna indicata.
* `E_QUERY_FAILED` — la lettura della versione o quella della riga di oggi falliscono; il contesto porta l'errore
  originale e il suo SQLSTATE.

---

### Test

* `db/pgtap/storico/test-storico-dall-emissione-v1.sql` — un documento in bozza senza versioni dà un risultato vuoto, non
  la riga di oggi (21); una tabella di classe C senza versioni dà la riga di oggi (22).
* `db/pgtap/config/test-stradario-riclassificazione-unico.sql` — dopo una riclassificazione, la via letta a un istante di
  prima porta il valore di prima (7).

---

### Note di migrazione

* 2026-09-20 — l'istante passa da `timestamp`, che il corpo rivestiva col fuso della sessione, a `timestamptz`.

---

{% include-markdown "signature-core.md" %}
