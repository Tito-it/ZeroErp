## 📘 Documentazione Concettuale – Funzione `vendite.fn_fail_lotto_task_run`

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
> * [vendite.fn_resolve_lotto_task_execution_mode](/dbzero/vendite/funzioni/fn_resolve_lotto_task_execution_mode) — dopo un errore il task riprende, o chiede un reset
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la corsa di un task, in diagramma

---

### 🎯 Scopo Principale

Chiude la corsa di un task di un lotto con l'esito `ERRORE`, e scrive il codice e il messaggio di ciò che è andato storto.

---

### Una corsa in errore dice sempre qualcosa

Se il codice o il messaggio mancano valgono `E_GENERICO` e «Errore task». I metadati passati si aggiungono a quelli della corsa.

---

### Vale anche per un giro riuscito a metà

Un task che ha lavorato le fatture sane e ne ha lasciata una in errore si chiude così, anche se la sua transazione è andata a buon
fine. È ciò che al rilancio lo fa ripartire: una corsa completata si salterebbe, e la correzione fatta a monte non verrebbe mai
riletta.

---

### Codici errore

Sono quelli della sede comune: una corsa mancante o che non esiste risponde `E_GENERICO`.

---

### Test

* `db/pgtap/vendite/test-fatturazione-pipeline-task-runtime.sql` — dopo un errore il task riprende o chiede un reset, secondo la
  sua policy.

---

{% include-markdown "signature-core.md" %}
