## 📘 Documentazione Concettuale – Funzione `config.fn_email_guard_ambito_azienda`

> **Ultimo aggiornamento**: 31 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — la bozza, col suo ambito
>
> Approfondimento funzioni:
>
> * [config.fn_email_bozza_crea](/dbzero/config/funzioni/fn_email_bozza_crea) — dove la bozza nasce
> * [config.fn_email_ambito_bozza](/dbzero/config/funzioni/fn_email_ambito_bozza) — la regola dell'ambito chiesto
> * [config.fn_email_guard_autore](/dbzero/config/funzioni/fn_email_guard_autore) — chi può preparare una bozza
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — la mail d'azienda e l'indirizzo a cui si risponde
> * [I lavori automatici](/guide/processi-automatici-classe-e-identita) — che cos'è l'identità di un processo

---

### 🎯 Scopo Principale

È la porta dell'ambito `AZIENDA` di una mail: passa il solo processo che manda le mail del negozio dell'area clienti
(`invia_conferme_negozio`), riconosciuto per la sua identità.

---

### Perché una porta sola

Una persona scrive a nome del suo reparto o suo. A nome dell'azienda scrive un lavoro automatico, e nessun altro:
nemmeno chi ha il permesso di spedire, nemmeno il super admin. La regola sta qui, e la chiedono i due punti in cui un
ambito si sceglie: la nascita della bozza e la regola dell'ambito chiesto.

Non scrive e non rende niente: passa o rifiuta.

---

### Codici errore

* `E_EMAIL_BOZZA_AMBITO_NON_AMMESSO` — chi chiede l'ambito `AZIENDA` non è il processo delle mail del negozio.

---

### Test

* `db/pgtap/shop/test-negozio-email-azienda-v1.sql` (27, 29, 30) — il processo prepara la mail d'azienda; la persona col permesso di spedire no.

---

{% include-markdown "signature-core.md" %}
