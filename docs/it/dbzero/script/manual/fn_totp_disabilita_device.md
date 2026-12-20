## 📘 Documentazione Concettuale – Funzione `script.fn_totp_disabilita_device`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.auth_totp_device](/dbzero/config/tabelle/auth_totp_device) — il dispositivo che si cancella
> * [dbops.sessioni_utente](/dbzero/dbops/tabelle/sessioni_utente) — dove resta la traccia della disattivazione
>
> Approfondimento funzioni:
>
> * [dbops.fn_sessione_del_migratore](/dbzero/dbops/funzioni/fn_sessione_del_migratore) — chi amministra il database, collegato al server
> * [script.fn_guard_super_admin](/dbzero/script/funzioni/fn_guard_super_admin) — l'amministratore che agisce per un altro
>
> Guide:
>
> * [Risorse umane e accessi — Secondo fattore](/guide/risorse-umane-e-accessi#secondo-fattore-di-autenticazione) — disattivazione e sblocco dal server

---

### 🎯 Scopo Principale

Disattiva il secondo fattore di una persona cancellando il dispositivo: segreto e codici di recupero spariscono.

Se la persona ha l'obbligo, al prossimo accesso il backend la riporta alla configurazione.

---

### Chi può disattivare

* La **persona stessa**, senza motivo.
* Un **`SUPER_ADMIN`**, per un altro, con un motivo.
* ⭐ **Chi amministra il database**, collegato al server, per un altro e con un motivo. È il caso senza via d'uscita: l'unico amministratore che perde telefono e codici non avrebbe nessuno che lo aiuti. L'applicazione non arriva a questa strada.

---

### La traccia: dal backend o dalla funzione

Chi, quando e perché: dall'applicazione la traccia la scrive il backend nel registro degli accessi. Dal server il backend non c'è, e la scrive la funzione stessa nello stesso registro, come evento `TOTP_DISABILITATO`, col motivo, chi agisce e il ruolo che si è collegato. La traccia e la cancellazione sono la stessa operazione: se la traccia non si scrive, il dispositivo resta.

---

### Codici errore

* `E_TOTP_MOTIVO_OBBLIGATORIO` — chi agisce per un altro non ha dato un motivo.
* `E_PERMESSO_NEGATO` — chi agisce per un altro non è `SUPER_ADMIN` né la sessione del migratore (dal guard).
* `E_AUTH_CHIAMATA_NON_VALIDA` — credenziale assente o non valida.
* `E_TOTP_DEVICE_ASSENTE` — la persona non ha un dispositivo.

---

### Test

* `test-totp-device-verbi-v1.sql` — la persona stessa, il `SUPER_ADMIN` col motivo, il motivo mancante.
* `test-totp-disabilita-migratore-v1.sql` — lo sblocco dalla sessione del migratore e la traccia che lascia.

---

### Note di migrazione

* 2026-09-29 — nasce col secondo fattore; la sera stessa Tid decide lo sblocco dal server e la traccia scritta dalla funzione su quella strada (brief-db-secondo-fattore-totp).

---

{% include-markdown "signature-core.md" %}
