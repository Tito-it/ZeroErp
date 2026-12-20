## 📘 Documentazione Concettuale – Funzione `script.fn_scope_note_ef_perimetro`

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
> * [script.fn_get_emittenti_scope_pk_ids](/dbzero/script/funzioni/fn_get_emittenti_scope_pk_ids) — il perimetro dell'operatore, che la policy le passa
> * [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — il confronto dell'azienda col perimetro, a cui ogni ramo chiede
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — l'azienda della testata a cui la nota è appesa
> * [script.fn_scope_note_magazzino_ef_perimetro](/dbzero/script/funzioni/fn_scope_note_magazzino_ef_perimetro) — lo stesso smistamento per le note di magazzino
> * [script.fn_scope_note_cliente_perimetro](/dbzero/script/funzioni/fn_scope_note_cliente_perimetro) — lo smistamento per la veste `CLIENTE`
>
> Guide:
>
> * [Righe del documento](/guide/righe-del-documento) — le note del documento
> * [Linee guida SQL — §10 RLS](/linee-guida-sql#10-row-level-security-rls)

---

### 🎯 Scopo Principale

Lo smistatore delle note di vendita per l'operatore: l'azienda del documento a cui la nota è appesa sta nel perimetro
di chi guarda?

`vendite.note` è partizionata per tipo di documento, e le policy delle partizioni non valgono quando si legge dal
padre: senza una policy sua, il padre aggirerebbe quelle delle partizioni. Questa funzione è la regola della policy
del padre: dal tipo della nota sceglie il modo con cui trovare l'azienda della testata, lo stesso che usa la policy
della partizione, e la confronta col perimetro.

---

### Un ramo per ogni partizione

| Tipo della nota | L'azienda si cerca |
| --- | --- |
| `PREVENTIVO` | sul preventivo |
| `ORDINE_VENDITA` | sull'ordine |
| `DDT_VENDITA` | sul DDT |
| `CONTRATTO` | sul contratto |
| `FATTURA` | sulla fattura |
| `OFFERTA_COMMERCIALE` | sull'offerta |
| `ATTIVITA` | sull'attività fatturabile |
| `RESO_VENDITA` | sul reso |
| qualunque altro | nessuno: la nota non si vede |

I rami parlano i codici dei tipi di documento del catalogo, che sono anche i confini delle partizioni; i modi del
risolutore restano i suoi.

---

### ⛔ L'`ELSE false` è la riga che conta

Un tipo di nota senza ramo rende quelle note **invisibili** dal padre, non visibili a tutti, e nemmeno il super admin
le vede. Quando nasce una partizione nuova si aggiunge il ramo: il test confronta i rami coi confini delle partizioni
e lo ricorda.

---

### Il perimetro arriva già calcolato

Il perimetro dell'operatore non dipende dalla nota: la policy lo calcola una volta per istruzione con
`script.fn_get_emittenti_scope_pk_ids`, in una sottoquery, e lo passa qui. Per ogni nota restano la ricerca
dell'azienda della testata e il confronto. Qui, come per ogni operatore, `NULL` vuol dire tutte le aziende (il super
admin) e un elenco vuoto nessuna.

---

### Test

* `db/pgtap/rls/test-rls-note-padre.sql` — ogni confine di partizione ha il suo ramo, e dal padre si vede quello che
  si vede dalla partizione.
* `db/pgtap/script/test-scope-ef-perimetro-una-volta-per-istruzione-v1.sql` — la forma della policy: il perimetro in
  una sottoquery, calcolato una volta per istruzione.

---

### Note di migrazione

* 2026-10-21 — prende il posto di `fn_scope_note_ef_whitelist`, che ricalcolava il perimetro a ogni nota letta.
* 2026-10-25 — i rami passano ai codici dei tipi di documento del catalogo.
* 2026-12-08 — nasce il ramo delle note del reso.

---

{% include-markdown "signature-core.md" %}
