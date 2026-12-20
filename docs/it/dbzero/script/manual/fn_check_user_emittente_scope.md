## 📘 Documentazione Concettuale – Funzione `script.fn_check_user_emittente_scope`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.user_emittenti_fiscali](/dbzero/config/tabelle/user_emittenti_fiscali) — le aziende assegnate all'operatore
>
> Approfondimento funzioni:
>
> * [script.fn_get_emittenti_scope_pk_ids](/dbzero/script/funzioni/fn_get_emittenti_scope_pk_ids) — la sede delle regole del perimetro
> * [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — il confronto col perimetro, lo stesso delle policy
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — l'azienda di una riga, per chi non ce l'ha in mano
> * [script.trgfn_guard_emittente_scope](/dbzero/script/funzioni/trgfn_guard_emittente_scope) — il guard di scrittura che la usa
>
> Guide:
>
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — il perimetro emittente nel quadro dei permessi
> * [Emittenti fiscali](/guide/emittenti-fiscali) — l'assegnazione delle aziende e l'azienda di lavoro

---

### 🎯 Scopo Principale

Dice se un utente vede una certa azienda: è la domanda sul perimetro emittente fatta su un'azienda sola, per i verbi, i guard di scrittura e il backend. Restituisce sempre vero o falso, senza sollevare errori.

---

### ⭐ Le regole non stanno qui

La funzione chiede il perimetro dell'utente a `fn_get_emittenti_scope_pk_ids`, che è la sede delle regole (super admin,
veste operatore utilizzabile, aziende assegnate, azienda di lavoro), e lo confronta con l'azienda chiesta usando
`fn_scope_ef_perimetro`, lo stesso confronto delle policy. Ne seguono le risposte:

* **nessun utente** → falso: non c'è un ramo per i lavori senza utente;
* **super admin** → vero per ogni azienda, anche un'azienda mancante;
* **operatore senza veste utilizzabile, o senza aziende assegnate** → falso;
* **operatore** → vero solo per le sue aziende; un'azienda mancante (un riferimento che il risolutore non ha trovato)
  → falso;
* **con un'azienda di lavoro in sessione** → falso per ogni altra azienda, anche per il super admin. In questo caso la
  risposta arriva subito, senza calcolare il perimetro: non è una seconda regola, è la conseguenza della prima.

Chi deve cambiare una regola del perimetro la cambia in `fn_get_emittenti_scope_pk_ids`: da lì arriva sia alle policy
sia a questa funzione. Cambiare questa funzione **non** cambia ciò che le policy lasciano leggere.

---

### Chi la usa

* il guard di scrittura `trgfn_guard_emittente_scope` e i guard di tabella che controllano l'azienda della riga;
* i verbi che leggono la riga da modificare con il lucchetto e controllano l'azienda, scrivendo questa funzione
  insieme al risolutore `fn_resolve_emittente_fiscale_id`, o passando da un adattatore `fn_scope_ef_whitelist_via_*`
  che fa la stessa composizione;
* il backend, per scegliere l'azienda di lavoro fra quelle dell'utente.

Le policy **non** la chiamano: calcolano il perimetro una volta per istruzione e confrontano ogni riga con
`fn_scope_ef_perimetro`.

---

### Test

* `db/pgtap/script/test-permessi-fn-check-emittente-scope.sql` — le risposte, caso per caso.
* `db/pgtap/script/test-fn-get-emittenti-scope-pk-ids-and-parity.sql` — la parità con il perimetro calcolato come
  insieme.
* `db/pgtap/script/test-scope-emittenti-fail-closed-v1.sql` — l'operatore senza righe e senza veste.
* `db/pgtap/script/test-guard-emittente-senza-utente.sql` — senza utente, la risposta è no.
* `db/pgtap/script/test-policy-funzioni-cost-v1.sql` — il costo dichiarato.

---

### Note di migrazione

* 2026-06-01 — diventa la funzione unica per la lettura e per la scrittura, con il super admin che vede tutto.
* 2026-08-18 — l'operatore senza aziende assegnate non vede più niente.
* 2026-10-04 — senza utente la risposta passa da vero a falso: non c'è più un «lavoro senza utente» che vede tutto.
* 2026-10-18 — le regole si spostano in `fn_get_emittenti_scope_pk_ids`, dove erano scritte una seconda volta; le
  policy smettono di chiamarla (`brief-db-plancache-funzioni-con-query-incorporate`).

---

{% include-markdown "signature-core.md" %}
