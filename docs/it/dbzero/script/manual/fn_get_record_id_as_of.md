## 📘 Documentazione Concettuale – Funzione `script.fn_get_record_id_as_of`

> **Ultimo aggiornamento**: 21 dicembre 2026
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
`storico`. Conta solo la versione dello schema chiesto (`origine_schema`): una tabella di storico può essere condivisa da
due madri omonime. Vale la versione nata prima o nell'istante e chiusa dopo, o ancora aperta; a parità, la più recente. La regola
è la stessa di `script.fn_get_snapshot_as_of`.

---

### ⚠️ Che cosa oggi non copre

* **Nessun lettore**: nessun oggetto del database, né il backend, né l'interfaccia la chiama: solo un test.

---

### Codici errore

* `E_QUERY_FAILED_SCHEMA_TABLE` — la tabella di storico non esiste o non ha la colonna indicata.
* `E_QUERY_FAILED` — la lettura fallisce; il contesto porta l'errore originale e il suo SQLSTATE.

---

### Test

* `db/pgtap/storico/test-storico-origine-schema-v1.sql` — due documenti omonimi con lo stesso id danno ognuno la sua
  versione; uno schema senza versioni non ne dà nessuna; la colonna che la tabella di storico non ha.

---

### Note di migrazione

* 2026-09-20 — l'istante passa da `timestamp`, che il corpo rivestiva col fuso della sessione, a `timestamptz`.
* 2026-12-21 — la versione si cerca anche per `origine_schema`; `E_QUERY_FAILED_SCHEMA_TABLE` nomina la tabella di
  storico, che è quella che manca.

---

{% include-markdown "signature-core.md" %}
