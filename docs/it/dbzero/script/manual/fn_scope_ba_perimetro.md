## 📘 Documentazione Concettuale – Funzione `script.fn_scope_ba_perimetro`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il conto della riga
>
> Approfondimento funzioni:
>
> * [script.fn_get_identita_ba_perimetro](/dbzero/script/funzioni/fn_get_identita_ba_perimetro) — il perimetro della veste `CLIENTE`, che la policy le passa
> * [script.fn_resolve_controparte_ba_id](/dbzero/script/funzioni/fn_resolve_controparte_ba_id) — il conto di una riga che non lo porta in colonna
> * [script.fn_scope_sr_perimetro](/dbzero/script/funzioni/fn_scope_sr_perimetro) — lo stesso confronto per il fornitore, sul soggetto
> * [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — lo stesso confronto per l'operatore, sull'azienda
>
> Guide:
>
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — le vesti e i loro perimetri
> * [Linee guida SQL — §10 RLS](/linee-guida-sql#10-row-level-security-rls)

---

### 🎯 Scopo Principale

Il confronto delle policy della veste `CLIENTE`: il conto della riga sta fra i conti della veste che guarda?

È la metà per riga della regola del cliente. L'altra metà, il perimetro, la calcola `script.fn_get_identita_ba_perimetro`
una volta per istruzione, e la policy la passa qui come primo argomento. Questa funzione non legge niente: confronta
un conto con un elenco, e il pianificatore la incorpora nel piano.

---

### Da dove arriva il conto della riga

Le tabelle che hanno il conto in una colonna (il conto stesso, il cliente, le testate di fatture e ordini) lo passano
direttamente. Le righe che non lo portano (le righe del documento, le scadenze, le note, i satelliti) lo chiedono a
`script.fn_resolve_controparte_ba_id`, con il modo della loro testata. La funzione non distingue i due casi: riceve un
conto e basta.

---

### Il risultato non è mai `NULL`

Un perimetro `NULL` o vuoto (la veste non ha conti, o non è utilizzabile) e un conto mancante sulla riga rispondono
«no». Per il cliente `NULL` vuol dire nessuno, al contrario del perimetro dell'operatore, dove vuol dire tutte le aziende.

---

### Test

* `db/pgtap/rls/test-rls-clienti.sql` — la policy del cliente sulle sue tabelle.
* `db/pgtap/rls/test-rls-policies-structure.sql` — la forma delle policy della veste `CLIENTE`.
* `db/pgtap/script/test-policy-funzioni-cost-v1.sql` — fra le funzioni economiche: non legge tabelle.
* `db/pgtap/script/test-scope-ef-perimetro-una-volta-per-istruzione-v1.sql` — il perimetro arriva in sottoquery,
  calcolato una volta per istruzione.

---

### Note di migrazione

* 2026-12-04 — nasce col perimetro del cliente sui conti, al posto del confronto sul soggetto.

---

{% include-markdown "signature-core.md" %}
