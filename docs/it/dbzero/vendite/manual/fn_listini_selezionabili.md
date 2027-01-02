## 📘 Documentazione Concettuale – Funzione `vendite.fn_listini_selezionabili`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini](/dbzero/vendite/tabelle/listini) — i listini fra cui si sceglie
>
> Approfondimento funzioni:
>
> * [script.fn_check_listino_documento](/dbzero/script/funzioni/fn_check_listino_documento) — la regola: il listino è della utility e dell'azienda del documento
> * [script.trgfn_doc_guard_listino_documento](/dbzero/script/funzioni/trgfn_doc_guard_listino_documento) — il guard del documento, che legge la stessa regola
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — il listino del contratto
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — il listino dell'offerta

---

### 🎯 Scopo Principale

Elenca i listini che un contratto o un'offerta può scegliere, date la sua utility e la sua azienda: è la tendina «Listino» del form.

---

### ⭐ La tendina non propone ciò che il database rifiuta

Un listino compare se è acceso e se la regola del documento (`script.fn_check_listino_documento`) non ha motivi contro. È la stessa regola
con cui il guard giudica il documento quando si salva: il listino dev'essere della stessa utility e della stessa azienda. Una seconda
scrittura della regola nel backend prima o poi direbbe un'altra cosa.

---

### Sui valori del form, non sul documento

Riceve utility ed emittente, non l'id di un documento: mentre si crea, il documento non esiste ancora. Se uno dei due manca, l'elenco è
vuoto. Chi chiede vede solo i listini del suo perimetro.

---

### Non guarda la versione

Un listino senza una versione in vigore si sceglie lo stesso: il documento è ancora una bozza, e la versione può arrivare dopo. Se manca quando
serve, lo dicono l'emissione dell'offerta e l'attivazione del contratto.

---

### Test

* `db/pgtap/vendite/test-doc-listino-documento-v1.sql` — propone il listino giusto, non quello di un'altra utility né di un'altra azienda;
  senza emittente niente.

---

### Note di migrazione

* 2026-10-08 — nasce, al posto della query scritta nel backend.

---

{% include-markdown "signature-core.md" %}
