{% include-markdown "it/dbzero/anagrafiche/manual/fn_check_fornitore_attivo.md" %}
# ⚙️ Funzione `fn_check_fornitore_attivo`

```sql
CREATE FUNCTION fn_check_fornitore_attivo(p_fornitore_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_check_fornitore_attivo(p_fornitore_id bigint)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE
AS $function$
BEGIN
    -- Puro boolean: true se fornitore attivo e stato non blocca ordini
    RETURN EXISTS (
        SELECT 1
        FROM   anagrafiche.fornitori f
        JOIN   config.stati_fornitore sf
          ON   sf.id = f.stato_fornitore_id
        WHERE  f.id = p_fornitore_id
          AND  f.attivo = true
          AND  sf.blocca_ordini = false
    );
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_check_fornitore_attivo(p_fornitore_id bigint)
IS 'Ritorna TRUE se il fornitore (la riga di un''azienda) e'' attivo e il suo stato non blocca gli ordini, FALSE altrimenti. Non solleva. INVOKER: legge sotto la row level security di anagrafiche.fornitori, e per il fornitore di un''azienda che chi chiama non vede risponde FALSE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
