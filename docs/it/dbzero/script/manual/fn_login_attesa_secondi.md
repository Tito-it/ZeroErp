## 📘 Documentazione Concettuale – Funzione `script.fn_login_attesa_secondi`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.credenziali](/dbzero/config/tabelle/credenziali) — i fallimenti di fila
>
> Approfondimento funzioni:
>
> * [script.fn_login_parametri](/dbzero/script/funzioni/fn_login_parametri) — tetto, attesa base e attesa massima
> * [script.fn_check_blocco_login](/dbzero/script/funzioni/fn_check_blocco_login) — la usa prima della password
> * [script.fn_registra_tentativo_login](/dbzero/script/funzioni/fn_registra_tentativo_login) — la usa dopo la password

---

### 🎯 Scopo Principale

Calcola quanti secondi deve aspettare il prossimo tentativo di una credenziale che ha sbagliato tante volte di fila.

---

### Rallenta, non chiude

* sotto il **tetto** di errori di fila: zero;
* al tetto: l'attesa **base**;
* ogni errore in più: il **doppio** della precedente, fino all'attesa **massima**, dove si ferma.

Tetto, base e massimo sono parametri di sistema, letti da `fn_login_parametri`. La credenziale **non si chiude mai**: il
titolare aspetta al più l'attesa massima, e ha il reset della password.

---

### Una regola sola per prima e dopo la password

Riceve i numeri come argomenti e non legge niente: la usano sia il controllo prima della password sia la registrazione
dopo, e devono dare la stessa risposta.

---

### Test

* `test-credenziale-login-v1.sql` — l'attesa crescente.

---

### Note di migrazione

* 2026-09-25 — nasce con il freno del login per credenziale.

---

{% include-markdown "signature-core.md" %}
