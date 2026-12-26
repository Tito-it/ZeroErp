## 📘 Documentazione Concettuale – Funzione `script.fn_scope_ef_whitelist_via_efba`

> **Ultimo aggiornamento**: 24 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il conto di cui si chiede l'emittente
> * [anagrafiche.emittenti_fiscali_billing_account](/dbzero/anagrafiche/tabelle/emittenti_fiscali_billing_account) — il legame esplicito fra un conto e un'azienda
>
> Approfondimento funzioni:
>
> * [script.fn_get_ba_emittente_sr_id](/dbzero/script/funzioni/fn_get_ba_emittente_sr_id) — l'azienda di un conto
> * [script.fn_get_emittenti_scope_sr_ids](/dbzero/script/funzioni/fn_get_emittenti_scope_sr_ids) — il perimetro dell'utente, in soggetti-ruolo
> * [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — il confronto, lo stesso delle policy
> * [script.trgfn_doc_guard_emittente_ba](/dbzero/script/funzioni/trgfn_doc_guard_emittente_ba) — il guard che la usa
>
> Guide:
>
> * [Emittenti fiscali](/guide/emittenti-fiscali)
> * [Linee guida SQL — §10.3 la logica di scope](/linee-guida-sql#103-logica-di-scope-in-funzioni-scriptfn_scope_)

---

### 🎯 Scopo Principale

Dice se un **billing account** è nel perimetro dell'utente, cioè se l'azienda del conto è fra quelle che l'utente vede. È la stessa composizione delle policy del conto, scritta per la domanda su un conto solo.

---

### L'azienda di un conto non è un fatto della riga

Un conto non ha una colonna emittente: la sua azienda la dice `script.fn_get_ba_emittente_sr_id`, cioè il legame esplicito in `emittenti_fiscali_billing_account` se c'è, altrimenti l'azienda a cui un conto nuovo nascerebbe legato (quella di chi agisce, poi la predefinita). Per questo non è un modo di `script.fn_resolve_emittente_fiscale_id`, che risponde solo con fatti della riga.

La funzione confronta quell'azienda col perimetro dell'utente (`script.fn_get_emittenti_scope_sr_ids`) con `script.fn_scope_ef_perimetro`, tutto in soggetti-ruolo: perimetro `NULL` = tutte le aziende, perimetro senza aziende = nessuna, conto senza azienda = no, utente assente = no.

---

### Chi la usa

`script.trgfn_doc_guard_emittente_ba`, il guard che controlla che l'emittente di un documento di vendita sia l'azienda che il suo conto risolve. Il guard è `SECURITY DEFINER` e la RLS non lo filtra: usa la funzione per decidere se il codice del conto può comparire nel messaggio d'errore, così chi non vede il conto non ne legge il codice.

---

### ⛔ Non sta nelle policy

Nessuna policy la chiama: le policy confrontano il perimetro con `script.fn_scope_ef_perimetro`, che riceve il perimetro calcolato una volta per istruzione, mentre questa funzione lo ricalcolerebbe a ogni riga. Il presidio `test-scope-ef-perimetro-una-volta-per-istruzione-v1` rifiuta ogni adattatore `fn_scope_ef_whitelist_via_*` in una policy, e `script.fn_scope_ef_via` con loro. Le policy del conto scrivono la stessa composizione con le loro sottoquery.

---

### ⚠️ Che cosa oggi non copre

La domanda «il conto è nel perimetro?» è scritta in due modi: questa funzione e le policy del conto, che scrivono la stessa composizione con le loro sottoquery. Il backend, sopra la RLS, compone gli stessi building block (`script.fn_scope_ef_perimetro` sopra `script.fn_get_ba_emittente_sr_id`).

---

### Test

* `db/pgtap/script/test-scope-emittenti-fail-closed-v1.sql` — utente assente: no; perimetro ereditato: la stessa risposta delle policy.

---

### Note di migrazione

* 2026-10-18 — da plpgsql a sql: prima scriveva a mano la stessa logica (perimetro vuoto = tutti, perimetro senza aziende = nessuno, conto senza azienda = no), ora compone le funzioni delle policy. L'utente assente, che prima dava sì, dà no. Nello stesso giro le policy smettono di chiamarla.

---

{% include-markdown "signature-core.md" %}
