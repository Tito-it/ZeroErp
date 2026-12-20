## 📘 Documentazione Concettuale – Funzione `script.fn_scope_note_cliente_perimetro`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.note](/dbzero/vendite/tabelle/note) — il padre partizionato delle note, a cui serve lo smistamento
>
> Approfondimento funzioni:
>
> * [script.fn_get_identita_ba_perimetro](/dbzero/script/funzioni/fn_get_identita_ba_perimetro) — i conti della veste `CLIENTE`, che la policy le passa
> * [script.fn_scope_ba_perimetro](/dbzero/script/funzioni/fn_scope_ba_perimetro) — il confronto del conto col perimetro, a cui ogni ramo chiede
> * [script.fn_resolve_controparte_ba_id](/dbzero/script/funzioni/fn_resolve_controparte_ba_id) — il conto della testata a cui la nota è appesa
> * [script.fn_scope_note_ef_perimetro](/dbzero/script/funzioni/fn_scope_note_ef_perimetro) — lo stesso smistamento per l'operatore
>
> Guide:
>
> * [Righe del documento](/guide/righe-del-documento) — le note del documento e quelle che si stampano
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — le vesti e i loro perimetri

---

### 🎯 Scopo Principale

Lo smistatore delle note di vendita per la veste `CLIENTE`: la nota è appesa a un documento di un conto della veste
che guarda?

`vendite.note` è partizionata per tipo di documento, e le policy delle partizioni non valgono quando si legge dal
padre: il padre ha una policy sua, e questa funzione è la sua regola per il cliente. Dal tipo della nota sceglie come
trovare il conto della testata, con lo stesso modo che usa la policy della partizione, e lo confronta con i conti della
veste.

---

### Il cliente vede le note di fatture e ordini

| Tipo della nota | Il conto si cerca sulla testata |
| --- | --- |
| `FATTURA` | della fattura |
| `ORDINE_VENDITA` | dell'ordine |
| qualunque altro | nessuno: la nota non si vede |

Il cliente vede soltanto i documenti che riceve, e fra le note soltanto quelle che si stampano: la condizione «da
stampare» la mette la policy, non questa funzione.

---

### ⛔ L'`ELSE false` è la riga che conta

Un tipo di nota senza ramo rende quelle note **invisibili** al cliente, non visibili. Quando il cliente dovrà vedere
le note di un altro documento, si aggiunge il ramo, con il modo della partizione.

---

### Il perimetro arriva già calcolato

I conti della veste non dipendono dalla nota: la policy li calcola una volta per istruzione con
`script.fn_get_identita_ba_perimetro`, in una sottoquery, e li passa qui. Per ogni nota restano la ricerca del conto
della testata e il confronto. Un perimetro `NULL` o vuoto vuol dire nessun conto, e nessuna nota.

---

### Test

* `db/pgtap/script/test-fn-resolve-controparte-ba-id-v1.sql` — il conto della testata, per fatture e ordini, anche
  dal padre delle note.
* `db/pgtap/script/test-scope-ef-perimetro-una-volta-per-istruzione-v1.sql` — la forma della policy: il perimetro in
  una sottoquery, calcolato una volta per istruzione.

---

### Note di migrazione

* 2026-10-25 — i rami parlano i codici dei tipi di documento del catalogo (`ORDINE_VENDITA` al posto del vecchio
  codice della partizione).
* 2026-12-04 — il confronto passa dal soggetto ai conti della veste, che è per azienda.

---

{% include-markdown "signature-core.md" %}
