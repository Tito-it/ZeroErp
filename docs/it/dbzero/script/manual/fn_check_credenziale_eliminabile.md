## 📘 Documentazione Concettuale – Funzione `script.fn_check_credenziale_eliminabile()`

> **Ultimo aggiornamento**: 29 novembre 2026

> 👀 **Vedi anche**
>
> **Chi la chiama:** [fn_elimina_credenziale](/dbzero/script/funzioni/fn_elimina_credenziale)
>
> **La regola delle vesti:** [fn_credenziale_ha_vesti](/dbzero/script/funzioni/fn_credenziale_ha_vesti)
>
> **La gemella del blocco:** [fn_check_credenziale_bloccabile](/dbzero/script/funzioni/fn_check_credenziale_bloccabile)
>
> **La spia del ponte django:** [fn_check_ponte_django_presente](/dbzero/script/funzioni/fn_check_ponte_django_presente)
>
> **La regola di casa:** [linee guida SQL §12.5](/linee-guida-sql)

---

### 🎯 Scopo Principale
(scritta il 06-10-2026)

Dice **perché una credenziale non si può eliminare**. Se si può, risponde con un
elenco vuoto.

La stessa risposta serve a due lettori:

* la scheda **«Altri accessi»**, che spegne «Elimina accesso» e mostra il motivo;
* il **verbo dell'eliminazione**, che la chiama e rifiuta con il primo motivo.

Il pulsante spento e il rifiuto non possono dire due cose diverse: la regola sta
scritta in un posto solo.

---

### I motivi, in ordine

| Ordine | Motivo | Quando |
| --- | --- | --- |
| 1 | `CON_VESTI` | la credenziale ha almeno una veste, anche spenta: appartiene a una persona o a un processo, e la sua storia è sua |
| 2 | `STORIA_NON_VERIFICABILE` | il database non ha i legami fra le credenziali e il resto dei dati (succede su un'installazione nuova): senza, non si sa dove sia la sua storia. Lo dice la spia comune [fn_check_ponte_django_presente](/dbzero/script/funzioni/fn_check_ponte_django_presente), che guarda il legame fra la veste e la sua credenziale: un legame nato da solo, senza i suoi fratelli, non basta |
| 3 | `CON_STORIA` | la credenziale non ha vesti ma compare già fra i dati registrati (documenti, email, eventi…): il motivo dice dove |

L'ordine conta: il primo motivo è quello che il pulsante mostra e che il verbo
usa per rifiutare. Se la credenziale ha vesti, la storia non si cerca nemmeno.

---

### Regole

* Non rifiuta niente da sola: **elenca**. A rifiutare è il verbo.
* **Dove sta la storia non è scritto a mano**: la funzione lo legge dai legami del
  database, con il building block comune
  [fn_tabelle_che_trattengono](/dbzero/script/funzioni/fn_tabelle_che_trattengono). Una tabella
  nuova che nomina una credenziale entra da sola.
* **Nel dubbio rifiuta.** Su un database dove i legami sono nati solo in parte la
  storia non si vede tutta: la credenziale resta, col motivo
  `STORIA_NON_VERIFICABILE`, invece di andarsene lasciando righe senza padrone.
* Risponde allo stesso modo **chiunque la chieda**: la storia si cerca anche
  dove chi guarda non vedrebbe le righe. Restituisce solo i nomi delle tabelle.

---

### Storia

* 2026-10-06 — nasce (`20261006-13`). Brief: brief-db-elimina-credenziale-senza-veste.
* 2026-10-28 — la ricerca della storia passa al building block comune
  `script.fn_tabelle_che_trattengono`, che serve anche all'eliminazione di una versione di
  listino (`20261028-35`). La regola non cambia.
* 2026-11-29 — la domanda «i legami ci sono?» passa alla spia comune
  `script.fn_check_ponte_django_presente` (`20261128-29`, `-30`). Prima bastava un legame
  qualunque della veste verso la credenziale: quando quello dell'autore della revoca è nato da
  solo (`20261127-47`), la check dichiarava eliminabile una credenziale con storia.

{% include-markdown "signature-core.md" %}
