## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_applica_credenziale_dell_email`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_get_auth_user_id_for_email](/dbzero/script/funzioni/fn_get_auth_user_id_for_email) — la lettura per email
> * [anagrafiche.fn_crea_auth_user](/dbzero/anagrafiche/funzioni/fn_crea_auth_user) — crea la credenziale nuova
> * [script.fn_username_di_default](/dbzero/script/funzioni/fn_username_di_default) — lo username, se non arriva
> * [script.fn_password_inutilizzabile](/dbzero/script/funzioni/fn_password_inutilizzabile) — la password, se non arriva
> * [anagrafiche.fn_invita_veste](/dbzero/anagrafiche/funzioni/fn_invita_veste) — l'invito di una veste, che la chiama
> * [anagrafiche.fn_crea_operatore](/dbzero/anagrafiche/funzioni/fn_crea_operatore) — la creazione dell'operatore, che la chiama
> * [anagrafiche.fn_applica_conferma_iscrizione](/dbzero/anagrafiche/funzioni/fn_applica_conferma_iscrizione) — la conferma di una domanda d'iscrizione, che la chiama
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — la credenziale di un'email
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — una persona, una credenziale

---

### 🎯 Scopo Principale

`anagrafiche.fn_applica_credenziale_dell_email` è la madre della credenziale: trova la credenziale di un'email, o
la crea se non c'è, e dice se l'ha trovata.

---

### Trova sotto un lucchetto, e non cambia ciò che trova

Il lucchetto sull'email normalizzata mette in fila due nascite sulla stessa email: senza, tutte e due vedrebbero
l'email libera e la seconda urterebbe l'indice unico. La credenziale trovata resta bloccata fino alla fine della
transazione, così chi chiama giudica il riuso su una riga che nessuno cambia nel frattempo.

Username, password, nome e cognome servono solo a una credenziale nuova: su quella trovata si ignorano.

---

### Codici errore

* `E_ADMIN_VALIDAZIONE` — l'email è vuota, prima di prendere il lucchetto.
* Più quelli di `anagrafiche.fn_crea_auth_user`, per una credenziale nuova.

---

### Test

* `db/pgtap/anagrafiche/test-credenziale-dell-email-v1.sql` — la credenziale nuova con username e password di
  default, lo username di un'email lunga o già presa, il riuso, il lucchetto sull'email (la seconda chiamata
  aspetta), la postura (non dell'applicazione né di PUBLIC).
* `db/pgtap/anagrafiche/test-crea-operatore-riusa-credenziale-v1.sql` (1-4, 9) — dall'operatore: l'email scritta in
  minuscolo trova la credenziale, che resta com'era; un'email nuova crea la credenziale con lo username scelto.

---

{% include-markdown "it/dbzero/anagrafiche/_credenziale-dell-email.md" %}

---

{% include-markdown "signature-core.md" %}
