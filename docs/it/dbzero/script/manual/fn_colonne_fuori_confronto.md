## 📘 Documentazione Concettuale – Funzione `script.fn_colonne_fuori_confronto`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_colonne_tecniche](/dbzero/script/funzioni/fn_colonne_tecniche) — le tecniche, la prima metà dell'elenco
> * [script.fn_audit_summary](/dbzero/script/funzioni/fn_audit_summary) — il diff dell'audit, che lascia fuori le stesse colonne
> * [script.trgfn_storico_generic](/dbzero/script/funzioni/trgfn_storico_generic) — lo storico, quando è montato `BEFORE`
>
> Guide:
>
> * [Linee guida trigger](/linee-guida-trigger) — un `BEFORE` che confronta la riga toglie le colonne fuori dal confronto
> * [Storicizzazione delle tabelle](/guide/storicizzazione-tabelle) — niente versione se la riga non cambia

---

### 🎯 Scopo Principale

`script.fn_colonne_fuori_confronto` dice quali colonne di una tabella restano fuori quando si confronta la riga di prima
con quella nuova per decidere se è cambiata: le tecniche più le colonne generate della tabella.

La leggono i guard `BEFORE` che confrontano la riga (passando la tabella del trigger), lo storico quando è montato
`BEFORE`, e il diff dell'audit.

---

### Perché le generate

In un trigger `BEFORE UPDATE` la riga nuova porta le colonne generate ancora vuote, e la riga di prima col valore
salvato: confrontate intere sembrano cambiare sempre, e un salvataggio identico verrebbe rifiutato. Una generata deriva
dalle altre colonne della riga, quindi lasciarla fuori non nasconde nessun cambio vero: se cambia la colonna da cui
deriva, il confronto lo vede.

La regola vale anche per la tabella che oggi non ha generate: la prima che si aggiunge non rompe i guard.

---

### Una tabella che non c'è dà le sole tecniche

Se la tabella passata non esiste, o non è una tabella, il risultato sono le sole tecniche, senza errore. Il diff
dell'audit se ne serve quando la madre di una versione non esiste più.

---

### Codici errore

Nessuno.

---

### Test

* `db/pgtap/script/test-colonne-fuori-confronto-v1.sql` — su una tabella con una generata: le tecniche più la generata;
  senza generate o su un oggetto che non è una tabella, le sole tecniche (3-5). Sui due guard generici delle righe, un
  salvataggio identico passa e il cambio della colonna da cui la generata deriva è rifiutato (6-9). Tre presidi sulla
  forma: le funzioni del ritiro leggono la funzione, nessun corpo cerca le generate da sé, nessuna funzione montata
  `BEFORE` toglie le sole tecniche (10-12).
* `db/pgtap/storico/test-audit-summary-colonne-generate-v1.sql` — il diff dell'audit non mostra la generata, e la mostra
  quando la madre non esiste.

---

### Note di migrazione

* 2026-12-01 — nasce al posto dei confronti che i guard scrivevano ciascuno a modo suo, con le generate scritte a mano o
  cercate da sé.

---

{% include-markdown "signature-core.md" %}
