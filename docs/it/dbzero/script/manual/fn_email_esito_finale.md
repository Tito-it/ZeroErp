## 📘 Documentazione Concettuale – Funzione `script.fn_email_esito_finale`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_log](/dbzero/config/tabelle/email_log) — lo stato e i tentativi di una riga
>
> Approfondimento viste:
>
> * [config.vw_email_in_coda](/dbzero/config/views/vw_email_in_coda) — che cosa è in coda
>
> Approfondimento funzioni:
>
> * [script.fn_email_tentativi_esauriti](/dbzero/script/funzioni/fn_email_tentativi_esauriti) — la parte «tentativi esauriti»
> * [config.trgfn_email_log_guard_registro](/dbzero/config/funzioni/trgfn_email_log_guard_registro) — non lascia cambiare un esito finale
> * [config.fn_email_esito_propaga](/dbzero/config/funzioni/fn_email_esito_propaga) — porta le conseguenze di un esito finale
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — la coda e il retry

---

### 🎯 Scopo Principale

Il predicato: una riga del registro delle mail non cambierà più esito.

---

### La regola

* `SENT` e `SIMULATA` sono finali sempre.
* `FAILED` e `RETRY` lo sono a tentativi esauriti; prima il processo d'invio li riprende.
* `PENDING` non lo è mai.

Uno stato fuori dal vocabolario non ha risposta.

---

### ⭐ Sede unica

«Questa mail non cambierà più» lo chiedono il guard del registro, la coda e chi porta le conseguenze dell'esito: tre
domande, una risposta. È pura e non legge tabelle.

---

### Test

* `db/pgtap/config/test-email-log-registro-immutabile-v1.sql`, `db/pgtap/config/test-email-esito-v1.sql`.

---

{% include-markdown "signature-core.md" %}
