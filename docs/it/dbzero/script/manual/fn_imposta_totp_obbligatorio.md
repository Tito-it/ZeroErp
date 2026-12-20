## 📘 Documentazione Concettuale – Funzione `script.fn_imposta_totp_obbligatorio`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.credenziali](/dbzero/config/tabelle/credenziali) — la sede dell'obbligo imposto alla persona
>
> Approfondimento funzioni:
>
> * [script.fn_totp_obbligatorio](/dbzero/script/funzioni/fn_totp_obbligatorio) — la risposta unica sull'obbligo, con le sue tre ragioni
> * [script.fn_guard_super_admin](/dbzero/script/funzioni/fn_guard_super_admin) — chi può farlo
> * [script.fn_categoria_accesso](/dbzero/script/funzioni/fn_categoria_accesso) — se la credenziale è di una macchina
>
> Guide:
>
> * [Risorse umane e accessi — Secondo fattore](/guide/risorse-umane-e-accessi#secondo-fattore-di-autenticazione) — chi può imporre il secondo fattore

---

### 🎯 Scopo Principale

Accende o spegne l'obbligo del secondo fattore per una persona, per decisione di un amministratore.

È gestione degli accessi, come il blocco della credenziale: la chiede solo un `SUPER_ADMIN`. La riga della credenziale nasce qui se non c'era.

---

### Spegnere l'obbligo toglie solo questa ragione

L'obbligo imposto qui è una delle tre ragioni che [fn_totp_obbligatorio](/dbzero/script/funzioni/fn_totp_obbligatorio) considera. Spegnerlo non toglie il dispositivo già configurato, e non toglie l'obbligo che viene da un profilo privilegiato o dall'entrare per un'azienda.

---

### ⛔ Su una credenziale di sistema l'obbligo non si accende

L'utente di un processo automatico o un sistema esterno non ha un telefono, e l'obbligo lo fermerebbe: accenderlo è rifiutato, da qualunque strada. Spegnerlo invece si può, ed è il rimedio a un obbligo acceso per sbaglio.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi agisce non è `SUPER_ADMIN` (dal guard).
* `E_AUTH_CHIAMATA_NON_VALIDA` — credenziale o valore mancanti.
* `E_CREDENZIALE_NON_TROVATA` — la credenziale non esiste.
* `E_CREDENZIALE_DI_SISTEMA` — si chiede di accendere l'obbligo su una credenziale di sistema.

---

### Test

* `test-totp-obbligo-v1.sql` — l'obbligo imposto sulla credenziale e la risposta che ne segue.
* `test-credenziale-di-sistema-migratore-v1.sql` — il rifiuto sulla credenziale di sistema, anche dalla sessione del migratore.

---

### Note di migrazione

* 2026-09-29 — nasce col secondo fattore (brief-db-secondo-fattore-totp).
* 2026-10-03 — rifiuta l'accensione su una credenziale di sistema (brief-db-credenziale-verbi-amministratore).

---

{% include-markdown "signature-core.md" %}
