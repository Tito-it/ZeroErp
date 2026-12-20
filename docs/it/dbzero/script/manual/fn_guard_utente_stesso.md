## 📘 Documentazione Concettuale – Funzione `script.fn_guard_utente_stesso`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.auth_totp_device](/dbzero/config/tabelle/auth_totp_device) — il dispositivo del secondo fattore, la cosa «propria» che oggi protegge
>
> Approfondimento funzioni:
>
> * [script.fn_guard_super_admin](/dbzero/script/funzioni/fn_guard_super_admin) — il gemello: chi agisce dev'essere un super admin
> * [script.fn_utente_di_sessione](/dbzero/script/funzioni/fn_utente_di_sessione) — da dove i chiamanti leggono chi agisce
>
> Guide:
>
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — i guard dei verbi

---

### 🎯 Scopo Principale

Il controllo in prima riga dei verbi che toccano le cose proprie di una credenziale: chi agisce dev'essere la
credenziale su cui si agisce, altrimenti `E_PERMESSO_NEGATO`.

---

### Le regole

* Chi agisce lo passa il chiamante, letto con `script.fn_utente_di_sessione`.
* Nessun utente in sessione vale «no»: il rifiuto c'è anche allora, e il contesto del log lo dice.
* Il codice è lo stesso di ogni permesso negato, del backend e di `script.fn_guard_super_admin`.
* Protegge da un backend che sbaglia l'utente della richiesta, non da uno manomesso: l'utente lo dichiara il backend.

---

### Chi la usa

I verbi del dispositivo del secondo fattore che solo il titolare può fare:

* `script.fn_totp_registra_device`;
* `script.fn_totp_conferma_device`;
* `script.fn_totp_rigenera_recovery`.

La disattivazione del dispositivo (`script.fn_totp_disabilita_device`) non lo usa: la può fare anche un super admin o
la sessione del migratore, con un motivo, e ha un controllo suo.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi agisce non è la credenziale su cui agisce, o non c'è un utente in sessione.

---

### Test

* `db/pgtap/config/test-totp-device-verbi-v1.sql` — i verbi del dispositivo, col rifiuto a un utente diverso.
* `db/pgtap/config/test-totp-porta-v1.sql` — la forma delle funzioni del secondo fattore (INVOKER).

---

### Note di migrazione

* 2026-09-29 — nasce col secondo fattore.

---

{% include-markdown "signature-core.md" %}
