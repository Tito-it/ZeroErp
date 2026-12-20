{% include-markdown "it/dbzero/script/manual/fn_colonne_tecniche.md" %}
# ⚙️ Funzione `fn_colonne_tecniche`

```sql
CREATE FUNCTION fn_colonne_tecniche()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_colonne_tecniche()
 RETURNS text[]
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
AS $function$
    -- Scopo: le colonne che il database riscrive a ogni UPDATE
    --   (script.trgfn_audit_data_user_generic, dbops.trgfn_tx_id_managed).
    SELECT ARRAY['data_update', 'user_update', 'tx_id']::text[];
$function$

COMMENT ON FUNCTION script.fn_colonne_tecniche()
IS 'BB: le colonne tecniche, che il database riscrive a ogni UPDATE: data_update e user_update (trigger di audit), tx_id (trigger del tx_id). Chi confronta OLD e NEW per decidere se una riga è cambiata le esclude: un salvataggio che riscrive la riga identica le cambia comunque. Lo leggono lo storico, i guard che lasciano passare un UPDATE che non cambia niente, il diff dell''audit. data_insert e user_insert non ci sono: sull''UPDATE nessun trigger le riscrive, e un loro cambio è un cambio vero. Le colonne che l''utente non scrive mai sono script.fn_colonne_audit. IMMUTABLE, non legge tabelle, non solleva.';
```

</div>

---
{% include-markdown "signature-core.md" %}
