## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_reset_del_token`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.token_monouso](/dbzero/config/tabelle/token_monouso) — il link di reset
>
> Approfondimento funzioni:
>
> * [config.fn_leggi_token](/dbzero/config/funzioni/fn_leggi_token) — la lettura comune dei token
> * [anagrafiche.fn_conferma_reset_password](/dbzero/anagrafiche/funzioni/fn_conferma_reset_password) — il consumo, dopo
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — la scelta validate-before-consume
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — i verbi senza guard dei link anonimi

---

### 🎯 Scopo Principale

`anagrafiche.fn_reset_del_token` legge il link di reset della password senza consumarlo e rende la sua
credenziale.

---

### Prima si giudica la password, poi si consuma il link

La pagina del link la chiama due volte: quando si apre, per dire se il link vale, e prima della conferma, perché il
backend giudichi la password nuova sulla credenziale giusta. Una password rifiutata non tocca il link, e la persona
riprova. La credenziale deve essere ancora accesa: una spenta dopo la richiesta ha la stessa risposta di un link che
non vale.

---

### Codici errore

* `E_TOKEN` — il link non vale (scaduto, usato, inesistente, di un altro tipo), o la sua credenziale è spenta.

---

### Test

* `db/pgtap/config/test-token-verbi-v1.sql` (4, 9, 11) — il link rende la credenziale; usato risponde `E_TOKEN`;
  con la credenziale spenta dopo l'emissione `E_TOKEN`, e riaccesa il link vale ancora.

---

{% include-markdown "it/dbzero/anagrafiche/_reset-password.md" %}

---

{% include-markdown "signature-core.md" %}
