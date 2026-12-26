## 📘 Documentazione Concettuale – Funzione `script.fn_get_auth_user_id_for_email`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_crea_auth_user](/dbzero/anagrafiche/funzioni/fn_crea_auth_user) — guard di unicità dell'email alla creazione della credenziale
> * [anagrafiche.fn_applica_credenziale_dell_email](/dbzero/anagrafiche/funzioni/fn_applica_credenziale_dell_email) — trova o crea la credenziale di un'email
> * [anagrafiche.fn_esito_conferma_iscrizione](/dbzero/anagrafiche/funzioni/fn_esito_conferma_iscrizione) — la credenziale dell'email di una domanda d'iscrizione
> * [script.fn_get_credenziale_per_email](/dbzero/script/funzioni/fn_get_credenziale_per_email) — la stessa domanda, con username e vesti
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — la credenziale e le sue vesti

---

### 🎯 Scopo Principale

Dice quale credenziale porta un'email, senza distinguere maiuscole e minuscole; NULL se nessuna. È la sede unica
di questa regola, per il database e per il backend.

---

### L'email si confronta senza maiuscole, con lo stesso criterio dell'indice unico

Il confronto usa l'email in minuscolo e senza spazi ai bordi, con la stessa espressione e lo stesso filtro
dell'indice unico `ix_auth_user_email_lower_unique`, che quindi serve la ricerca.

---

### ⚠️ L'email vuota non è una chiave

Nel modello di Django l'email mancante è la stringa vuota. Con un'email NULL, vuota o di soli spazi la risposta è
NULL: mai «la prima credenziale senza email».

---

### ⛔ Due credenziali con la stessa email sono un errore, non una scelta

Dove l'indice unico c'è, due credenziali con la stessa email non possono esistere; dove non c'è il modello le
ammette, e la funzione rifiuta con `E_CREDENZIALE_EMAIL_AMBIGUA` invece di sceglierne una.

---

### Chi la usa

* `anagrafiche.fn_crea_auth_user`, come guard di unicità;
* `anagrafiche.fn_applica_credenziale_dell_email`, che trova o crea la credenziale di un'email;
* `anagrafiche.fn_esito_conferma_iscrizione`, per la credenziale di una domanda d'iscrizione;
* `script.fn_get_credenziale_per_email`, che aggiunge username e vesti;
* il backend, nel repository delle credenziali, al posto di una ricerca scritta in Python.

---

### Codici errore

* `E_CREDENZIALE_EMAIL_AMBIGUA` — più di una credenziale porta la stessa email.

---

### Test

* `db/pgtap/anagrafiche/test-credenziale-email-unica-v1.sql` — l'unicità dell'email senza maiuscole e il rifiuto
  dell'ambiguità.

---

### Note di migrazione

* 2026-09-25 — nasce come sede unica della regola, che il backend dell'invito al portale e allo shop riscriveva in
  Python.

---

{% include-markdown "signature-core.md" %}
