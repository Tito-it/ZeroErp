## 📘 Documentazione Concettuale – Funzione `script.fn_totp_conferma_device`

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
> * [script.fn_totp_registra_device](/dbzero/script/funzioni/fn_totp_registra_device) — il passo prima: la configurazione comincia
> * [script.fn_totp_registra_uso](/dbzero/script/funzioni/fn_totp_registra_uso) — da qui in poi, un codice vale una volta sola
> * [script.fn_guard_utente_stesso](/dbzero/script/funzioni/fn_guard_utente_stesso) — chi può farlo
>
> Guide:
>
> * [Risorse umane e accessi — Secondo fattore](/guide/risorse-umane-e-accessi#secondo-fattore-di-autenticazione) — il flusso della configurazione

---

### 🎯 Scopo Principale

Chiude la configurazione del secondo fattore: il backend ha verificato il primo codice, e il dispositivo diventa attivo.

L'intervallo di quel primo codice è il primo registrato: da lì parte la regola «un codice vale una volta sola» di [fn_totp_registra_uso](/dbzero/script/funzioni/fn_totp_registra_uso).

---

### Solo la persona stessa

Conferma il dispositivo solo la persona a cui appartiene. Un dispositivo da confermare non ha ancora intervalli usati: qui non si controlla il riuso di un codice.

---

### Codici errore

* `E_AUTH_CHIAMATA_NON_VALIDA` — credenziale non valida, o intervallo mancante o negativo.
* `E_TOTP_DEVICE_GIA_ATTIVO` — il dispositivo è già confermato.
* `E_TOTP_DEVICE_ASSENTE` — la persona non ha un dispositivo da confermare.
* Gli errori di [fn_guard_utente_stesso](/dbzero/script/funzioni/fn_guard_utente_stesso), quando chi agisce non è la persona.

---

### Test

* `test-totp-device-verbi-v1.sql` — la conferma nel ciclo di vita, chi può farla, i due rifiuti.

---

### Note di migrazione

* 2026-09-29 — nasce col secondo fattore (brief-db-secondo-fattore-totp).

---

{% include-markdown "signature-core.md" %}
