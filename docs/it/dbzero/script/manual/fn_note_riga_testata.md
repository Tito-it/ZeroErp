## 📘 Documentazione Concettuale – Funzione `script.fn_note_riga_testata`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.note](/dbzero/vendite/tabelle/note) — le note dei documenti di vendita
>
> Approfondimento funzioni:
>
> * [script.trgfn_note_validate_generic](/dbzero/script/funzioni/trgfn_note_validate_generic) — il validatore delle note, che la chiama
> * [dbops.fn_trigger_lettura_ammessa](/dbzero/dbops/funzioni/fn_trigger_lettura_ammessa) — chi può chiedere una lettura da proprietario
>
> Guide:
>
> * [Le righe del documento di vendita](/guide/righe-del-documento) — le note di riga

---

### 🎯 Scopo Principale

Dice a quale documento appartiene la riga su cui si sta scrivendo una nota.

Il validatore la usa per rifiutare una nota agganciata alla riga di un altro documento.

---

### ⭐ La risposta non dipende da chi guarda

Legge coi diritti del proprietario. Con gli occhi di chi scrive, una riga che non vede sembrerebbe inesistente, e il
validatore darebbe un motivo sbagliato.

Per non diventare un modo di leggere qualunque tabella, non accetta nomi: riceve il trigger che la chiama, e tabella e
colonna le ricava dal suo montaggio. Risponde solo ai validatori delle note.

---

### Tre risposte

* Il documento della riga.
* Nessun documento: la riga non esiste.
* Montaggio sbagliato, col motivo: il trigger nomina una tabella o una colonna che non c'è. L'errore lo sceglie il
  trigger.

---

### Codici errore

* `E_DBOPS_CHIAMATA_NON_VALIDA`: chi chiama non è un validatore delle note.

---

### Test

* `db/pgtap/vendite/test-note-riga-testata-v1.sql` — la nota sulla riga giusta, su quella di un altro documento e su
  quella di un'altra azienda.

---

{% include-markdown "signature-core.md" %}
