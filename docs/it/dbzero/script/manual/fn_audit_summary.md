## 📘 Documentazione Concettuale – Funzione `script.fn_audit_summary`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [dbops.audit_sources](/dbzero/dbops/tabelle/audit_sources) — le sorgenti dell'audit: quale tabella di storico, quale colonna porta la riga
>
> Approfondimento viste:
>
> * [script.vw_audit_sources](/dbzero/script/views/vw_audit_sources) — le sorgenti attive, come le legge l'interfaccia
>
> Approfondimento funzioni:
>
> * [script.fn_colonne_fuori_confronto](/dbzero/script/funzioni/fn_colonne_fuori_confronto) — le colonne che il diff lascia fuori
> * [script.trgfn_storico_generic](/dbzero/script/funzioni/trgfn_storico_generic) — il trigger che scrive le versioni
>
> Guide:
>
> * [Audit e tracciabilità](/guide/audit-e-tracciabilita) — il registro delle modifiche visto dall'amministrazione
> * [Storicizzazione delle tabelle](/guide/storicizzazione-tabelle) — le versioni, le tabelle di storico condivise, `origine_schema`

---

### 🎯 Scopo Principale

`script.fn_audit_summary` dice che cosa è cambiato in una versione dello storico rispetto alla versione precedente della
stessa riga: l'elenco dei campi cambiati, ciascuno col valore di prima e quello di dopo, e una frase neutra col loro
numero.

La chiama il backend per ogni riga del registro delle modifiche dell'amministrazione: il calcolo si fa quando qualcuno
legge, e lo storico non porta nessuna colonna in più.

---

### La versione si trova dalla sorgente, non dal nome della tabella

Chi chiama passa il **codice** della sorgente e l'id della **versione** (non l'id della riga originale). La sorgente si
cerca fra quelle attive di `dbops.audit_sources`, che dicono in quale tabella di storico leggere e quale colonna porta l'id
della riga originale. Le versioni della stessa riga si mettono in fila per `valid_from` (a parità, per id), e la
precedente è quella che viene subito prima.

La prima versione di una riga non ha una precedente: il diff mostra allora tutti i campi, col valore di prima vuoto.

---

### Il diff copre i campi aggiunti, tolti e cambiati

Il confronto passa su tutti i campi presenti nell'una o nell'altra versione: un campo comparso dopo una modifica della
tabella esce col valore di prima vuoto, uno sparito col valore di dopo vuoto. Due valori vuoti non sono un cambio. I campi
escono in ordine alfabetico.

La frase è solo «N modifiche»: la frase localizzata la compone chi mostra il registro, e il nome dei campi resta quello
della colonna.

---

### ⭐ Fuori dal diff: le colonne tecniche e le generate della madre

Restano fuori le colonne che `script.fn_colonne_fuori_confronto` dice fuori dal confronto per la tabella madre:

* le **tecniche**, che il database riscrive a ogni salvataggio, e che farebbero sembrare cambiata una riga salvata
  identica;
* le **generate**: una versione scritta da un trigger `BEFORE` le porta vuote, una scritta `AFTER` calcolate, e fra le due
  non c'è un cambio. Derivano dalle altre colonne, che il diff mostra.

La madre si ricava dalla versione: lo schema da `origine_schema`, il nome dalla tabella di storico, che ha il nome della
madre. Se la madre non esiste più, restano fuori le sole tecniche. `data_insert` e `user_insert` restano nel diff: nessun
trigger le riscrive, e un loro cambio è un cambio vero.

---

### ⚠️ Che cosa oggi non copre

* **La versione precedente non distingue la madre.** Una tabella di storico può essere condivisa fra due madri omonime di
  schemi diversi (per esempio gli ordini d'acquisto e di vendita). La fila delle versioni si fa sull'id della riga, senza
  `origine_schema`: su una tabella condivisa la «versione precedente» può essere una versione dell'altra madre con lo
  stesso id, e il diff confronta due righe diverse. Oggi le sorgenti dell'audit puntano a tabelle di storico non
  condivise, ma nessun vincolo di `dbops.audit_sources` lo impone.

---

### Codici errore

* `E_AUDIT_SUMMARY_PARAM_NON_VALIDO` — il codice della sorgente è vuoto, o l'id della versione è vuoto o non positivo.
* `E_AUDIT_SOURCE_NON_TROVATO` — il codice non è una sorgente attiva.
* `E_AUDIT_SNAPSHOT_NON_TROVATO` — la versione non esiste nella tabella di storico della sorgente.

---

### Test

* `db/pgtap/script/test-fn-audit-summary.sql` — i rifiuti sui parametri, la sorgente e la versione inesistenti, la forma
  della risposta su una versione esistente.
* `db/pgtap/storico/test-audit-summary-colonne-tecniche-v1.sql` — due versioni diverse solo nelle tecniche danno
  «0 modifiche»; un cambio di `user_insert` esce, col valore di prima e quello di dopo.
* `db/pgtap/storico/test-audit-summary-colonne-generate-v1.sql` — due versioni diverse solo nella generata danno
  «0 modifiche»; il cambio della colonna da cui deriva esce da solo; con una madre che non esiste la generata torna nel
  diff.

---

### Note di migrazione

* 2026-04-29 — nasce per spostare nel database il diff che l'interfaccia calcolava da sé.
* 2026-11-29 — le colonne escluse si leggono da `script.fn_colonne_tecniche`: `data_insert` e `user_insert` tornano nel
  diff.
* 2026-12-01 — le colonne escluse si leggono da `script.fn_colonne_fuori_confronto`, con le generate della madre.

---

{% include-markdown "signature-core.md" %}
