## 📘 Documentazione Concettuale – Funzione `script.fn_check_totp_recovery_hash`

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
> * [script.fn_totp_registra_device](/dbzero/script/funzioni/fn_totp_registra_device) — il primo mazzo, alla configurazione
> * [script.fn_totp_rigenera_recovery](/dbzero/script/funzioni/fn_totp_rigenera_recovery) — un mazzo nuovo al posto del vecchio
>
> Guide:
>
> * [Risorse umane e accessi — Secondo fattore](/guide/risorse-umane-e-accessi#secondo-fattore-di-autenticazione) — il flusso del secondo fattore

---

### 🎯 Scopo Principale

Dice se un mazzo nuovo di codici di recupero del secondo fattore ha la forma giusta: almeno un codice, tutti testi non vuoti, nessun doppione.

Risponde sì o no e non solleva: un valore assente, o che non è un elenco, riceve «no». I codici arrivano già come hash, calcolati dal backend: il formato dell'hash è suo, e qui non si controlla.

---

### I doppioni contano

Consumare un codice lo toglie dal mazzo per valore: due codici uguali sparirebbero insieme, e la persona ne avrebbe uno in meno di quanti crede.

---

### Un mazzo vuoto è uno stato, non un mazzo nuovo

Un dispositivo che ha finito i codici ha il mazzo vuoto, ed è uno stato normale. Un mazzo **nuovo** vuoto invece non si accetta. Per questo la regola è un controllo dei verbi che scrivono un mazzo nuovo, e non un vincolo della tabella.

---

### Test

* `test-totp-device-verbi-v1.sql` — la forma del mazzo nei verbi di registrazione e di rigenerazione.
* `test-totp-porta-v1.sql` — la funzione fra quelle della porta del dispositivo.

---

### Note di migrazione

* 2026-09-29 — nasce col secondo fattore (brief-db-secondo-fattore-totp).

---

{% include-markdown "signature-core.md" %}
