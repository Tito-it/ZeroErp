## 📘 Documentazione Concettuale – Funzione `vendite.fn_resolve_fatturazione_pipeline_step`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_pipeline](/dbzero/vendite/tabelle/fatturazione_pipeline) — le configurazioni fra cui si sceglie
> * [config.stati_doc_fiscale](/dbzero/config/tabelle/stati_doc_fiscale) — lo stato che identifica lo step
>
> Approfondimento funzioni:
>
> * [vendite.fn_list_fatturazione_pipeline_steps](/dbzero/vendite/funzioni/fn_list_fatturazione_pipeline_steps) — tutti gli step di un lotto
> * [vendite.fn_check_rollback_step_automatico](/dbzero/vendite/funzioni/fn_check_rollback_step_automatico) — se il rollback di uno step può partire da solo
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la pipeline a lotti, e il rollback di step

---

### 🎯 Scopo Principale

Trova la configurazione che vale per uno step della pipeline, dato il tipo di lotto, l'utility e il tipo di documento, e ne
restituisce i task.

---

### La precedenza, dalla più specifica

1. utility **e** tipo di documento;
2. la sola utility;
3. il solo tipo di documento;
4. nessuno dei due: la configurazione di tutti.

Il risultato dice anche a quale livello ha trovato (`UTILITY_TIPO_DOC`, `UTILITY`, `TIPO_DOC`, `FALLBACK`). La risposta non è mai
ambigua: per ogni livello la tabella ammette una configurazione sola.

Contano solo gli step attivi. Se nessuna configurazione vale non torna nessuna riga, e non è un errore: lo decide chi chiama.

---

### I task in avanti, o quelli di ritorno

Se si chiede il rollback, al posto dei task in avanti tornano quelli di pulizia dello stesso step. La scelta della configurazione non
cambia.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — manca il tipo di lotto o lo stato, oppure utility o tipo di documento non sono positivi.

---

### Test

* `db/pgtap/vendite/test-fatturazione-pipeline-fallback.sql` — i quattro livelli, uno per uno.

---

{% include-markdown "signature-core.md" %}
