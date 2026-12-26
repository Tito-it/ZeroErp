## 📘 Documentazione Concettuale – Funzione `script.fn_doc_lock_montaggi`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_doc_lock_regola](/dbzero/script/funzioni/fn_doc_lock_regola) — la grammatica degli argomenti
> * [script.fn_doc_lock_colonna_bloccata](/dbzero/script/funzioni/fn_doc_lock_colonna_bloccata) — la decisione
> * [script.fn_doc_colonna_ferma_dal_montaggio](/dbzero/script/funzioni/fn_doc_colonna_ferma_dal_montaggio) — la domanda di una capability per una colonna
> * [vendite.trgfn_doc_righe_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_righe_lock_fuori_bozza) — il blocco delle righe, che legge
> * [vendite.trgfn_doc_testata_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_testata_lock_fuori_bozza) — il blocco della testata, che legge
> * [dbops.fn_trigger_argomenti](/dbzero/dbops/funzioni/fn_trigger_argomenti) — gli argomenti di un trigger come elenco di testi
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — fuori dalla bozza il documento è fermo

---

### 🎯 Scopo Principale

È il lettore del montaggio: dice quali blocchi «si tocca solo in bozza» sono montati su una tabella, e che regola dicono i loro argomenti.

---

### ⭐ Blocco e capability leggono lo stesso dato

Un documento fuori bozza ha poche colonne che si cambiano ancora, e solo in certi stati (per esempio la promessa di consegna delle righe d'ordine confermato). Queste eccezioni stanno negli argomenti del trigger. Il blocco le legge da lì quando qualcuno scrive; una capability le legge da lì, attraverso questa funzione, per spegnere il pulsante prima che il blocco rifiuti.

Se la capability tenesse una sua lista degli stati, al primo stato nuovo le due liste risponderebbero in modo diverso: il pulsante acceso su un gesto che il database rifiuta, o spento su uno che accetterebbe.

---

### 🧩 I quattro pezzi, e perché sono quattro

| Pezzo | Che cosa fa | Chi lo usa |
| --- | --- | --- |
| `script.fn_doc_lock_regola` | **la grammatica**: dagli argomenti alla regola | i due blocchi, il lettore |
| `script.fn_doc_lock_colonna_bloccata` | **la decisione**: in questo stato, quale di queste colonne non si cambia? | i due blocchi, le capability |
| `script.fn_doc_lock_montaggi` | **il lettore**: i blocchi di una tabella, ciascuno con la sua regola | le capability |
| `script.fn_doc_colonna_ferma_dal_montaggio`, `script.fn_doc_riga_modificabile`, `script.fn_doc_testata_in_stato` | **le domande delle capability**: questa colonna, questa riga intera, questa testata, in questo stato | le check di dominio e le capability dei documenti |

Leggere lo stesso dato non basta: anche il significato degli argomenti e la regola sarebbero scritti due volte, nel trigger e nel lettore. Per questo grammatica e decisione stanno in due funzioni che il trigger stesso chiama.

---

### Che cosa restituisce

Una riga per trigger, in ordine di nome, con la regola che i suoi argomenti dicono. Solo i trigger che scattano: un trigger disabilitato non ferma niente, e non deve spegnere niente.

---

### Test

* `db/pgtap/script/test-doc-lock-montaggio-v1.sql` — grammatica, decisione, lettore su ogni blocco montato, e la promessa di consegna di un ordine vero, dove capability e blocco dicono la stessa cosa.

---

### Note di migrazione

* 2026-10-10 — nasce con la testata ferma dopo l'emissione.

---

{% include-markdown "signature-core.md" %}
