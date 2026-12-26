## 📘 Documentazione Concettuale – Funzione `script.fn_check_credenziale_eliminabile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_elimina_credenziale](/dbzero/script/funzioni/fn_elimina_credenziale) — il verbo che la chiama e solleva il primo motivo
> * [script.fn_credenziale_ha_vesti](/dbzero/script/funzioni/fn_credenziale_ha_vesti) — la regola «ha almeno una veste»
> * [script.fn_check_ponte_django_presente](/dbzero/script/funzioni/fn_check_ponte_django_presente) — la spia dei legami verso le credenziali
> * [script.fn_tabelle_che_trattengono](/dbzero/script/funzioni/fn_tabelle_che_trattengono) — dove sta la storia, letto dai vincoli
> * [script.fn_check_credenziale_bloccabile](/dbzero/script/funzioni/fn_check_credenziale_bloccabile) — la gemella del blocco
>
> Guide:
>
> * [Linee guida SQL](/linee-guida-sql) — §12.5, le azioni per riga: la madre chiama la check

---

### 🎯 Scopo Principale

Dice perché una credenziale non si può eliminare; se si può, risponde con un elenco vuoto.

La stessa risposta serve a due lettori:

* la scheda **«Altri accessi»** nel backend, che spegne «Elimina accesso» e mostra il motivo;
* il **verbo dell'eliminazione**, che la chiama e rifiuta con il primo motivo.

Il pulsante spento e il rifiuto non possono dire due cose diverse.

---

### I motivi, in ordine

| Ordine | Motivo | Quando |
| --- | --- | --- |
| 1 | `CON_VESTI` | la credenziale ha almeno una veste, anche spenta: appartiene a una persona o a un processo, e la sua storia è sua |
| 2 | `STORIA_NON_VERIFICABILE` | il database non ha il legame fra la veste e la sua credenziale (succede su un'installazione nuova, prima che Django crei le sue tabelle): senza, non si sa dove sia la storia. Un legame sorello nato da solo non basta |
| 3 | `CON_STORIA` | la credenziale non ha vesti ma compare già fra i dati registrati: il motivo dice in quali tabelle |

Il primo motivo è quello che il pulsante mostra e che il verbo usa per rifiutare. Se la credenziale ha vesti, la storia
non si cerca nemmeno; se i legami mancano, nemmeno.

---

### ⭐ Dove sta la storia non è scritto a mano

La funzione la legge dai vincoli del database, con `fn_tabelle_che_trattengono`: conta una tabella che tiene la
credenziale con un vincolo che impedisce la cancellazione. Le righe che se ne andrebbero con la credenziale non contano.
Una tabella nuova che nomina una credenziale entra da sola.

---

### Nel dubbio rifiuta, e risponde uguale a tutti

* Su un database dove i legami sono nati solo in parte la storia non si vede tutta: la credenziale resta, col motivo
  `STORIA_NON_VERIFICABILE`, invece di andarsene lasciando righe senza padrone.
* Gira coi diritti del proprietario: la storia si cerca anche dove chi chiede non vedrebbe le righe. Il motivo è uno
  stato, non una visibilità; restituisce solo i nomi delle tabelle.
* Non rifiuta niente da sola: **elenca**. A rifiutare è il verbo.

---

### Codici errore

* `E_AUTH_CHIAMATA_NON_VALIDA` — credenziale assente o non positiva.
* `E_CREDENZIALE_CON_VESTI`, `E_CREDENZIALE_STORIA_NON_VERIFICABILE`, `E_CREDENZIALE_CON_STORIA` — non li solleva: sono i
  codici che porta nei motivi.

---

### Test

* `test-elimina-credenziale-v1.sql` — i tre motivi e l'eliminazione di una credenziale senza veste.
* `test-credenziale-di-prova-fk-v1.sql` — le tabelle che seguono la credenziale nella cancellazione.
* `test-rubinetto-primo-motivo-v1.sql` — il verbo solleva il primo motivo.

---

### Note di migrazione

* 2026-10-06 — nasce con l'eliminazione delle credenziali senza veste.
* 2026-10-28 — la ricerca della storia passa a `script.fn_tabelle_che_trattengono`, che serve anche all'eliminazione di
  una versione di listino. La regola non cambia.
* 2026-11-29 — la domanda «i legami ci sono?» passa a `script.fn_check_ponte_django_presente`. Prima bastava un legame
  qualunque della veste verso una credenziale: quando quello dell'autore della revoca è nato da solo, la check dichiarava
  eliminabile una credenziale con storia.

---

{% include-markdown "signature-core.md" %}
