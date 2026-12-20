## 📘 Documentazione Concettuale – Funzione `script.fn_get_record_id_as_of`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_get_snapshot_as_of](/dbzero/script/funzioni/fn_get_snapshot_as_of) — la gemella: il contenuto della versione, col ripiego sulla riga di oggi
>
> Guide:
>
> * [Storicizzazione delle tabelle](/guide/storicizzazione-tabelle) — il modello delle versioni e le funzioni di consultazione

---

### 🎯 Scopo Principale

`script.fn_get_record_id_as_of` restituisce l'id della versione dello storico valida in un dato istante per una riga:
l'id della riga nella tabella di storico, non quello della riga originale.

Cerca solo nello storico: senza una versione valida il risultato è vuoto, senza ripiego sulla riga di oggi.

---

### La versione valida è quella aperta nell'istante chiesto

Chi chiama dice lo schema e il nome della tabella madre, l'id della riga, il nome della colonna che nella tabella di
storico porta quell'id, e l'istante (`timestamptz`). La tabella di storico ha lo stesso nome della madre, nello schema
`storico`. Vale la versione nata prima o nell'istante e chiusa dopo, o ancora aperta; a parità, la più recente. La regola
è la stessa di `script.fn_get_snapshot_as_of`.

---

### ⚠️ Che cosa oggi non copre

* **Non distingue le madri omonime.** La lettura cerca solo l'id della riga, senza `origine_schema`, e lo schema chiesto
  serve solo ai messaggi. Su una tabella di storico condivisa da due madri omonime (i DDT, gli ordini e le loro righe,
  d'acquisto e di vendita) può restituire la versione dell'altra madre con lo stesso id. Il filtro su `origine_schema` è
  deciso e non ancora fatto.
* **Nessun lettore**: nessun oggetto del database, né il backend, né l'interfaccia, né un test la chiama.

---

### Codici errore

* `E_QUERY_FAILED_SCHEMA_TABLE` — la tabella di storico non esiste o non ha la colonna indicata.
* `E_QUERY_FAILED` — la lettura fallisce; il contesto porta l'errore originale e il suo SQLSTATE.

---

### Test

Nessun file pgTAP la chiama.

---

### Note di migrazione

* 2026-09-20 — l'istante passa da `timestamp`, che il corpo rivestiva col fuso della sessione, a `timestamptz`.

---

{% include-markdown "signature-core.md" %}
