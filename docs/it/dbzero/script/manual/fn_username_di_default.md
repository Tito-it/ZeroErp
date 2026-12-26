## 📘 Documentazione Concettuale – Funzione `script.fn_username_di_default`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_applica_credenziale_dell_email](/dbzero/anagrafiche/funzioni/fn_applica_credenziale_dell_email) — la madre che la chiama e serializza le nascite
> * [anagrafiche.fn_crea_auth_user](/dbzero/anagrafiche/funzioni/fn_crea_auth_user) — scrive la credenziale col nome scelto
> * [script.fn_password_inutilizzabile](/dbzero/script/funzioni/fn_password_inutilizzabile) — la gemella per la password
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — la credenziale e le vesti

---

### 🎯 Scopo Principale

Sceglie lo username di una credenziale che nessuno ha scelto, come quella che nasce da un'iscrizione o dall'invito di una veste: l'email stessa, o un nome derivato dall'email se quella non va bene.

---

### La regola

* lo username è l'**email in minuscolo e senza spazi ai lati**, se entra nella lunghezza massima dello username di Django
  e nessuna credenziale ha già quel nome;
* altrimenti è l'email tagliata, un trattino e otto caratteri calcolati dall'email intera e da un numero di tentativo,
  provando finché non se ne trova uno libero, fino a un tetto di tentativi. Oltre il tetto restituisce l'ultimo
  candidato: se è occupato, la scrittura della credenziale risponde col suo errore di username duplicato.

Lo stesso indirizzo dà sempre la stessa sequenza di candidati.

---

### ⚠️ Legge, non prenota

La funzione guarda le credenziali che esistono e non tiene niente da parte: due nascite con la stessa email nello stesso
momento le mette in fila la madre, `anagrafiche.fn_applica_credenziale_dell_email`.

---

### Codici errore

* `E_ADMIN_VALIDAZIONE` — email vuota, lo stesso codice della madre.

---

### Test

* `test-credenziale-dell-email-v1.sql` — lo username di default, anche di un'email lunga o già presa, attraverso la
  madre.

---

{% include-markdown "it/dbzero/anagrafiche/_credenziale-dell-email.md" %}

---

{% include-markdown "signature-core.md" %}
