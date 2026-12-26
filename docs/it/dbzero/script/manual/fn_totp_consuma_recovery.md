## 📘 Documentazione Concettuale – Funzione `script.fn_totp_consuma_recovery`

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
> * [script.fn_totp_rigenera_recovery](/dbzero/script/funzioni/fn_totp_rigenera_recovery) — un mazzo nuovo, quando i codici finiscono
>
> Guide:
>
> * [Risorse umane e accessi — Secondo fattore](/guide/risorse-umane-e-accessi#secondo-fattore-di-autenticazione) — l'accesso senza telefono

---

### 🎯 Scopo Principale

Fa entrare una persona senza telefono con un codice di recupero, che dopo non vale più.

La funzione dice quanti codici restano, così il backend può avvisare quando stanno finendo.

---

### Un codice, una volta sola

Il database riceve l'hash del codice, mai il codice in chiaro, e lo toglie dal mazzo. Togliere e contare sono una sola operazione sulla riga: due accessi simultanei con lo stesso codice non passano tutti e due.

---

### Si chiama prima del login

Nessun utente è ancora in sessione: il backend la chiama dopo aver verificato la password, al posto del codice del telefono. Vale solo su un dispositivo attivo.

---

### Codici errore

* `E_AUTH_CHIAMATA_NON_VALIDA` — credenziale non valida o hash del codice vuoto.
* `E_TOTP_RECOVERY_NON_VALIDO` — il codice non è nel mazzo: mai esistito o già usato.
* `E_TOTP_DEVICE_ASSENTE` — la persona non ha un dispositivo attivo.

---

### Test

* `test-totp-device-verbi-v1.sql` — il consumo, il codice già usato, il conteggio di quelli rimasti.

---

### Note di migrazione

* 2026-09-29 — nasce col secondo fattore (brief-db-secondo-fattore-totp).

---

{% include-markdown "signature-core.md" %}
