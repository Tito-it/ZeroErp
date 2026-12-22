## 📘 Documentazione Concettuale – Funzione `script.fn_email_tentativi_esauriti`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_log](/dbzero/config/tabelle/email_log) — tentativi e massimo della riga
>
> Approfondimento funzioni:
>
> * [script.fn_email_esito_finale](/dbzero/script/funzioni/fn_email_esito_finale) — la compone
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — la coda e il retry

---

### 🎯 Scopo Principale

Il predicato: i tentativi d'invio fatti hanno raggiunto il massimo della riga del registro.

---

### Sede unica

È la sola sede di «tentativi esauriti»; la compone il predicato dell'esito finale. È pura e non legge tabelle; senza
uno dei due numeri non ha risposta.

---

### Test

* `db/pgtap/config/test-email-log-registro-immutabile-v1.sql`, `db/pgtap/config/test-email-esito-v1.sql` —
  attraverso il predicato dell'esito finale.

---

{% include-markdown "signature-core.md" %}
