## 📘 Documentazione Concettuale – Funzione `script.fn_provenienza_nota`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> * [config.credenziali_provenienze_note](/dbzero/config/tabelle/credenziali_provenienze_note) — la memoria, e perché scade
> * [script.fn_check_blocco_login](/dbzero/script/funzioni/fn_check_blocco_login) — salta l'attesa se la risposta è sì
> * [script.fn_registra_tentativo_login](/dbzero/script/funzioni/fn_registra_tentativo_login) — dice l'attesa del prossimo tentativo

---

### 🎯 Scopo Principale

Dice se una credenziale è già entrata con successo da una certa macchina, e se quel ricordo è ancora
valido.

La usano le due funzioni del login, prima e dopo la password: con due regole diverse una direbbe
«aspetta» e l'altra «passa» per lo stesso tentativo.

---

### Quando risponde no

* la credenziale non è mai entrata da lì;
* il ricordo è scaduto, anche se la riga c'è ancora;
* la riga non ha una scadenza: un'esenzione senza termine non vale.

Riceve l'id della riga di `config.credenziali`, non l'utente. Non solleva errori.

---

### Test

* `db/pgtap/config/test-login-provenienza-nota-v1.sql`
* `db/pgtap/config/test-credenziale-login-tempo-v1.sql`

{% include-markdown "signature-core.md" %}
