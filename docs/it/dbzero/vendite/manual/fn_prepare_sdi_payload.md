## 📘 Documentazione Concettuale – Funzione `vendite.fn_prepare_sdi_payload`

> 👀 **Vedi anche**
>
**Approfondimento tabelle:**
>
• [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti)  
> • [vendite.fatture_sdi](/dbzero/vendite/tabelle/fatture_sdi)  
> • [vendite.fatture_sdi_eventi](/dbzero/vendite/tabelle/fatture_sdi_eventi)  
> • [config.stati_sdi](/dbzero/config/tabelle/stati_sdi)  

---
### 🎯 Scopo Principale

Apre in `vendite.fatture_sdi` i tentativi di invio delle fatture di un lotto, e restituisce i dati delle fatture per cui
ne ha aperto uno.

---

### Regole principali

* `p_lotto_id` obbligatorio e maggiore di zero.
* Lo stato del tentativo si risolve da `config.stati_sdi.codice_interno` (default `DA_INVIARE`).
* Il tentativo prende il numero successivo della sua fattura.
* La fattura con una **correzione aperta** si salta: è vuota, e il suo tentativo lo apre
  [vendite.fn_chiudi_correzione_fattura](/dbzero/vendite/funzioni/fn_chiudi_correzione_fattura).

---

### Nota su `p_force_new_tentativo`

* `false` (default): apre un tentativo solo sulle fatture che non ne hanno. Rilanciare un processo interrotto non crea
  duplicati.
* `true`: apre un tentativo nuovo anche dove l'ultimo è **da inviare** o **scartato**. ⛔ Mai sopra uno in invio, inviato
  o consegnato: che una fattura è inviata lo dice l'ultimo tentativo, e uno nuovo la farebbe risultare non inviata.

---

### Esempio

```sql
SELECT *
FROM vendite.fn_prepare_sdi_payload(
  p_lotto_id => 123,
  p_stato_sdi_codice_interno => 'DA_INVIARE',
  p_force_new_tentativo => false
);
```

---

{% include-markdown "signature-core.md" %}
