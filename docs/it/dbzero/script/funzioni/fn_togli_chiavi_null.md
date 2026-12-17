{% include-markdown "it/dbzero/script/manual/fn_togli_chiavi_null.md" %}
# ⚙️ Funzione `fn_togli_chiavi_null`

```sql
CREATE FUNCTION fn_togli_chiavi_null(p_dati jsonb)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_togli_chiavi_null(p_dati jsonb)
 RETURNS jsonb
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
AS $function$
    -- Scopo: p_dati senza le chiavi che valgono null, al solo primo
    --   livello. Un null dentro un valore e' un dato, e resta. Cio'
    --   che non e' un oggetto torna com'e': lo giudica chi chiama.
    SELECT CASE WHEN jsonb_typeof(p_dati) = 'object'
                THEN p_dati - ARRAY(SELECT e.key
                                      FROM jsonb_each(p_dati) AS e
                                     WHERE e.value = 'null'::jsonb)
                ELSE p_dati
           END;
$function$

COMMENT ON FUNCTION script.fn_togli_chiavi_null(p_dati jsonb)
IS 'BB: p_dati senza le chiavi che valgono null, al solo primo livello. E'' la regola delle nascite che ricevono i campi in jsonb: una chiave a null vale come una chiave assente, e la colonna prende il DEFAULT. Un null dentro il valore di una chiave (in una colonna jsonb come meta) e'' un dato di chi chiama, e resta: jsonb_strip_nulls invece scende a ogni livello e lo toglie. Un valore che non e'' un oggetto torna com''e'', NULL compreso: la forma la controlla chi chiama (script.fn_guard_campi_ammessi). Non si usa in modifica, dove una chiave a null vuol dire «scrivi NULL» (script.fn_scrivi_riga_da_jsonb). Pura, IMMUTABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
