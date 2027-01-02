## 📘 Documentazione Concettuale – Funzione `vendite.fn_list_fatturazione_pipeline_steps`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_pipeline](/dbzero/vendite/tabelle/fatturazione_pipeline) — gli step configurati
> * [config.stati_doc_fiscale](/dbzero/config/tabelle/stati_doc_fiscale) — quali stati valgono per un lotto, e in che ordine
>
> Approfondimento funzioni:
>
> * [vendite.fn_resolve_fatturazione_pipeline_step](/dbzero/vendite/funzioni/fn_resolve_fatturazione_pipeline_step) — quale configurazione vale per uno step
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la pipeline a lotti

---

### 🎯 Scopo Principale

Elenca gli step che la pipeline deve percorrere per un tipo di lotto, nell'ordine giusto. Il runner la legge per sapere dove
andare dopo.

---

### Uno step per stato, il più specifico

Parte dagli stati del vocabolario che si applicano a un lotto, nell'ordine del vocabolario. Per ognuno la precedenza fra utility e tipo
di documento la decide `vendite.fn_resolve_fatturazione_pipeline_step`: qui non si riscrive.

Uno stato senza una configurazione attiva non compare: per quel lotto quello step non c'è. La descrizione è quella dello step; se
manca, quella dello stato.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — manca il tipo di lotto, oppure utility o tipo di documento non sono positivi.

---

### Test

* `db/pgtap/vendite/test-fatturazione-pipeline-fallback.sql` — l'elenco usa la configurazione più specifica.

---

{% include-markdown "signature-core.md" %}
