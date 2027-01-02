## 📘 Documentazione Concettuale – Funzione `vendite.fn_cancel_lotto_task_run`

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
> * [vendite.fn_annulla_lotto_da_draft](/dbzero/vendite/funzioni/fn_annulla_lotto_da_draft) — la chiama per ogni corsa del lotto annullato
> * [vendite.fn_lotto_riapri_in_bozza](/dbzero/vendite/funzioni/fn_lotto_riapri_in_bozza) — la chiama per ogni corsa del lotto riaperto
> * [vendite.fn_resolve_lotto_task_execution_mode](/dbzero/vendite/funzioni/fn_resolve_lotto_task_execution_mode) — dopo un annullo il task si rifà
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la corsa di un task, in diagramma

---

### 🎯 Scopo Principale

Chiude la corsa di un task di un lotto con l'esito `ANNULLATO`: il lavoro che aveva prodotto non c'è più, e al giro dopo il task si
esegue di nuovo.

---

### Annullare non è cancellare

La riga resta, con la sua ora di fine, e il giro dopo apre un tentativo nuovo: la storia si legge per intero. Vale anche su una
corsa completata, ed è il caso normale: l'annullo del lotto e il ritorno in bozza chiudono così tutte le corse, perché una corsa
completata farebbe saltare il task.

I metadati passati si aggiungono a quelli della corsa: chi chiama ci scrive il motivo. Il codice e il messaggio di una corsa
fallita restano.

---

### Codici errore

Sono quelli della sede comune: una corsa mancante o che non esiste risponde `E_GENERICO`.

---

### Test

* `db/pgtap/vendite/test-fatturazione-pipeline-task-runtime.sql` — dopo l'annullo il task si esegue di nuovo.

---

{% include-markdown "signature-core.md" %}
