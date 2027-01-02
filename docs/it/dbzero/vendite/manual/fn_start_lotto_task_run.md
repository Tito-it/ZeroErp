## 📘 Documentazione Concettuale – Funzione `vendite.fn_start_lotto_task_run`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_task_runs](/dbzero/vendite/tabelle/fatturazione_lotti_task_runs) — la riga che si apre
> * [vendite.event_log](/dbzero/vendite/tabelle/event_log) — gli eventi che portano lo stesso filo della corsa
>
> Approfondimento funzioni:
>
> * [vendite.fn_resolve_lotto_task_execution_mode](/dbzero/vendite/funzioni/fn_resolve_lotto_task_execution_mode) — decide prima se il task va eseguito
> * [vendite.fn_set_runtime_task_run_esito](/dbzero/vendite/funzioni/fn_set_runtime_task_run_esito) — chiude la corsa, sullo stesso orologio
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la corsa di un task, in diagramma

---

### 🎯 Scopo Principale

Apre la corsa di un task su un lotto, `IN_ESECUZIONE`, e le dà il numero di tentativo.

---

### Il tentativo si conta per lotto, stato del documento e task

Ogni corsa è una riga nuova, col numero successivo a quello più alto della stessa terna. Una riga non si riapre: la storia dei
tentativi resta tutta. Anche lo stato del documento vuoto fa parte della terna, e due corse senza stato si contano insieme.

Con la corsa si salvano la pipeline, la fase e i metadati del momento.

---

### ⭐ Il filo della corsa

Il filo (`correlation_id`) è un identificativo che il runner genera **una volta per passata** e scrive su tutto ciò che quella
passata produce: gli eventi e i tentativi dei task. Risponde a una domanda: *«queste righe appartengono alla stessa passata?»*.

* ⚠️ **Non è l'identificativo del lotto**, che nasce col lotto e non cambia mai: due passate dello stesso lotto lo
  condividerebbero.
* ⚠️ **Non è l'identificativo della transazione**: una passata attraversa più transazioni. Le due cose rispondono a domande diverse
  e servono entrambe.
* ⚠️ **È facoltativo, e se non arriva resta vuoto.** Non viene inventato: un filo che non lega nessun'altra riga sembra un filo ma
  non ricuce niente, mentre un vuoto si può contare.

---

### ⭐ L'inizio è quello della scrittura

L'ora d'inizio è quella del momento, non quella della transazione, e la chiusura usa lo stesso orologio. Con due orologi diversi un
tentativo aperto e chiuso nella stessa transazione finirebbe prima di cominciare, e il vincolo della tabella lo rifiuterebbe.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — manca il lotto, la pipeline o il codice del task. È un errore tecnico: quei valori li produce
  solo chi ha scritto la chiamata.

---

### Test

* `db/pgtap/vendite/test-fatturazione-pipeline-task-runtime.sql` — i tentativi che crescono e il filo scritto sulla corsa.
* `db/pgtap/vendite/test-registri-log-orario-reale.sql` — l'orologio della scrittura.

---

### Note di migrazione

* 2026-08-22 — prende il filo della corsa; le righe di prima non lo hanno.
* 2026-08-24 — l'ora d'inizio passa all'orologio della scrittura.

---

{% include-markdown "signature-core.md" %}
