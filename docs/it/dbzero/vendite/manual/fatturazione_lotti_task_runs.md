## 📘 Documentazione Concettuale – Tabella `vendite.fatturazione_lotti_task_runs`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto
> * [vendite.fatturazione_pipeline](/dbzero/vendite/tabelle/fatturazione_pipeline) — lo step da cui viene il task
> * [vendite.fatturazione_pipeline_task_policy](/dbzero/vendite/tabelle/fatturazione_pipeline_task_policy) — come si riparte dopo un errore
>
> Approfondimento viste:
>
> * [script.vw_giornale_entita](/dbzero/script/views/vw_giornale_entita) — le corse nel giornale del lotto
>
> Approfondimento funzioni:
>
> * [vendite.fn_start_lotto_task_run](/dbzero/vendite/funzioni/fn_start_lotto_task_run) — apre una corsa
> * [vendite.fn_set_runtime_task_run_esito](/dbzero/vendite/funzioni/fn_set_runtime_task_run_esito) — la chiude con un esito
> * [vendite.fn_resolve_lotto_task_execution_mode](/dbzero/vendite/funzioni/fn_resolve_lotto_task_execution_mode) — legge l'ultima corsa e decide che cosa fare
> * [vendite.fn_list_lotto_task_runs](/dbzero/vendite/funzioni/fn_list_lotto_task_runs) — l'elenco a video
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la corsa di un task, in diagramma
> * [Tracciamento processi e job](/guide/analisi-tracciamento-processi-e-job) — i livelli del tracciamento
> * [Audit e tracciabilità](/guide/audit-e-tracciabilita) — quanto si conservano le righe

---

### 🎯 Scopo Principale

`vendite.fatturazione_lotti_task_runs` tiene le corse dei task della pipeline: una riga per ogni tentativo di un task su un lotto, con
esito, tempi ed errore.

Serve due lettori: l'operatore, che vede che cosa è successo, e la pipeline, che al giro dopo decide da qui se un task si salta, si rifà o
riprende.

---

### ⭐ Un tentativo è una riga, e non si riapre

Ogni volta che un task parte nasce una riga, col tentativo successivo per lotto, stato del documento e task. Chiude con un esito:
`COMPLETATO`, `ERRORE` o `ANNULLATO`. La storia dei tentativi resta leggibile per intero.

Il numero di tentativo è unico per quella terna. ⚠️ L'unicità non vale se lo stato del documento è vuoto: la colonna lo ammette, ma la
pipeline lo scrive sempre.

Inizio e fine stanno sull'orologio della scrittura, non su quello della transazione: la fine non può precedere l'inizio.

---

### ⚠️ Conta l'esito, non `attivo`

Una riga nasce attiva, e nessuna funzione la spegne: nemmeno l'annullo del lotto o il ritorno in bozza, che chiudono le corse con un
**esito**. Chi decide se rifare un task non guarda il flag. `attivo` toglie una corsa dall'elenco a video e dalle corse che i verbi
d'uscita annullano.

---

### Il filo della corsa

Il filo (`correlation_id`) dice quale **passata** del runner ha prodotto la riga, ed è lo stesso scritto sugli eventi di quella passata. Non è il
marchio del lotto, che non cambia mai, e non è l'id della transazione, perché una passata ne attraversa più di una. Vuoto vuol dire che
chi ha aperto la corsa non l'ha detto.

---

### Le righe scadono

Ogni riga nasce con la sua scadenza (`cleanup_at`), contata dall'inizio della corsa. Il termine sta nella regola di conservazione di
`dbops`, non qui; senza una regola la riga non scade. Scade insieme agli altri registri che formano il giornale del lotto.

---

### Chi vede le corse

La riga non ha un'azienda sua: la prende dal lotto. L'operatore vede e scrive solo le corse dei lotti del suo perimetro.

---

### Test

* `db/pgtap/vendite/test-fatturazione-pipeline-task-runtime.sql` — tentativi, esiti e che cosa ne fa il giro dopo.
* `db/pgtap/vendite/test-registri-log-orario-reale.sql` — l'orologio della scrittura.
* `db/pgtap/rls/test-rls-lotti-satelliti.sql` — il perimetro, preso dal lotto.

---

### Note di migrazione

* 2026-08-22 — il filo della corsa; le righe di prima non lo hanno.
* 2026-08-24 — inizio e fine passano all'orologio della scrittura.

---

{% include-markdown "signature-core.md" %}
