## 📘 Documentazione Concettuale – Funzione `script.fn_nome_utente_di_sessione`

> **Ultimo aggiornamento**: 29 novembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_utente_di_sessione](/dbzero/script/funzioni/fn_utente_di_sessione) — la gemella: l'id dell'utente, invece del nome
> * [script.trgfn_audit_data_user_generic](/dbzero/script/funzioni/trgfn_audit_data_user_generic) — chi la usa per `user_insert` e `user_update`
> * [script.trgfn_storico_generic](/dbzero/script/funzioni/trgfn_storico_generic) — chi la usa per l'autore di una versione
>
> Guide:
>
> * [Contratto GUC `app.*`](/guide/contratto-guc-app) — chi scrive `app.jwt_user`
> * [Audit e tracciabilità](/guide/audit-e-tracciabilita) — chi ha modificato la riga, e quando

---

### 🎯 Scopo Principale

Dà il **nome** di chi sta lavorando, quello che il database scrive accanto a una scrittura:
`user_insert` e `user_update` delle tabelle, le colonne «chi l'ha fatto» che un trigger timbra (la
conferma del regime fiscale, l'archiviazione, l'uscita di un documento dal giro di fatturazione), la
versione nello storico. Tutti lo leggono da qui, invece di scrivere la regola da sé.

---

### Che cosa risponde

* **Il nome che il backend dichiara** a ogni richiesta autenticata, nella variabile di sessione
  `app.jwt_user`.
* **L'utente di connessione** (`session_user`) se la variabile manca, è vuota o porta solo spazi: uno
  script, un comando, un lavoro automatico, una migrazione.

Non solleva e non legge tabelle.

---

### ⭐ Perché l'utente di connessione, e non l'utente corrente

Dentro una funzione `SECURITY DEFINER` l'utente corrente del database è il **proprietario** della
funzione. Un verbo del database chiamato senza la variabile di sessione scriverebbe sempre lo stesso
nome, quello del proprietario, qualunque sia la porta da cui è arrivata la chiamata. L'utente di
connessione non cambia dentro una DEFINER né con `SET ROLE`: dice chi si è collegato (l'applicazione,
chi migra, un utente PostgreSQL).

---

### ⚠️ Il limite

Il nome lo dichiara il backend: dice chi ha agito secondo l'applicazione, e il database non lo può
provare. Protegge da un backend che sbaglia, non da uno manomesso, come il resto del modello.

---

### Una sede sola

La regola era scritta a mano in sette funzioni, con due ripieghi diversi e una sola che ignorava un
valore di soli spazi. Due copie che rispondono in modo diverso danno due nomi alla stessa persona: nella
tabella e nella sua versione nello storico, o nella chiave con cui una contabile manuale si ritrova e
nella colonna che la registra.

---

### Test

* `db/pgtap/script/test-trgfn-audit-data-user-generic-jwt-v1.sql` — con la variabile, senza, vuota, di
  soli spazi.
* `db/pgtap/storico/test-storico-scritto-dal-proprietario-v1.sql` — la versione nello storico porta lo
  stesso nome della madre, anche se a scriverla è il proprietario.

---

{% include-markdown "signature-core.md" %}
