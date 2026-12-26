## 📘 Documentazione Concettuale – Funzione `script.fn_totp_registra_uso`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.auth_totp_device](/dbzero/config/tabelle/auth_totp_device) — perché si registra l'intervallo e non il codice
>
> Approfondimento funzioni:
>
> * [script.fn_totp_conferma_device](/dbzero/script/funzioni/fn_totp_conferma_device) — il primo intervallo registrato
> * [script.fn_registra_tentativo_login](/dbzero/script/funzioni/fn_registra_tentativo_login) — l'altra funzione chiamata prima del login
>
> Guide:
>
> * [Risorse umane e accessi — Secondo fattore](/guide/risorse-umane-e-accessi#secondo-fattore-di-autenticazione) — il flusso del login col secondo fattore

---

### 🎯 Scopo Principale

Fa valere un codice del secondo fattore una volta sola.

All'accesso il backend verifica il codice e passa il numero del suo intervallo di trenta secondi; il database lo accetta solo se è successivo all'ultimo usato, e lo registra. Così diventa monouso anche il passaggio di sfida del login in due passi.

---

### Confronto e scrittura sono una cosa sola

Lo stesso codice due volte, o un codice di un intervallo già superato, è rifiutato. Due accessi simultanei con lo stesso codice: ne passa uno solo, perché il confronto con l'ultimo intervallo e la sua scrittura avvengono nella stessa operazione sulla riga.

---

### Si chiama prima del login

Nessun utente è ancora in sessione: il backend la chiama dopo la password. Un codice **sbagliato** non arriva qui: lo rifiuta il backend, che lo conta come una password sbagliata.

---

### Codici errore

* `E_AUTH_CHIAMATA_NON_VALIDA` — credenziale non valida, o intervallo mancante o negativo.
* `E_TOTP_PASSO_GIA_USATO` — l'intervallo non è successivo all'ultimo usato.
* `E_TOTP_DEVICE_ASSENTE` — la persona non ha un dispositivo attivo.

---

### Test

* `test-totp-device-verbi-v1.sql` — il riuso dello stesso intervallo e di uno superato.

---

### Note di migrazione

* 2026-09-29 — nasce col secondo fattore (brief-db-secondo-fattore-totp).

---

{% include-markdown "signature-core.md" %}
