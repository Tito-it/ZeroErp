## 📘 Documentazione Concettuale – Funzione `script.fn_password_inutilizzabile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_applica_credenziale_dell_email](/dbzero/anagrafiche/funzioni/fn_applica_credenziale_dell_email) — la usa quando la password non arriva
> * [script.fn_applica_crea_utente_tecnico](/dbzero/script/funzioni/fn_applica_crea_utente_tecnico) — la usa per l'utente tecnico di un processo
> * [anagrafiche.fn_provisiona_dati_di_sviluppo](/dbzero/anagrafiche/funzioni/fn_provisiona_dati_di_sviluppo) — la usa per le credenziali dei dati di sviluppo
> * [script.fn_username_di_default](/dbzero/script/funzioni/fn_username_di_default) — la gemella per lo username
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — la credenziale e le vesti

---

### 🎯 Scopo Principale

Restituisce una password con cui non si entra: la credenziale esiste, ma non si autentica con una password finché qualcuno non la sceglie.

---

### La convenzione di Django

Django non confronta mai una password registrata che comincia con un punto esclamativo: la tratta come «inutilizzabile».
La funzione restituisce quel prefisso seguito da un valore a caso, diverso a ogni chiamata, perché due credenziali non
abbiano lo stesso valore.

---

### Chi ne ha bisogno

* una **credenziale nata per un'email** senza una password scelta (l'iscrizione da sé, l'invito di una veste): la persona
  la sceglie dal link che riceve;
* l'**utente tecnico** di un processo automatico, che non entra mai con una password;
* le credenziali dei **dati di sviluppo**.

---

### Test

* `test-credenziale-dell-email-v1.sql` — la credenziale nuova nasce con la password di default, attraverso
  `anagrafiche.fn_applica_credenziale_dell_email`.

---

{% include-markdown "it/dbzero/anagrafiche/_credenziale-dell-email.md" %}

---

{% include-markdown "signature-core.md" %}
