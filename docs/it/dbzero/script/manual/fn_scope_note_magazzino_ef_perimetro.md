## 📘 Documentazione Concettuale – Funzione `script.fn_scope_note_magazzino_ef_perimetro`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.note](/dbzero/magazzino/tabelle/note) — il padre partizionato delle note, a cui serve lo smistamento
>
> Approfondimento funzioni:
>
> * [script.fn_get_emittenti_scope_pk_ids](/dbzero/script/funzioni/fn_get_emittenti_scope_pk_ids) — il perimetro dell'operatore, che la policy le passa
> * [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — il confronto dell'azienda col perimetro, a cui ogni ramo chiede
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — l'azienda della testata a cui la nota è appesa
> * [script.fn_scope_note_ef_perimetro](/dbzero/script/funzioni/fn_scope_note_ef_perimetro) — lo stesso smistamento per le note di vendita
>
> Guide:
>
> * [Gestione magazzino](/guide/gestione-magazzino)
> * [Linee guida SQL — §10 RLS](/linee-guida-sql#10-row-level-security-rls)

---

### 🎯 Scopo Principale

Lo smistatore delle note di magazzino per l'operatore: l'azienda del documento a cui la nota è appesa sta nel
perimetro di chi guarda?

`magazzino.note` è partizionata per tipo di documento, e le policy delle partizioni non valgono quando si legge dal
padre: senza una policy sua, il padre aggirerebbe quelle delle partizioni. Questa funzione è la regola della policy
del padre: dal tipo della nota sceglie il modo con cui trovare l'azienda della testata, lo stesso che usa la policy
della partizione, e la confronta col perimetro.

---

### Un ramo per ogni partizione

| Tipo della nota | L'azienda si cerca |
| --- | --- |
| `ASSET` | sull'asset |
| `EVENTO_ASSET` | sull'evento dell'asset |
| `INVENTARIO`, `INVENTARIO_RIGA` | sull'inventario |
| `MOVIMENTO` | sul movimento |
| `RETTIFICA`, `RETTIFICA_RIGA` | sulla rettifica |
| `TRASFERIMENTO`, `TRASFERIMENTO_RIGA` | sul trasferimento |
| qualunque altro | nessuno: la nota non si vede |

⭐ Nelle partizioni delle righe il riferimento della nota è la **testata** (la riga sta in un'altra colonna): anche lì
l'azienda si cerca sulla testata, con il suo modo.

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

* `db/pgtap/rls/test-rls-magazzino-perimetro-v1.sql` — la policy del padre e delle partizioni; ogni confine di
  partizione ha il suo ramo.
* `db/pgtap/script/test-scope-ef-perimetro-una-volta-per-istruzione-v1.sql` — la forma della policy: il perimetro in
  una sottoquery, calcolato una volta per istruzione.

---

### Note di migrazione

* 2026-10-21 — prende il posto di `fn_scope_note_magazzino_ef_whitelist`, che smistava sugli adattatori dello scope e
  ricalcolava il perimetro a ogni nota letta.
* 2026-10-25 — il controllo dei tipi della nota passa dal vincolo sulla colonna alla chiave verso il catalogo dei tipi
  di documento; il test confronta i rami coi confini delle partizioni.

---

{% include-markdown "signature-core.md" %}
