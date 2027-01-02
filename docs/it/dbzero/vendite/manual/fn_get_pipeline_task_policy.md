## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_pipeline_task_policy`
### 🎯 Scopo Principale
Restituisce la policy runtime attiva di un task pipeline (`annullabile`, `resume_mode`, `meta`).

---

### Regole principali

* `p_pipeline_id` obbligatorio (`> 0`)
* `p_task_code` obbligatorio
* la policy la cerca [vendite.fn_lookup_pipeline_task_policy](/dbzero/vendite/funzioni/fn_lookup_pipeline_task_policy), che guarda solo quella accesa
* se manca o è spenta solleva `E_CONFIG_MANCANTE`

---

### Output

Una riga con:
* `annullabile`
* `resume_mode`
* `attivo`, sempre vero: una policy spenta non si restituisce
* `meta`

---

{% include-markdown "signature-core.md" %}
