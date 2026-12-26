## 📘 Documentazione Concettuale – Funzione `script.fn_check_credenziale_bloccabile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_blocca_credenziale](/dbzero/script/funzioni/fn_blocca_credenziale) — il verbo che la chiama e solleva il primo motivo
> * [script.fn_categoria_accesso](/dbzero/script/funzioni/fn_categoria_accesso) — dice se la credenziale è di sistema
> * [script.fn_check_ultimo_super_admin_attivo](/dbzero/script/funzioni/fn_check_ultimo_super_admin_attivo) — dice se è l'ultimo SUPER_ADMIN
> * [config.trgfn_credenziali_guard_ultimo_super_admin](/dbzero/config/funzioni/trgfn_credenziali_guard_ultimo_super_admin) — la rete per due blocchi simultanei
>
> Guide:
>
> * [Linee guida SQL](/linee-guida-sql) — §12.5, le azioni per riga: la madre chiama la check

---

### 🎯 Scopo Principale

Dice perché una credenziale non si può bloccare; se si può, risponde con un elenco vuoto.

La stessa risposta serve a due lettori:

* il **dettaglio della credenziale** nel backend, che spegne «Blocca accesso» e mostra il motivo invece di lasciar
  premere un pulsante che verrebbe rifiutato;
* il **verbo del blocco**, che la chiama e rifiuta con il primo motivo.

Così il pulsante spento e il rifiuto non possono dire due cose diverse.

---

### I motivi, in ordine

| Ordine | Motivo | Quando |
| --- | --- | --- |
| 1 | `CREDENZIALE_DI_SISTEMA` | è l'accesso di un processo automatico o di un sistema esterno: bloccarlo fermerebbe il suo lavoro |
| 2 | `ULTIMO_SUPER_ADMIN` | è l'ultimo amministratore che può ancora entrare, contato prima del blocco |

Il primo motivo è quello che il pulsante mostra e che il verbo usa per rifiutare. In pratica i due non convivono: una
veste di sistema e una di persona sulla stessa credenziale le rifiuta già il guard della natura.

---

### Elenca, non rifiuta

La check non solleva niente: a rifiutare è il verbo. Il motivo «di sistema» non vale dalla sessione del migratore, la
strada d'emergenza per fermare una credenziale di sistema compromessa: la regola non cambia, è il verbo che in quel caso
lo toglie dall'elenco.

Il guard sulla tabella non la chiama: guarda lo stato dopo la scrittura e resta la rete per due blocchi fatti nello
stesso momento.

---

### Codici errore

* `E_AUTH_CHIAMATA_NON_VALIDA` — credenziale assente o non positiva.
* `E_CREDENZIALE_DI_SISTEMA`, `E_PROFILO_ULTIMO_SUPER_ADMIN` — non li solleva: sono i codici che porta nei motivi.

---

### Test

* `test-credenziale-di-sistema-v1.sql`, `test-credenziale-di-sistema-ultimo-super-admin-v1.sql`,
  `test-credenziale-di-sistema-migratore-v1.sql` — i due motivi e la sessione del migratore.
* `test-rubinetto-primo-motivo-v1.sql` — il verbo solleva il primo motivo.

---

### Note di migrazione

* 2026-10-03 — nasce con i verbi dell'amministratore sulla credenziale.

---

{% include-markdown "signature-core.md" %}
