## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_invito_del_token`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.token_monouso](/dbzero/config/tabelle/token_monouso) — il link che legge
>
> Approfondimento funzioni:
>
> * [config.fn_leggi_token](/dbzero/config/funzioni/fn_leggi_token) — la lettura comune dei token
> * [anagrafiche.fn_accetta_invito_veste](/dbzero/anagrafiche/funzioni/fn_accetta_invito_veste) — il consumo, che rilegge tutto
>
> Guide:
>
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — i verbi senza guard dei link anonimi

---

### 🎯 Scopo Principale

`anagrafiche.fn_invito_del_token` legge il link dell'invito di una veste senza consumarlo: rende la credenziale,
la veste e il tipo del token, se il token vale ed è di uno dei tipi della porta.

---

### Un suggerimento alla pagina del link

La pagina che si apre dal link chiede di chi è, per mostrare la scelta della password o l'attivazione con un clic.
La risposta non impegna: l'accettazione rilegge tutto sotto il suo lucchetto, e un link che nel frattempo è stato
usato, spento o revocato lo rifiuta lei.

Un token che non vale (scaduto, usato, inesistente, di un altro tipo) o che non porta una veste non dà errore: la
funzione non rende righe. Come gli altri gesti del link è anonima, e il permesso è il token.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — mancano i tipi della porta.

---

### Test

* `db/pgtap/config/test-token-verbi-v1.sql` (1, 12, 23) — la postura dei verbi del link; il link di una veste
  spenta rende credenziale, veste e tipo; il link di un'altra porta non rende righe, e senza tipi l'errore.

---

{% include-markdown "it/dbzero/anagrafiche/_veste-esterna.md" %}

---

{% include-markdown "signature-core.md" %}
