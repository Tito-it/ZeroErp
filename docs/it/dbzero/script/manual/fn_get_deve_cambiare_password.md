## 📘 Documentazione Concettuale – Funzione `script.fn_get_deve_cambiare_password`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.credenziali](/dbzero/config/tabelle/credenziali) — dove sta l'obbligo
>
> Approfondimento funzioni:
>
> * [script.fn_imposta_deve_cambiare_password](/dbzero/script/funzioni/fn_imposta_deve_cambiare_password) — chi lo scrive
> * [script.fn_get_user_profile](/dbzero/script/funzioni/fn_get_user_profile) — lo legge per il profilo utente
> * [script.fn_get_operatore_detail](/dbzero/script/funzioni/fn_get_operatore_detail) — lo legge per il dettaglio operatore

---

### 🎯 Scopo Principale

Dice se una credenziale deve cambiare la password al prossimo accesso.

---

### L'obbligo è della credenziale

L'obbligo è della credenziale e non della porta: la password è una sola. La riga di `config.credenziali` nasce alla prima
scrittura, e una credenziale che non l'ha ancora risponde **no**: questa funzione è l'unico posto dove quel «no» è
scritto. La leggono il profilo utente, il dettaglio operatore e il backend.

---

### Codici errore

* `E_AUTH_CHIAMATA_NON_VALIDA` — credenziale assente o non positiva.

---

### Test

* `test-credenziale-login-v1.sql` — il cambio password obbligatorio.

---

### Note di migrazione

* 2026-09-25 — nasce; prima l'obbligo stava su ogni veste di `identita_digitali`.

---

{% include-markdown "signature-core.md" %}
