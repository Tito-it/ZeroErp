## 📘 Documentazione Concettuale – Funzione `script.fn_scope_email_ambito`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_log](/dbzero/config/tabelle/email_log) — il registro delle mail
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — le bozze
>
> Approfondimento funzioni:
>
> * [script.fn_scope_email_ambito_perimetro](/dbzero/script/funzioni/fn_scope_email_ambito_perimetro) — la regola d'ambito, che vale anche per scrivere
> * [script.fn_scope_email_consulta_perimetro](/dbzero/script/funzioni/fn_scope_email_consulta_perimetro) — la lettura allargata di chi consulta tutte le mail
> * [script.fn_scope_email_consulta_tutte](/dbzero/script/funzioni/fn_scope_email_consulta_tutte) — chi ha l'azione per quella lettura
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — gli ambiti delle mail e chi le vede

---

### 🎯 Scopo Principale

Dice se una persona può vedere una mail, dati l'ambito, l'azienda, il reparto e l'autore della mail.

---

### Mette insieme due regole scritte altrove

* **La regola d'ambito**: una mail di sistema è del super admin, una di reparto è di chi sta in quel reparto, una personale è di chi
  l'ha creata. Il super admin vede anche queste due, dentro l'azienda che ha scelto.
* **La lettura allargata**: chi ha l'azione `consulta_email_tutte` vede anche le mail di reparto e personali
  dell'azienda in cui lavora.

Basta che una delle due dica sì. Le regole stanno nelle loro funzioni: qui si calcolano solo le risposte su chi guarda.

---

### ⚠️ Le policy non passano di qui

Le policy calcolano le stesse risposte una volta per istruzione e poi chiamano le due regole. Questa funzione le
ricalcola a ogni chiamata: va bene per chi chiede di una mail sola, non per un elenco.

---

### ⛔ Dice chi vede, non chi scrive

Le scritture seguono la sola regola d'ambito. Usare questa funzione per autorizzare una modifica la darebbe anche a chi
può soltanto consultare.

---

### Il processo che spedisce

Per il registro delle mail si può nominare il processo di invio, che deve leggere ciò che porta. Per le bozze non si
nomina nessun processo, perché nessuno le apre. Senza un utente la risposta è sempre no.

---

### Test

* `db/pgtap/rls/test-rls-email-ambito-reparto-operatore.sql` — chi vede una mail secondo il suo ambito, sulle tre tabelle.
* `db/pgtap/rls/test-rls-email-outbox-ambito.sql` — la policy delle bozze.

---

{% include-markdown "signature-core.md" %}
