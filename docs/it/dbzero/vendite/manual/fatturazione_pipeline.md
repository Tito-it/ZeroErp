## 📘 Documentazione Concettuale – Tabella `vendite.fatturazione_pipeline`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stati_doc_fiscale](/dbzero/config/tabelle/stati_doc_fiscale) — lo stato che identifica lo step
> * [vendite.fatturazione_pipeline_task_policy](/dbzero/vendite/tabelle/fatturazione_pipeline_task_policy) — come si riparte da ogni task
> * [vendite.fatturazione_lotti_task_runs](/dbzero/vendite/tabelle/fatturazione_lotti_task_runs) — le corse dei task
> * [dbops.pipeline_task_registry](/dbzero/dbops/tabelle/pipeline_task_registry) — i task ammessi, e quali sono distruttivi
>
> Approfondimento funzioni:
>
> * [vendite.fn_resolve_fatturazione_pipeline_step](/dbzero/vendite/funzioni/fn_resolve_fatturazione_pipeline_step) — quale configurazione vale per uno step
> * [vendite.fn_list_fatturazione_pipeline_steps](/dbzero/vendite/funzioni/fn_list_fatturazione_pipeline_steps) — gli step di un lotto, in ordine
> * [vendite.fn_check_rollback_step_automatico](/dbzero/vendite/funzioni/fn_check_rollback_step_automatico) — se il rollback può partire da solo
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — gli step, i loro task e perché stanno in quell'ordine

---

### 🎯 Scopo Principale

`vendite.fatturazione_pipeline` configura la pipeline dei lotti: ogni riga è uno **step**, cioè uno stato del lotto, con i **task** da
eseguire per arrivarci e quelli di pulizia per tornare indietro.

Cambiare che cosa fa uno step vuol dire cambiare una riga, non il codice del runner.

---

### Una riga per corsia e per stato, con varianti

La corsia è il tipo di lotto, massivo o giornaliero. Lo stato è uno di quelli che si applicano a un lotto. Utility e tipo di documento sono
facoltativi, e servono a una variante: vince la configurazione più specifica, nell'ordine utility e tipo di documento, sola utility, solo
tipo di documento, nessuno dei due.

Ogni livello ammette una configurazione sola, quindi la scelta non è mai ambigua. Solo gli step attivi si eseguono, e solo verso il loro stato
un lotto può avanzare.

---

### ⭐ Che cos'è un task nell'elenco

Gli elenchi `processi` e `rollback` portano, nell'ordine di esecuzione, il codice del task, la descrizione della fase e i parametri. Chi lo esegue
davvero lo dice il registro dei task: l'elenco nomina, non contiene codice.

* ⛔ **Un task nuovo vuole tre sedi nello stesso giro**: l'elenco, il registro e la policy. Nessuna chiave esterna le lega: senza registro lo step
  muore al primo task, senza policy il task gira senza lasciare la sua corsa.
* ⚠️ **L'ordine conta.** Alcuni task producono ciò che il successivo legge: le rate, per esempio, si ripartiscono sul totale che il ricalcolo IVA ha
  appena scritto.
* ⭐ **Un task riceve il lotto, e il resto lo legge dal lotto**: mese, utility, tipo di documento non si passano nei parametri, così un rilancio non può
  cambiare perimetro.
* Ogni task dev'essere rilanciabile: dopo un errore lo step si rifà.

---

### ⚠️ Le due corsie fanno gli stessi passi

Massivo e giornaliero hanno gli stessi task a ogni step. Uno step vuoto su una corsia non sarebbe una corsia che calcola meno: emetterebbe
documenti senza riepilogo IVA né totali. Lo presidia un test.

---

### Il rollback di uno step

L'elenco `rollback` dice come si pulisce quello step. Parte da solo soltanto se `auto_step_rollback` è acceso **e** il rollback ha almeno un task, tutti
registrati, attivi e non distruttivi; altrimenti solo su richiesta esplicita.

L'interruttore è spento se non si dice niente, ed è della corsia, non della singola richiesta. ⛔ La stessa chiave scritta nel `meta` è rifiutata: la
sede è la colonna.

Le uscite dell'operatore da un lotto, annullo e ritorno in bozza, non passano di qui: sono verbi del database.

---

### Uno step usato non si spegne

Uno step con corse o policy attive non si disattiva: la tabella lo rifiuta finché qualcuno ci si appoggia.

---

### Test

* `db/pgtap/vendite/test-pipeline-processi-invariante-v1.sql` — le due corsie uguali, nessuna corsia vuota, ogni task col suo registro e la sua policy,
  l'ordine dei task.
* `db/pgtap/vendite/test-fatturazione-pipeline-fallback.sql` — la precedenza delle varianti.
* `db/pgtap/vendite/test-rollback-step-automatico-v1.sql` — quando il rollback parte da solo.

---

### Note di migrazione

* 2026-11-24 — l'interruttore del rollback automatico diventa una colonna; il task `reset_lotto_draft`, che era il rollback dello step EMESSA massivo, è
  ritirato.

---

{% include-markdown "signature-core.md" %}
