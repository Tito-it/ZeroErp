## 📘 Documentazione Concettuale – Funzione `config.fn_email_bozza_prendi`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — la riga che rende, bloccata
>
> Approfondimento funzioni:
>
> * [config.fn_email_bozza_modifica](/dbzero/config/funzioni/fn_email_bozza_modifica) — uno dei verbi che la usano
> * [config.fn_email_bozza_annulla](/dbzero/config/funzioni/fn_email_bozza_annulla) — idem
> * [config.fn_email_bozza_allega_file](/dbzero/config/funzioni/fn_email_bozza_allega_file) — idem
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — la bozza passa dai verbi del database

---

### 🎯 Scopo Principale

Rende la bozza di una mail su cui un verbo sta per lavorare, bloccata fino alla fine della transazione, oppure
rifiuta. È il pezzo comune dei verbi della bozza: la domanda «c'è, la vedo, è ancora una bozza?» ha una risposta sola.

---

### Le due risposte di rifiuto

* La bozza che non esiste e quella che chi chiama non vede hanno **la stessa** risposta: chi non vede una mail non
  deve poterne dedurre l'esistenza.
* La mail che non è più in bozza (in invio, partita, simulata, annullata) ha la sua, con lo stato nel contesto
  dell'errore.

---

### ⛔ Non controlla il permesso

Il permesso lo controlla il verbo, nella sua prima riga, prima di chiamarla. Il blocco della riga serve a due verbi
che lavorano sulla stessa bozza nello stesso momento: il secondo aspetta il primo e giudica lo stato che lui ha
lasciato.

---

### Codici errore

* `E_EMAIL_BOZZA_NOT_FOUND` — la bozza non esiste o chi chiama non la vede.
* `E_EMAIL_NON_BOZZA` — la mail non è più in bozza.

---

### Test

* `db/pgtap/config/test-email-verbi-bozza-v1.sql` — attraverso i verbi che la compongono.

---

{% include-markdown "signature-core.md" %}
