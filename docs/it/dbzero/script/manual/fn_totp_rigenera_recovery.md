## 📘 Documentazione Concettuale – Funzione `script.fn_totp_rigenera_recovery`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.auth_totp_device](/dbzero/config/tabelle/auth_totp_device) — il dispositivo, che tiene il mazzo dei codici
>
> Approfondimento funzioni:
>
> * [script.fn_check_totp_recovery_hash](/dbzero/script/funzioni/fn_check_totp_recovery_hash) — la forma del mazzo nuovo
> * [script.fn_totp_registra_device](/dbzero/script/funzioni/fn_totp_registra_device) — i codici della configurazione
> * [script.fn_totp_consuma_recovery](/dbzero/script/funzioni/fn_totp_consuma_recovery) — l'uso di un codice
> * [script.fn_guard_utente_stesso](/dbzero/script/funzioni/fn_guard_utente_stesso) — chi può farlo
>
> Guide:
>
> * [Risorse umane e accessi — Secondo fattore](/guide/risorse-umane-e-accessi#secondo-fattore-di-autenticazione) — i codici di recupero

---

### 🎯 Scopo Principale

Sostituisce i codici di recupero del secondo fattore con un mazzo nuovo: i vecchi, usati o no, non valgono più.

Il backend chiede prima un codice del telefono, e mostra i nuovi una volta sola.

---

### Solo la persona stessa, solo su un dispositivo attivo

Rigenera i codici solo la persona a cui appartiene il dispositivo, e solo quando il dispositivo è attivo: durante la configurazione i codici li dà [fn_totp_registra_device](/dbzero/script/funzioni/fn_totp_registra_device). Il mazzo nuovo deve avere almeno un codice, tutti diversi.

---

### Codici errore

* `E_AUTH_CHIAMATA_NON_VALIDA` — credenziale non valida, o codici che non sono almeno uno, tutti diversi.
* `E_TOTP_DEVICE_ASSENTE` — la persona non ha un dispositivo attivo.
* Gli errori di [fn_guard_utente_stesso](/dbzero/script/funzioni/fn_guard_utente_stesso), quando chi agisce non è la persona.

---

### Test

* `test-totp-device-verbi-v1.sql` — la rigenerazione, il rifiuto senza dispositivo attivo, i vecchi codici che non valgono più.

---

### Note di migrazione

* 2026-09-29 — nasce col secondo fattore (brief-db-secondo-fattore-totp).

---

{% include-markdown "signature-core.md" %}
