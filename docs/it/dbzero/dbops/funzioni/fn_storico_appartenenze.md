# ⚙️ Funzione `fn_storico_appartenenze`

```sql
CREATE FUNCTION fn_storico_appartenenze()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_storico_appartenenze()
 RETURNS TABLE(figlia regclass, colonna text, padre regclass)
 LANGUAGE sql
 STABLE
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Una madre E appartiene a un'altra madre E se ha verso di lei una
    -- FK a una colonna con ON DELETE CASCADE: cancellato il padre, la
    -- riga sparisce con lui. Una FK verso se stessa non e' appartenenza.
    SELECT c.conrelid::regclass, a.attname::text, c.confrelid::regclass
      FROM pg_catalog.pg_constraint c
      JOIN pg_catalog.pg_attribute a
        ON a.attrelid = c.conrelid AND a.attnum = c.conkey[1]
      JOIN config.storico_set_storicizza f
        ON f.table_name = c.conrelid::regclass::text AND f.classe = 'E'
      JOIN config.storico_set_storicizza p
        ON p.table_name = c.confrelid::regclass::text AND p.classe = 'E'
     WHERE c.contype = 'f'
       AND c.confdeltype = 'c'
       AND pg_catalog.cardinality(c.conkey) = 1
       AND c.conrelid <> c.confrelid;
$function$

COMMENT ON FUNCTION dbops.fn_storico_appartenenze()
IS 'Le appartenenze fra le madri dello storico in classe E (config.storico_set_storicizza): una riga per ogni FK a una colonna con ON DELETE CASCADE da una madre E (figlia, colonna) verso un''altra madre E (padre). È la strada con cui una riga risale alla sua testata, e una testata scende alle sue righe, a ogni livello. Una madre E che non è una testata del modello del documento (script.fn_doc_stato_modello) ne ha una sola: lo presidia storico/test-storico-dall-emissione-v1. I nomi di tabella sono qualificati con lo schema, qualunque sia il search_path di chi chiama.';
```

</div>

---
{% include-markdown "signature-core.md" %}
