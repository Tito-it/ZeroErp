## 📘 Documentazione Concettuale – Funzione `script.fn_totp_registra_device`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.auth_totp_device](/dbzero/config/tabelle/auth_totp_device) — il dispositivo e il suo ciclo di vita
>
> Approfondimento funzioni:
>
> * [script.fn_totp_conferma_device](/dbzero/script/funzioni/fn_totp_conferma_device) — il passo dopo: il primo codice chiude la configurazione
> * [script.fn_check_totp_recovery_hash](/dbzero/script/funzioni/fn_check_totp_recovery_hash) — la forma del mazzo dei codici di recupero
> * [script.fn_guard_utente_stesso](/dbzero/script/funzioni/fn_guard_utente_stesso) — chi può farlo
>
> Guide:
>
> * [Risorse umane e accessi — Secondo fattore](/guide/risorse-umane-e-accessi#secondo-fattore-di-autenticazione) — il flusso della configurazione

---

### 🎯 Scopo Principale

Comincia la configurazione del secondo fattore: registra il segreto, cifrato dal backend, e i codici di recupero, come hash, con il dispositivo da confermare.

---

### Una configurazione a metà si sostituisce, un dispositivo in uso no

* Se c'era già una configurazione non confermata, la sostituisce: si ricomincia con un QR e codici nuovi, e l'intervallo usato si azzera.
* ⛔ Su un dispositivo **attivo** rifiuta: va prima disattivato. Domanda e scrittura sono una sola operazione, senza una finestra in mezzo.
* Solo la persona stessa configura il proprio dispositivo.

---

### Codici errore

* `E_AUTH_CHIAMATA_NON_VALIDA` — credenziale non valida, segreto vuoto, o codici di recupero che non sono almeno uno, tutti diversi.
* `E_CREDENZIALE_NON_TROVATA` — la credenziale non esiste.
* `E_TOTP_DEVICE_GIA_ATTIVO` — la persona ha già un dispositivo attivo.
* Gli errori di [fn_guard_utente_stesso](/dbzero/script/funzioni/fn_guard_utente_stesso), quando chi agisce non è la persona.

---

### Test

* `test-totp-device-verbi-v1.sql` — la registrazione, la sostituzione di una configurazione a metà, il rifiuto sul dispositivo attivo.

---

### Note di migrazione

* 2026-09-29 — nasce col secondo fattore (brief-db-secondo-fattore-totp).

---

{% include-markdown "signature-core.md" %}
