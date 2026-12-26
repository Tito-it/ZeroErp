## 📘 Documentazione Concettuale – Funzione `script.fn_sblocca_credenziale`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.credenziali](/dbzero/config/tabelle/credenziali) — dove sta il blocco
>
> Approfondimento funzioni:
>
> * [script.fn_blocca_credenziale](/dbzero/script/funzioni/fn_blocca_credenziale) — il gesto contrario
> * [script.fn_guard_super_admin](/dbzero/script/funzioni/fn_guard_super_admin) — chi può farlo

---

### 🎯 Scopo Principale

Toglie il blocco dell'amministratore da una credenziale. È l'unica strada: il blocco non scade da solo e il reset della password non lo toglie.

---

### Che cosa fa e che cosa no

* Solo un **SUPER_ADMIN**: è il primo controllo, sull'utente di sessione.
* **Non tocca i tentativi sbagliati**: chi viene sbloccato ritrova il freno sulle macchine com'era. Li azzerano un
  accesso riuscito o un reset della password.
* Sbloccare una credenziale che non è bloccata, o che non ha ancora una riga in `config.credenziali`, non fa niente.

---

### Codici errore

* `E_AUTH_CHIAMATA_NON_VALIDA` — credenziale assente o non positiva.
* `E_CREDENZIALE_NON_TROVATA` — l'utente Django non esiste.
* Gli errori di `fn_guard_super_admin` per chi non è SUPER_ADMIN.

---

### Test

* `test-credenziale-blocco-admin-v1.sql` — blocco e sblocco.
* `test-credenziale-di-sistema-v1.sql` — lo sblocco di una credenziale di sistema.

---

### Note di migrazione

* 2026-09-25 — nasce insieme al blocco dell'amministratore.

---

{% include-markdown "signature-core.md" %}
