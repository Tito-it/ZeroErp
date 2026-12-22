## 📘 Documentazione Concettuale – Funzione `script.fn_scope_email_consulta_perimetro`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — una delle due policy di lettura
> * [config.email_log](/dbzero/config/tabelle/email_log) — l'altra
>
> Approfondimento funzioni:
>
> * [script.fn_scope_email_consulta_tutte](/dbzero/script/funzioni/fn_scope_email_consulta_tutte) — la risposta sull'azione
> * [script.fn_scope_email_azienda_scelta](/dbzero/script/funzioni/fn_scope_email_azienda_scelta) — l'azienda scelta
> * [script.fn_scope_email_ambito_perimetro](/dbzero/script/funzioni/fn_scope_email_ambito_perimetro) — la regola d'ambito, per lettura e scrittura
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — due permessi: spedire, e leggere la posta dei colleghi

---

### 🎯 Scopo Principale

La lettura allargata della posta: chi ha l'azione `consulta_email_tutte` legge le mail di reparto e personali dei
colleghi, dentro l'azienda in cui lavora.

---

### ⛔ Solo lettura

La chiamano solo le policy di lettura delle bozze e del registro: chi legge la bozza di un collega non la modifica,
e non ne tocca gli allegati. Le scritture restano sulla regola d'ambito.

Le mail di sistema restano fuori: non hanno un'azienda.

---

### Le risposte su chi guarda arrivano da fuori

Riceve l'azione e il perimetro già calcolati dalla policy, una volta per istruzione, e non legge tabelle: è pura, e
costa poco anche valutata per riga.

---

### Test

* `db/pgtap/script/test-fn-scope-email-ambito-perimetro-v1.sql`, `db/pgtap/script/test-policy-funzioni-cost-v1.sql`.
* `db/pgtap/rls/test-rls-email-ambito-reparto-operatore.sql` — l'operatore con l'azione legge e non scrive.

---

{% include-markdown "signature-core.md" %}
