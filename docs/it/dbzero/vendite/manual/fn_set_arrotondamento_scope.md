## 📘 Documentazione Concettuale – Funzione `vendite.fn_set_arrotondamento_scope`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
**Approfondimento tabelle:**
>
• [vendite.fatture_arrotondamenti_scope](/dbzero/vendite/tabelle/fatture_arrotondamenti_scope)  
> • [vendite.fatture](/dbzero/vendite/tabelle/fatture)  
>
### 🎯 Scopo Principale
La funzione **`vendite.fn_set_arrotondamento_scope()`** imposta (upsert)
il **saldo tecnico** degli arrotondamenti per l'ambito di fatturazione.

---

### Regole principali

* Parametri obbligatori (ID > 0).
* `p_saldo` obbligatorio.
* Se l'ambito non esiste, viene creato.
* Non ritorna valori.
* Scrive il saldo **per intero**: chi la chiama ha già bloccato la riga d'ambito.

---

### Esempio d’uso

```sql
SELECT vendite.fn_set_arrotondamento_scope(
  p_billing_account_id => 100,
  p_utility_id => 1,
  p_tipo_doc_fiscale_id => 10,
  p_emittente_soggetto_ruolo_id => 7,
  p_valuta_id => 1,
  p_saldo => 0.03
);
```

---

{% include-markdown "signature-core.md" %}
