## 📘 Documentazione Concettuale – Funzione `vendite.fn_complete_lotto_task_run`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_task_runs](/dbzero/vendite/tabelle/fatturazione_lotti_task_runs) — la corsa che si chiude
>
> Approfondimento funzioni:
>
> * [vendite.fn_set_runtime_task_run_esito](/dbzero/vendite/funzioni/fn_set_runtime_task_run_esito) — la sede unica della chiusura
> * [vendite.fn_resolve_lotto_task_execution_mode](/dbzero/vendite/funzioni/fn_resolve_lotto_task_execution_mode) — dopo un completato il task si salta
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la corsa di un task, in diagramma

---

### 🎯 Scopo Principale

Chiude la corsa di un task di un lotto con l'esito `COMPLETATO` e l'ora di fine.

---

### ⚠️ Completato vuol dire «al rilancio si salta»

Chi decide se rifare un task guarda la sua ultima corsa, e una corsa completata lo fa saltare. Un task che ha finito il giro ma ha
lasciato indietro delle fatture in errore non si chiude così: si chiude in errore
([vendite.fn_fail_lotto_task_run](/dbzero/vendite/funzioni/fn_fail_lotto_task_run)), altrimenti la correzione fatta a monte non
verrebbe mai riletta.

I metadati passati si aggiungono a quelli della corsa.

---

### Codici errore

Sono quelli della sede comune: una corsa mancante o che non esiste risponde `E_GENERICO`.

---

### Test

* `db/pgtap/vendite/test-fatturazione-pipeline-task-runtime.sql` — dopo il completamento il task si salta.

---

{% include-markdown "signature-core.md" %}
