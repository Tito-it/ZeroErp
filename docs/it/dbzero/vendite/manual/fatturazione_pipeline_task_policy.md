## 📘 Documentazione Concettuale – Tabella `vendite.fatturazione_pipeline_task_policy`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_pipeline](/dbzero/vendite/tabelle/fatturazione_pipeline) — lo step, e l'elenco dei suoi task
> * [vendite.fatturazione_lotti_task_runs](/dbzero/vendite/tabelle/fatturazione_lotti_task_runs) — le corse su cui la policy si applica
>
> Approfondimento funzioni:
>
> * [vendite.fn_resolve_lotto_task_execution_mode](/dbzero/vendite/funzioni/fn_resolve_lotto_task_execution_mode) — legge la policy e l'ultima corsa, e decide
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — che cosa fa la pipeline di un task già partito

---

### 🎯 Scopo Principale

`vendite.fatturazione_pipeline_task_policy` dice, per ogni task di uno step della pipeline, come ci si comporta quando la sua corsa si è
interrotta. Una riga per step e task.

È separata dall'elenco dei task dello step: l'elenco dice **che cosa** si esegue, la policy **come si riparte**.

---

### Le due domande

* **`annullabile`**: annullare la corsa disfa davvero ciò che il task ha fatto?
* **`resume_mode`**: dopo una corsa ferma basta rilanciare il task, o va rifatta la sequenza?
  * `RESUME_TASK` — la corsa interrotta o in errore riprende;
  * `RESET_STEP` — non riprende: serve un reset. È il valore di chi non dice niente.

---

### ⭐ La ripresa dello step non è una policy

Se un task a monte è stato eseguito in questo giro, quelli a valle non si saltano, anche se la loro ultima corsa era completata: il loro
ingresso è appena cambiato. Questa regola è dell'**orchestratore**, non di un singolo task: solo lui sa che cosa è già girato. Una
policy «a livello di step» prometterebbe ciò che non può fare, e il vincolo ammette solo i due valori qui sopra.

---

### ⚠️ Un task senza policy gira lo stesso

Se la policy manca o è spenta, il runner esegue il task ma **non ne apre la corsa**: niente esito, niente tentativo, e al rilancio niente da cui
ripartire. Nessuno solleva. Per questo ogni task di uno step deve avere la sua riga, e lo verifica un test.

---

### Test

* `db/pgtap/vendite/test-pipeline-processi-invariante-v1.sql` — ogni task ha la sua policy.
* `db/pgtap/vendite/test-fatturazione-pipeline-task-runtime.sql` — che cosa succede coi due modi, e il rifiuto di un modo fuori vocabolario.

---

### Note di migrazione

* 2026-09-12 — ritirato il modo `RESUME_STEP`: era trattato come `RESUME_TASK`, una distinzione senza differenza.

---

{% include-markdown "signature-core.md" %}
