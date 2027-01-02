## 📘 Documentazione Concettuale – Funzione `vendite.fn_check_rollback_step_automatico`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_pipeline](/dbzero/vendite/tabelle/fatturazione_pipeline) — lo step, il suo rollback e l'interruttore `auto_step_rollback`
> * [dbops.pipeline_task_registry](/dbzero/dbops/tabelle/pipeline_task_registry) — i task ammessi, e quali sono distruttivi
> * [dbops.domini_task](/dbzero/dbops/tabelle/domini_task) — il dominio `FATTURAZIONE`
>
> Approfondimento funzioni:
>
> * [vendite.fn_resolve_fatturazione_pipeline_step](/dbzero/vendite/funzioni/fn_resolve_fatturazione_pipeline_step) — quale step vale, con la stessa precedenza
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il rollback di step, e quando scatta

---

### 🎯 Scopo Principale

Dice se il rollback di uno step della pipeline può partire da solo, quando si rilancia un lotto andato in errore. Il runner la
interroga prima di ogni rollback automatico.

---

### Le tre condizioni, tutte

* **La corsia lo accende.** L'interruttore `auto_step_rollback` è della pipeline, non della singola richiesta di run.
* **Il rollback ha almeno un task.** Uno vuoto non ha niente da far partire.
* **Ogni suo task è registrato e attivo**, nel dominio `FATTURAZIONE` attivo, **e non è distruttivo**.

Lo step si trova come per l'esecuzione normale, con la stessa precedenza fra utility e tipo di documento. Conta il rollback di quello
step: un task distruttivo fra i suoi processi in avanti non lo chiude.

---

### ⭐ Nel dubbio la risposta è no

Un task distruttivo cancella o annulla dati che un rilancio non ricostruisce: non parte mai da solo. Un task spento, o che il
registro non conosce, chiude il rollback allo stesso modo, e così un elemento senza il nome del task: «non so che cosa fa» non
vuol dire «innocuo». Uno step che non si risolve risponde no.

Un no non vieta il rollback: resta eseguibile su richiesta esplicita.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — dalla risoluzione dello step: tipo di lotto o stato mancanti, utility o tipo di documento non
  positivi.

---

### Test

* `db/pgtap/vendite/test-rollback-step-automatico-v1.sql` — le tre condizioni, una per una, e i casi in dubbio.

---

### Note di migrazione

* 2026-11-24 — nasce. Prima il backend leggeva un interruttore nel `meta` della pipeline ed escludeva per nome i task da non
  far partire.

---

{% include-markdown "signature-core.md" %}
