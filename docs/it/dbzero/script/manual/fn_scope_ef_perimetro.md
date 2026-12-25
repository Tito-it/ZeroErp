## 📘 Documentazione Concettuale – Funzione `script.fn_scope_ef_perimetro`

> **Ultimo aggiornamento**: 24 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_get_emittenti_scope_pk_ids](/dbzero/script/funzioni/fn_get_emittenti_scope_pk_ids) — il perimetro in chiavi, con le sue regole
> * [script.fn_get_emittenti_scope_sr_ids](/dbzero/script/funzioni/fn_get_emittenti_scope_sr_ids) — il perimetro in soggetto_ruolo, per la famiglia del conto
> * [script.fn_check_user_emittente_scope](/dbzero/script/funzioni/fn_check_user_emittente_scope) — la domanda su un'azienda sola, che usa questo confronto
> * [dbops.fn_storico_arma_scope](/dbzero/dbops/funzioni/fn_storico_arma_scope) — scrive le policy dello storico in questa forma
>
> Guide:
>
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — il perimetro emittente nelle policy
> * [Linee guida SQL — §10 RLS](/linee-guida-sql#10-row-level-security-rls)

---

### 🎯 Scopo Principale

Dice se l'azienda di una riga sta nel perimetro di chi guarda: è il confronto che le policy con l'azienda usano per ogni riga. Il perimetro non lo calcola: lo riceve già calcolato.

---

### Il perimetro arriva una volta per istruzione

Il perimetro dipende solo da chi guarda, non dalla riga. La policy lo calcola in una sottoquery che non dipende dalla
riga, e PostgreSQL la valuta una volta per istruzione; per ogni riga resta questa funzione, che non legge niente e
costa pochissimo.

Il confronto segue i tre stati del perimetro:

| Perimetro | Risposta |
| --- | --- |
| `NULL` (tutte le aziende) | vero, anche per una riga senza azienda |
| vuoto | falso |
| un elenco | vero se l'azienda della riga è nell'elenco; una riga senza azienda → falso |

La risposta non è mai `NULL`.

---

### ⚠️ Due modi di dire «azienda»

Il perimetro e l'azienda della riga devono essere scritti nello stesso modo, e le policy lo fanno in due:

* **in chiavi** di `anagrafiche.emittenti_fiscali`: il perimetro di `fn_get_emittenti_scope_pk_ids` contro la colonna
  `emittente_fiscale_id` della riga, o contro l'azienda ricavata dal risolutore `fn_resolve_emittente_fiscale_id` per
  i documenti che la portano in soggetto_ruolo. È la forma di quasi tutte le policy;
* **in soggetto_ruolo**: nella famiglia del conto di fatturazione (conti, clienti, identità, iscrizioni, istanze,
  consumi, rivenditori) il perimetro di `fn_get_emittenti_scope_sr_ids` contro il soggetto_ruolo dell'azienda della
  riga.

Il nome del secondo argomento dice «emittente fiscale», ma nella seconda forma riceve un soggetto_ruolo. La funzione
non lo sa e non lo controlla: la coerenza fra i due argomenti è della policy.

---

### ⭐ Una sottoquery, non due

La funzione usa il perimetro due volte (per «tutte» e per l'elenco), quindi il pianificatore non la incorpora nella
policy: resta una chiamata per riga, ed è voluto. Una forma precedente passava «tutte» in una seconda sottoquery per
farsi incorporare, ma così il perimetro si calcolava due volte per istruzione, e le letture di una riga sola, le più
frequenti nei verbi e nei guard, pagavano il doppio.

---

### Chi la usa

* le policy delle tabelle con l'azienda, scritte a mano o generate per lo storico da `dbops.fn_storico_arma_scope`;
* i compositori delle policy che smistano un padre (le note, la coda dei lavori, le email);
* la domanda su un'azienda sola, `fn_check_user_emittente_scope`, e l'adattatore del conto
  `fn_scope_ef_whitelist_via_efba`;
* la porta della coda dei lavori, `dbops.fn_accoda_lavoro`.

⚠️ Una policy nuova su una tabella con l'azienda si scrive in questa forma, col perimetro in una sottoquery.

---

### Test

* `db/pgtap/script/test-scope-ef-perimetro-una-volta-per-istruzione-v1.sql` — nessuna policy chiama la forma per riga,
  il perimetro sta in una sottoquery sola, e nel piano di ogni tabella il perimetro è calcolato una volta.
* `db/pgtap/script/test-policy-funzioni-cost-v1.sql` — fra le funzioni economiche: non legge tabelle.
* `db/pgtap/rls/test-rls-policies-structure.sql` — la forma delle policy.
* `db/pgtap/storico/test-storico-scope-congelato-v1.sql` — le policy dello storico.

---

### Note di migrazione

* 2026-10-18 — nasce per le policy, al posto di una funzione che ricalcolava il perimetro a ogni riga (`fn_scope_ef_whitelist`, ritirata il 2026-12-24); la
  prima forma a tre argomenti è ritirata lo stesso giorno (`brief-db-plancache-funzioni-con-query-incorporate`).

---

{% include-markdown "signature-core.md" %}
