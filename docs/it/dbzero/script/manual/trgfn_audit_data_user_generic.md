## 📘 Documentazione Concettuale – Trigger function `script.trgfn_audit_data_user_generic`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_nome_utente_di_sessione](/dbzero/script/funzioni/fn_nome_utente_di_sessione) — il nome di chi sta lavorando
> * [dbops.fn_run_automations_audit_update](/dbzero/dbops/funzioni/fn_run_automations_audit_update) — l'automazione che monta il trigger
> * [script.fn_colonne_tecniche](/dbzero/script/funzioni/fn_colonne_tecniche) — le colonne che questo trigger riscrive, fuori da ogni confronto
>
> Guide:
>
> * [Audit e tracciabilità](/guide/audit-e-tracciabilita) — i campi di audit standard
> * [Automazione DB](/guide/automazione-db) — l'automazione AUDIT_UPDATE

---

### 🎯 Scopo Principale

`script.trgfn_audit_data_user_generic` scrive chi e quando su ogni riga salvata: all'inserimento `user_insert`, a ogni
inserimento e modifica `data_update` e `user_update`.

È una funzione sola per tutte le tabelle con le colonne di audit: il trigger lo monta l'automazione AUDIT_UPDATE,
`BEFORE INSERT OR UPDATE`, e nessuno lo scrive a mano.

---

### Chi scrive: il nome della sessione, non il ruolo del database

Il nome viene da `script.fn_nome_utente_di_sessione`: l'utente che il backend dichiara nella sessione (`app.jwt_user`),
e senza di lui, o con un valore vuoto o di soli spazi, l'**utente di connessione** (`session_user`). Il ripiego copre
script, job, psql e migrazioni.

⭐ Il ripiego è l'utente di connessione e non quello corrente: dentro un verbo `SECURITY DEFINER` l'utente corrente è il
proprietario della funzione, e la colonna direbbe sempre lo stesso nome.

---

### Che cosa scrive, e che cosa no

* All'inserimento: `user_insert`, `data_update`, `user_update`.
* Alla modifica: `data_update` e `user_update`. `user_insert` resta quello della nascita.
* `data_insert` non la tocca: la riempie il valore di default della colonna.

`data_update` e `user_update` cambiano a ogni salvataggio, anche quando la riga resta identica: per questo chi confronta
la riga di prima con quella nuova le lascia fuori (`script.fn_colonne_tecniche`).

---

### Codici errore

Nessuno.

---

### Test

* `db/pgtap/script/test-trgfn-audit-data-user-generic-jwt-v1.sql` — il trigger è `BEFORE INSERT OR UPDATE`; senza
  utente dichiarato i due nomi sono l'utente di connessione, con l'utente dichiarato sono il suo; la modifica non
  riscrive `user_insert`; un valore vuoto, tolto o di soli spazi ripiega sull'utente di connessione.

---

### Note di migrazione

* 2026-02-27 — il nome passa dal ruolo del database all'utente dichiarato dal backend, e il trigger si estende
  all'inserimento per scrivere `user_insert`.
* 2026-11-28 — il nome si legge da `script.fn_nome_utente_di_sessione`, e il ripiego passa dall'utente corrente
  all'utente di connessione.

---

{% include-markdown "signature-core.md" %}
