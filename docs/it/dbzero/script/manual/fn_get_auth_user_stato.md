## 📘 Documentazione Concettuale – Funzione `script.fn_get_auth_user_stato`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento viste:
>
> * [dbops.vw_processi_roster](/dbzero/dbops/views/vw_processi_roster) — l'elenco delle identità dei processi, che la usa per sapere se l'utente è attivo
> * [dbops.vw_credenziali_da_sanare](/dbzero/dbops/views/vw_credenziali_da_sanare) — il controllo delle credenziali, che la usa per lo stesso motivo
>
> Approfondimento funzioni:
>
> * [script.fn_scope_identita_processo](/dbzero/script/funzioni/fn_scope_identita_processo) — il perimetro dell'identità di un processo
>
> Guide:
>
> * [Processi automatici: classe e identità](/guide/processi-automatici-classe-e-identita) — l'utente tecnico e il suo stato

---

### 🎯 Scopo Principale

Dice, per un utente di Django, come si chiama e se è attivo. Se l'utente non c'è, restituisce zero righe.

---

### ⭐ Il database chiama Django, non ci si appoggia

Le tabelle dello schema `django` le crea Django al suo avvio, dopo le migrazioni del database. Una vista, una
chiave esterna o una colonna calcolata che le nomina si controlla alla creazione, e su un database nuovo fallisce;
una funzione si risolve alla prima esecuzione e si crea senza problemi.

Ne esce la regola: il database può chiedere qualcosa a Django, non può dipendere strutturalmente dalle sue
tabelle. Una vista o una funzione che ha bisogno dello stato di un utente Django passa da qui.

---

### ⚠️ Zero righe non è un errore

Non è una funzione chiamata da una schermata: è la chiave di un collegamento. Un utente cancellato deve far sparire
la riga in cui la si usa (il comportamento prudente), non far fallire la lettura di tutto l'elenco: per questo non
c'è un guard sul parametro.

---

### Chi la usa

* `dbops.vw_processi_roster` e `dbops.vw_credenziali_da_sanare`;
* `script.fn_scope_identita_processo`, che accetta l'identità di un processo solo se l'utente è attivo.

---

### Che cosa non fa

* Non decide se un'identità può lavorare: quella domanda ha più condizioni, e questa ne è una.
* Non ha privilegi propri (INVOKER): chi la esegue legge `django.auth_user` con i propri permessi.

---

### Note di migrazione

* 2026-09-05 — nasce quando una vista nuova che nominava `django.auth_user` ha fermato la migrazione su un
  database ricostruito da zero.

---

{% include-markdown "signature-core.md" %}
