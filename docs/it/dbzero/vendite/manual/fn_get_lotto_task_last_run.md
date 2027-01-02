## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_lotto_task_last_run`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_task_runs](/dbzero/vendite/tabelle/fatturazione_lotti_task_runs) — le corse dei task
>
> Approfondimento funzioni:
>
> * [vendite.fn_resolve_lotto_task_execution_mode](/dbzero/vendite/funzioni/fn_resolve_lotto_task_execution_mode) — legge la stessa ultima corsa, e ne ricava che cosa fare
> * [vendite.fn_list_lotto_task_runs](/dbzero/vendite/funzioni/fn_list_lotto_task_runs) — l'elenco di tutte le corse

---

### 🎯 Scopo Principale

Restituisce l'ultima corsa di un task, per un lotto e uno stato del documento: esito, tentativo, tempi, errore e metadati.

---

### Quale corsa è l'ultima

Quella col tentativo più alto; a parità, la riga più recente. Uno stato del documento vuoto si confronta come un valore: trova le
corse senza stato. Se il task non è mai partito non torna nessuna riga.

Non guarda se la corsa è attiva, e nemmeno lo fa chi decide se rifare il task: conta l'esito.

---

### ⚠️ Che cosa oggi non copre

* Nessun oggetto del database né il backend la chiama: la prova solo un test. Chi decide che cosa fare di un task fa la stessa
  lettura per conto suo (LO-21).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — manca il lotto o il codice del task.

---

### Test

* `db/pgtap/vendite/test-fatturazione-pipeline-task-runtime.sql` — l'ultima corsa dopo un errore.

---

{% include-markdown "signature-core.md" %}
